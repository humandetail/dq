import { Peer, type DataConnection } from "peerjs";
import { guestView } from "./game/m2/coop.ts";
import type { Enemy, Match, enqueue } from "./game/m2/match.ts";
import { gameModes } from "./game/m2/modes.ts";

type Command = Parameters<typeof enqueue>[1];
type EnemyDelta = { id: number; fields: Partial<Enemy>; removed: string[] };
type Message =
  | { type: "ready" | "loaded" | "busy" }
  | { type: "command"; command: Command }
  | { type: "state"; changes: Partial<Match>; removed: string[]; enemies: EnemyDelta[]; full: boolean };

export function openRoom(code: string, hostState: Match | undefined, receive: (state: Match) => void,
  command: (input: Command) => void, connected: (online: boolean) => void) {
  const host = !!hostState;
  const dialog = document.createElement("dialog");
  dialog.className = "command-group-dialog coop-room";
  dialog.innerHTML = `<h2>双人合作</h2><p></p><input readonly aria-label="邀请链接">
    <button data-copy>复制邀请链接</button><button data-ready disabled>准备</button>
    <button data-retry hidden>重新连接</button><button data-leave>退出房间</button>`;
  document.body.append(dialog);
  const status = dialog.querySelector("p")!;
  const link = dialog.querySelector("input")!;
  const copy = dialog.querySelector<HTMLButtonElement>("[data-copy]")!;
  const ready = dialog.querySelector<HTMLButtonElement>("[data-ready]")!;
  const retry = dialog.querySelector<HTMLButtonElement>("[data-retry]")!;
  const destination = new URL(location.href);
  destination.hash = "join=" + code;
  link.value = destination.href;
  copy.hidden = link.hidden = !host;
  copy.onclick = async () => {
    link.select();
    try {
      await navigator.clipboard.writeText(link.value);
      copy.textContent = "已复制";
    } catch {
      copy.textContent = "请手动复制上方链接";
    }
  };
  const leave = () => { location.replace(location.pathname + location.search); location.reload(); };
  dialog.querySelector<HTMLButtonElement>("[data-leave]")!.onclick = leave;
  dialog.oncancel = event => event.preventDefault();
  dialog.showModal();
  status.textContent = "正在连接信令服务…";
  const roomId = "td3-" + code;
  const identity = localStorage.getItem(roomId) ?? crypto.randomUUID();
  if (!host) localStorage.setItem(roomId, identity);
  const localPort = import.meta.env.VITE_PEER_PORT;
  const options = localPort ? { host: location.hostname, port: Number(localPort), secure: false, config: {iceServers: []} } : {};
  const peer = host ? new Peer(roomId, options) : new Peer(options);
  let channel: DataConnection | undefined;
  let member: string | undefined;
  let localReady = false;
  let remoteReady = false;
  let loaded = false;
  let playing = false;
  let latest = hostState;
  let previous = new Map<string, string>();
  let enemies = new Map<number, Enemy>();
  let positions = new Map<number, Enemy>();
  let receivedAt = 0;
  let lastSent = 0;
  function send(message: Message) {
    channel!.send(JSON.stringify(message));
  }
  // Reliable ordered delivery lets each update reference the last sent view.
  // Start a new baseline whenever the guest reconnects.
  function publish(state: Match, full = false) {
    latest = state;
    const now = performance.now();
    if (!channel?.open || !full && (!playing || now - lastSent < 65 || channel.dataChannel.bufferedAmount > 128_000)) return;
    lastSent = now;
    if (full) {
      previous.clear();
      enemies.clear();
    }
    const view = guestView(state);
    const fields = new Map<string, string>();
    const changes: Record<string, unknown> = {};
    // Motion changes almost every enemy every frame. Send only changed
    // attributes in world order, so disappearance also removes an entity.
    const updates: EnemyDelta[] = [];
    for (const enemy of view.enemies) {
      const before = enemies.get(enemy.id);
      if (!before) {
        updates.push({ id: enemy.id, fields: enemy, removed: [] });
        continue;
      }
      const fields: Record<string, unknown> = {};
      for (const [key, value] of Object.entries(enemy)) {
        const old = before[key as keyof Enemy];
        if (old !== value && (typeof value !== "object" || JSON.stringify(value) !== JSON.stringify(old))) fields[key] = value;
      }
      updates.push({id:enemy.id, fields, removed:Object.keys(before).filter(key => enemy[key as keyof Enemy] === undefined)});
    }
    enemies = new Map(view.enemies.map(enemy => [enemy.id,enemy]));
    for (const [key, value] of Object.entries(view)) {
      if (key === "enemies" || value === undefined) continue;
      const encoded = JSON.stringify(value);
      fields.set(key, encoded);
      if (encoded !== previous.get(key)) changes[key] = value;
    }
    const removed = [...previous.keys()].filter(key => !fields.has(key));
    send({type:"state", changes, removed, enemies: updates, full});
    previous = fields;
  }
  function begin() {
    if (!localReady || !remoteReady) return;
    status.textContent = "双方已准备，正在载入战场…";
    if (host) publish(latest!, true);
  }
  function active() {
    playing = true;
    dialog.close();
    connected(true);
  }
  function offline(message: string) {
    playing = false;
    remoteReady = false;
    connected(false);
    if (!dialog.open) dialog.showModal();
    status.textContent = message;
    ready.disabled = true;
    retry.hidden = host && !peer.disconnected;
  }
  function attach(connection: DataConnection) {
    connection.on("open", () => {
      if (host) {
        const token = connection.metadata?.identity;
        if (typeof token !== "string" || member && token !== member) {
          connection.send(JSON.stringify({type:"busy"}));
          return;
        }
        member = token;
      }
      const old = channel;
      channel = connection;
      old?.close();
      retry.hidden = true;
      remoteReady = false;
      status.textContent = host ? "队友已加入" : "已加入房间";
      if (localReady) send({type:"ready"});
      else ready.disabled = false;
    });
    connection.on("data", data => {
      if (connection !== channel || typeof data !== "string") return;
      let message: Message;
      try { message = JSON.parse(data); } catch { return; }
      if (!message || typeof message !== "object") return;
      if (message.type === "busy") {
        offline("房间已满");
        return;
      }
      if (message.type === "ready") {
        remoteReady = true;
        status.textContent = "队友已准备";
        begin();
      } else if (message.type === "state" && !host) {
        const state = {...(message.full ? {} : latest), ...message.changes} as Match;
        positions = new Map((message.full ? [] : latest!.enemies).map(enemy => [enemy.id,enemy]));
        receivedAt = performance.now();
        state.enemies = message.enemies.map(update => {
          const enemy = {...positions.get(update.id), ...update.fields} as Enemy;
          for (const key of update.removed) Reflect.deleteProperty(enemy,key);
          return enemy;
        });
        for (const key of message.removed) Reflect.deleteProperty(state, key);
        latest = state;
        receive(state);
        if (!playing && loaded) {
          send({type:"loaded"});
          active();
        }
      } else if (message.type === "loaded" && host && remoteReady && localReady) {
        active();
      } else if (message.type === "command" && host && playing) command(message.command);
    });
    connection.on("close", () => {
      if (connection !== channel) return;
      channel = undefined;
      offline(host ? "队友已离线，等待重连" : "房主连接已断开");
    });
    connection.on("error", () => {
      if (!channel || connection === channel) offline("连接失败，请重新连接");
    });
  }
  const connect = () => attach(peer.connect(roomId, {reliable:true, metadata:{identity}}));
  peer.on("open", () => {
    retry.hidden = true;
    if (channel?.open) return;
    if (host) status.textContent = gameModes[hostState.mode!.mode] + " · 将邀请链接发给队友";
    else connect();
  });
  if (host) peer.on("connection", attach);
  peer.on("error", error => {
    if (!channel?.open) {
      offline(error.type === "peer-unavailable" ? "房间不存在或房主已离线" : "无法连接房间，请重试");
      retry.hidden = false;
    }
  });
  peer.on("disconnected", () => {
    if (peer.destroyed) return;
    if (channel?.open) peer.reconnect();
    else offline("信令服务已断开");
  });
  retry.onclick = () => {
    if (peer.destroyed) location.reload();
    else if (peer.disconnected) peer.reconnect();
    else if (!host) connect();
  };
  ready.onclick = () => {
    localReady = true;
    ready.disabled = true;
    ready.textContent = "已准备";
    status.textContent = "等待队友准备";
    send({type:"ready"});
    begin();
  };
  window.addEventListener("pagehide", () => peer.destroy(), {once:true});
  return {
    publish, leave,
    display(state: Match) {
      const fraction = (performance.now() - receivedAt) / 65;
      if (fraction >= 1 || state.clock.paused) return state;
      return {...state, enemies: state.enemies.map(enemy => {
        const start = positions.get(enemy.id);
        if (!start || Math.hypot(start.x - enemy.x, start.y - enemy.y) > 200) return enemy;
        return {...enemy, x:start.x + (enemy.x-start.x)*fraction, y:start.y + (enemy.y-start.y)*fraction};
      })};
    },
    loaded() {
      loaded = true;
      if (channel?.open) {
        send({type:"loaded"});
        active();
      }
    },
    submit(input: Command) { send({type:"command",command:input}); },
  };
}
