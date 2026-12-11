import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-invoker-natural-" });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener("open", resolve, { once: true }));
let sequence = 0;
const pending = new Map(), errors = [];
ws.addEventListener("message", event => {
  const message = JSON.parse(event.data);
  if (message.method === "Runtime.exceptionThrown") errors.push(message.params.exceptionDetails.exception?.description ?? message.params.exceptionDetails.text);
  const request = pending.get(message.id);
  if (request) {
    pending.delete(message.id);
    message.error ? request.reject(Error(message.error.message)) : request.resolve(message.result);
  }
});
function send(method, params = {}, sessionId) {
  return new Promise((resolve, reject) => {
    const id = ++sequence;
    pending.set(id, { resolve, reject });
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
  throw Error('timeout: '+expression+' '+JSON.stringify(await evaluate('({loading:document.querySelector("#loading-detail")?.textContent,save:document.querySelector("#save")?.textContent,field:document.querySelector("#field")?.dataset})')));
}
async function loadPage(method,params={}) {
  const loaded=new Promise(resolve=>{
    const listener=event=>{const message=JSON.parse(event.data);if(message.method==='Page.loadEventFired'&&message.sessionId===sessionId){ws.removeEventListener('message',listener);resolve();}};
    ws.addEventListener('message',listener);
  });
  await cmd(method,params);await loaded;
}
try {
  await cmd('Runtime.enable');await cmd('Page.enable');const rows=[];
  for(const skin of [false,true]){
    await loadPage('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    const proof=await evaluate(`(async()=>{
      const {acquireInvoker}=await import('/checks/v17-invoker-acquisition.mjs');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');
      const {run,proof}=acquireInvoker(${skin});
      run.clock.paused=true;run.clock.targetUs=run.queue.nowUs;
      const store=createM3SaveStore(()=>true,()=>true);
      await store.withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return proof;
    })()`);
    const read=`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const{run}=await createM3SaveStore(()=>true,()=>true).read();const tower=run.structures.find(t=>t.id===${proof.towerId});return {paused:run.clock.paused,hero:tower.hero,invoker:tower.invoker,cooldowns:tower.heroSpellReady,templateId:tower.templateId};})()`;
    await loadPage('Page.navigate',{url:base+'/m2.html'});await until('document.querySelector("#field")?.dataset.ready === "true"');
    await until('document.querySelector(".hero-shortcuts button")');await evaluate('document.querySelector(".hero-shortcuts button").click()');
    await until('document.querySelector(".twelve-slots button[data-command=抽卡]")');await evaluate('document.querySelector(".twelve-slots button[data-command=抽卡]").click()');
    await until('document.querySelectorAll("#draws button").length===4');
    const probabilities=await evaluate('Array.from(document.querySelectorAll("#draws button")).map(b=>b.title)');
    assert.deepEqual(probabilities,['N 79% · R 21%','SR 4% · R 75% · N 21%','SSR 3% · SR 38% · R 59%','SSR 6% · SR 94%']);
    await evaluate('document.querySelector(".command-window nav button:last-child").click()');
    await until('document.querySelector(".hero-shortcuts button:nth-child(2)")');await evaluate('document.querySelector(".hero-shortcuts button:nth-child(2)").click()');
    await until(`document.querySelector('.unit-marker[data-unit-id=ally${proof.towerId}]')?.classList.contains('selected')`);
    console.log(JSON.stringify({skin,stage:'loaded'}));const before=await evaluate(read);assert.ok(before.paused);assert.deepEqual(before.hero,proof.hero);assert.deepEqual(before.invoker,proof.invoker);
    const screenshot=await cmd('Page.captureScreenshot',{format:'png'});await writeFile('docs/evidence/map-17.2.6/invoker-natural-'+(skin?'skin':'normal')+'-ui.png',Buffer.from(screenshot.data,'base64'));
    await loadPage('Page.reload');await until('document.querySelector("#field")?.dataset.ready === "true"');
    assert.deepEqual(await evaluate(read),before);console.log(JSON.stringify({skin,stage:'reloaded'}));
    console.log(JSON.stringify({skin,stage:'resuming'}));await until('document.querySelector("#pause")?.disabled === false');await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{const value=await ${read};return !value.paused;})()`);
    await evaluate('document.querySelector("#pause").click()');await until(`(async()=>{return (await ${read}).paused;})()`);
    rows.push({...proof,probabilities,reload:'PASS',resume:'PASS'});console.log(JSON.stringify({skin,result:'PASS',seed:proof.seed,level:proof.hero.level}));
  }
  assert.deepEqual(errors,[]);await mkdir('docs/evidence/map-17.2.6',{recursive:true});
  await writeFile('docs/evidence/map-17.2.6/invoker-natural-restore-browser.json',JSON.stringify({result:'PASS',rows,exceptions:errors},null,2)+'\n');
} finally {await browser.stop(ws);await server.close();}
