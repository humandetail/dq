export type AssetLoadState = {
  total: number;
  completed: number;
  bytes: number;
  pending: number;
  failures: { url: string; label: string; message: string }[];
};

type Asset = {
  url: string;
  label: string;
  status: "pending" | "complete" | "failed";
  completed: boolean;
  promise?: Promise<ArrayBuffer>;
  message?: string;
};

const assets = new Map<string, Asset>();
const listeners = new Set<(state: AssetLoadState) => void>();
let receivedBytes = 0;

function snapshot(): AssetLoadState {
  const entries = [...assets.values()];
  return {
    total: entries.length,
    completed: entries.filter(asset => asset.completed).length,
    bytes: receivedBytes,
    pending: entries.filter(asset => asset.status === "pending").length,
    failures: entries.filter(asset => asset.status === "failed")
      .map(asset => ({ url: asset.url, label: asset.label, message: asset.message! })),
  };
}

function publish() {
  const state = snapshot();
  for (const listener of listeners) listener(state);
}

export function subscribeAssets(callback: (state: AssetLoadState) => void) {
  listeners.add(callback);
  callback(snapshot());
  return () => { listeners.delete(callback); };
}

export function readAsset(url: string, label: string): Promise<ArrayBuffer> {
  const previous = assets.get(url);
  if (previous?.promise) return previous.promise;
  const pathname = new URL(url, "http://localhost").pathname;
  const versioned = !pathname.includes("/src/") && /\/assets\/[^/]+-[\w-]{8,}\.[\w]+$/.test(pathname);
  const cache = previous?.status === "failed" ? "reload" : versioned ? "force-cache" : "default";
  const asset: Asset = previous ?? { url, label, status: "pending", completed: false };
  asset.status = "pending";
  asset.message = undefined;
  assets.set(url, asset);
  // Start after the promise is registered, so simultaneous callers share one request.
  asset.promise = Promise.resolve().then(async () => {
    const controller = new AbortController();
    const timeout = () => controller.abort(new Error("资源连续 30 秒没有响应，请检查网络后重试。"));
    let timer = setTimeout(timeout, 30_000);
    let reader: ReadableStreamDefaultReader<Uint8Array<ArrayBuffer>> | undefined;
    try {
      // Only hashed build URLs are immutable. Dev files revalidate normally;
      // failed requests bypass HTTP cache so a cached 404 cannot prevent recovery.
      let response = await fetch(url, { signal: controller.signal, cache });
      if (!response.ok && cache === "force-cache") {
        clearTimeout(timer);
        timer = setTimeout(timeout, 30_000);
        await response.body?.cancel();
        response = await fetch(url, { signal: controller.signal, cache: "reload" });
      }
      if (!response.ok) {
        const error = new Error(`资源下载失败（HTTP ${response.status}）。`);
        controller.abort(error);
        throw error;
      }
      clearTimeout(timer);
      timer = setTimeout(timeout, 30_000);
      reader = response.body!.getReader();
      const chunks: Uint8Array<ArrayBuffer>[] = [];
      let length = 0;
      while (true) {
        const { value, done } = await reader.read();
        if (done) break;
        if (!value.byteLength) continue;
        chunks.push(value);
        length += value.byteLength;
        receivedBytes += value.byteLength;
        clearTimeout(timer);
        timer = setTimeout(timeout, 30_000);
        publish();
      }
      const buffer = new Uint8Array(length);
      let offset = 0;
      for (const chunk of chunks) {
        buffer.set(chunk, offset);
        offset += chunk.byteLength;
      }
      asset.status = "complete";
      asset.completed = true;
      publish();
      return buffer.buffer;
    } catch (error) {
      const message = controller.signal.aborted ? String(controller.signal.reason.message) :
        error instanceof TypeError ? "网络连接中断，请检查网络后重试。" :
        error instanceof Error ? error.message : String(error);
      asset.status = "failed";
      asset.message = message;
      publish();
      throw new Error(`${label}：${message}`, { cause: error });
    } finally {
      clearTimeout(timer);
      reader?.releaseLock();
      // Keep only metadata after completion. HTTP caching reuses downloaded files
      // without keeping every model's raw bytes beside decoded textures in memory.
      asset.promise = undefined;
    }
  });
  publish();
  return asset.promise;
}

export async function retryFailedAssets(): Promise<void> {
  const failed = [...assets.values()].filter(asset => asset.status === "failed");
  await Promise.all(failed.map(asset => readAsset(asset.url, asset.label)));
}
