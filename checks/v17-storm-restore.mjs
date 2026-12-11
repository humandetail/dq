import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-storm-" });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener("open", resolve, { once: true }));
let sequence = 0;
const pending = new Map(), errors = [];
ws.addEventListener("message", event => {
  const message = JSON.parse(event.data);
  if (message.method === "Runtime.exceptionThrown") errors.push(message.params.exceptionDetails.exception?.description ?? message.params.exceptionDetails.text);
  const request = pending.get(message.id);
  if (request) {
    clearTimeout(request.timeout);
    pending.delete(message.id);
    message.error ? request.reject(Error(message.error.message)) : request.resolve(message.result);
  }
});
ws.addEventListener("close", () => {
  for (const request of pending.values()) {
    clearTimeout(request.timeout);
    request.reject(Error("Storm browser disconnected"));
  }
  pending.clear();
});
function send(method, params = {}, sessionId) {
  return new Promise((resolve, reject) => {
    const id = ++sequence;
    const timeout = setTimeout(() => {
      pending.delete(id);
      reject(Error("Storm CDP timeout: " + method));
    }, 30000);
    pending.set(id, { resolve, reject, timeout });
    ws.send(JSON.stringify({ id, method, params, sessionId }));
  });
}
const { targetId } = await send("Target.createTarget", { url: "about:blank" });
const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
const cmd = (method, params = {}) => send(method, params, sessionId);
async function evaluate(expression) {
  const result = await cmd("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true });
  if (result.exceptionDetails) throw Error(JSON.stringify(result.exceptionDetails));
  return result.result.value;
}

async function until(expression) {
  for (let attempt=0;attempt<200;attempt++) {
    assert.deepEqual(errors, []);
    if(await evaluate(expression))return;
    await new Promise(resolve=>setTimeout(resolve,150));
  }
  throw Error('timeout: '+expression+' '+JSON.stringify(await evaluate('({loading:document.querySelector("#loading-detail")?.textContent,save:document.querySelector("#save")?.textContent,field:{...document.querySelector("#field")?.dataset},pause:{disabled:document.querySelector("#pause")?.disabled,text:document.querySelector("#pause")?.textContent}})')));
}
try {
  console.log("phase: fixture navigation");
  await cmd('Runtime.enable');
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  console.log("phase: create in-flight fixture");
  const fixture=await evaluate(`(async()=>{
    const {newMatch,enqueue,drain,inspectBuildPlacement}=await import('/src/game/m2/match.ts');
    const {map}=await import('/src/game/m2/map.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const {emptySeasons}=await import('/src/game/m2/seasons.ts');
    const run=newMatch('storm-browser',47,emptySeasons());
    run.startingScore=100;
    const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
    const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));return run.commandResults[id];};
    issue('pack',{type:'use-item',itemId:run.inventory.find(item=>item.itemId==='i004').id});
    issue('opening',{type:'choose-opening',card:run.openingCandidates[0]});
    const exchange=issue('storm',{type:'exchange-hero',offer:'i544'});
    let action;
    for(let radius=96;radius<=384&&!action;radius+=32)for(let step=0;step<16;step++){
      const point={x:Math.round((map.worker.x+radius*Math.cos(step*Math.PI/8))/32)*32,y:Math.round((map.worker.y+radius*Math.sin(step*Math.PI/8))/32)*32};
      const next={type:'build-card',cardId:exchange.createdId,point};
      if(inspectBuildPlacement(run,next).ok){action=next;break;}
    }
    if(!action)throw Error('No legal build point');
    const built=issue('build',action);
    advance(run.queue.nowUs+1000000);
    const tower=run.structures.find(unit=>unit.id===built.createdId);
    issue('skin',{type:'choose-skin',towerId:tower.id,choice:'S462'});
    issue('learn',{type:'learn-skill',towerId:tower.id,skillId:'A249'});
    const point={x:tower.x+(tower.x+400<=map.bounds.maxX?400:-400),y:tower.y};
    issue('cast',{type:'cast-hero',towerId:tower.id,skillId:'A249',point});
    advance(run.queue.pending.find(event=>event.payload.type==='hero-spell').dueUs);
    advance(run.queue.pending.find(event=>event.payload.type==='ball-lightning').dueUs);
    run.clock.paused=true;run.clock.targetUs=run.queue.nowUs;
    const expected={matchId:run.matchId,towerId:tower.id,x:tower.x,y:tower.y,steps:tower.ballLightning.steps,remaining:run.queue.pending.filter(event=>event.payload.type==='ball-lightning').length};
    await createM3SaveStore(()=>true,()=>true).withWriter(session=>session.commit(undefined,{score:100,claims:[],seasons:run.seasons},run,{source:'none'}));
    return expected;
  })()`);
  console.log("phase: load in-flight fixture", JSON.stringify(fixture));
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && /已载入|已保存/.test(document.querySelector("#save")?.textContent)');
  const before=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return {matchId:row.run.matchId,x:t.x,y:t.y,steps:t.ballLightning.steps,paused:row.run.clock.paused};})()`);
  assert.equal(before.matchId,fixture.matchId);assert.equal(before.steps,fixture.steps);assert.equal(before.x,fixture.x);assert.ok(before.paused);
  console.log("phase: reload paused flight");
  await cmd('Page.reload');
  await until('document.querySelector("#field")?.dataset.ready === "true" && /已载入|已保存/.test(document.querySelector("#save")?.textContent)');
  const restored=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return {matchId:row.run.matchId,x:t.x,y:t.y,steps:t.ballLightning.steps,paused:row.run.clock.paused};})()`);
  assert.deepEqual(restored,before);
  console.log("phase: continue flight");
  await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("继续")');
  await evaluate('document.querySelector("#pause").click()');
  await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");const row=await createM3SaveStore(()=>true,()=>true).read();return !row.run.clock.paused;})()');
  await until('document.querySelector("#field")?.dataset.renderedTowers?.includes("G088")');
  await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("暂停")');
  await evaluate('document.querySelector("#pause").click()');
  await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");const row=await createM3SaveStore(()=>true,()=>true).read();return row.run.clock.paused;})()');
  const after=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return {matchId:row.run.matchId,x:t.x,y:t.y,flight:t.ballLightning??null,paused:row.run.clock.paused};})()`);
  assert.equal(after.matchId,fixture.matchId);assert.equal(after.flight,null);assert.ok(Math.abs(after.x-fixture.x)===350);assert.equal(after.y,fixture.y);
  assert.deepEqual(errors,[]);
  await mkdir('docs/evidence/map-17.2.6',{recursive:true});
  await writeFile('docs/evidence/map-17.2.6/storm-restore-browser.json',JSON.stringify({fixture,before,restored,after,errors,result:'PASS'},null,2)+'\n');
  console.log(JSON.stringify({result:'PASS',matchId:after.matchId}));
} finally {
  await browser.stop(ws);await server.close();
}
