import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-priestess-" });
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
 const kinds=(process.env.V17_PRIESTESS_KINDS??'stars,leap,moon,residual').split(',');
 for(const kind of kinds)for(const skin of [false,true]){
  await loadPage('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  const proof=await evaluate(`(async()=>{
   const {priestessScenario}=await import('/checks/v17-priestess-acquisition.mjs');const {createM3SaveStore}=await import('/src/game/m2/save.ts');
   const{run,proof}=priestessScenario(${JSON.stringify(kind)},${skin});run.clock.paused=true;run.clock.speed=4;run.clock.targetUs=run.queue.nowUs;
   await createM3SaveStore(()=>true,()=>true).withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));return proof;
  })()`);
  const read=`(async()=>{const{createM3SaveStore}=await import('/src/game/m2/save.ts');const{run}=await createM3SaveStore(()=>true,()=>true).read();const tower=run.structures.find(t=>t.id===${proof.towerId});return{paused:run.clock.paused,atUs:run.queue.nowUs,hero:tower.hero,templateId:tower.templateId,auras:tower.priestessAuras??null,buffs:tower.priestessBuffs??null,leap:tower.priestessLeap??null,stars:run.queue.pending.filter(e=>e.payload.type.startsWith('priestess-star')).map(e=>({dueUs:e.dueUs,payload:e.payload}))};})()`;
  await loadPage('Page.navigate',{url:base+'/m2.html'});await until('document.querySelector("#field")?.dataset.ready==="true"');
  await until('document.querySelector(".hero-shortcuts button:nth-child(2)")');await evaluate('document.querySelector(".hero-shortcuts button:nth-child(2)").click()');
  const marker=`${proof.towerId}:${proof.templateId}:${kind==='leap'?200:0}:${kind==='moon'?'moonlight':'visible'}`;
  await until(`document.querySelector('#field').dataset.renderedPriestess.includes(${JSON.stringify(marker)})`);
  if(kind==='leap')await until(`document.querySelector('#field').dataset.renderedPriestess.includes(${JSON.stringify(marker+':Walk')})`);
  if(kind==='stars')await until(`document.querySelector('#field').dataset.allyEffects.includes('${proof.towerId}:priestess-star-caster${skin?'-skin':''}:')`);
  const before=await evaluate(read);assert.ok(before.paused);
  for(const key of ['hero','templateId','auras','buffs','leap','stars'])assert.deepEqual(before[key],proof[key],key);
  const screenshot=await cmd('Page.captureScreenshot',{format:'png'});await writeFile('docs/evidence/map-17.2.6/priestess-'+kind+(skin?'-skin':'')+'-ui.png',Buffer.from(screenshot.data,'base64'));
  await loadPage('Page.reload');await until('document.querySelector("#field")?.dataset.ready==="true"');
  await until(`document.querySelector('#field').dataset.renderedPriestess.includes(${JSON.stringify(marker)})`);assert.deepEqual(await evaluate(read),before);
  await until('document.querySelector("#pause")?.disabled===false');await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{const v=await ${read};return v.atUs>${before.atUs}+15000000&&!v.auras&&!v.buffs&&!v.leap&&!v.stars.length;})()`);
  await evaluate('document.querySelector("#pause").click()');await until(`(async()=>{return(await ${read}).paused;})()`);
  const after=await evaluate(read);rows.push({proof,before,after,marker,result:'PASS'});assert.deepEqual(errors,[]);
  await writeFile(process.env.V17_PRIESTESS_RESTORE_EVIDENCE??'docs/evidence/map-17.2.6/priestess-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===kinds.length*2?'PASS':'IN_PROGRESS',normalAcquisitionAcceptance:true,fullMatchVictory:false},null,2)+'\n');
  console.log(JSON.stringify({kind,skin,result:'PASS',seed:proof.seed,level:proof.hero.level}));
 }
}finally{await browser.stop(ws);await server.close();}
