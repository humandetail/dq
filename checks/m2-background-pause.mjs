import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-background-pause-'});
const ws=new WebSocket(await browser.launch());
await new Promise(resolve=>ws.addEventListener('open',resolve,{once:true}));
let seq=0;const pending=new Map();const errors=[];
ws.addEventListener('message',event=>{const data=JSON.parse(event.data);if(data.method==='Runtime.exceptionThrown')errors.push(data.params.exceptionDetails.text);const p=pending.get(data.id);if(p){pending.delete(data.id);data.error?p.reject(new Error(data.error.message)):p.resolve(data.result);}});
function send(method,params={},sessionId){return new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params,sessionId}));});}
const {targetId}=await send('Target.createTarget',{url:'about:blank'});
const {sessionId}=await send('Target.attachToTarget',{targetId,flatten:true});
const cmd=(method,params={})=>send(method,params,sessionId);
async function evaluate(expression){const r=await cmd('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value;}
async function until(expression) {
  let failure;
  for (let i = 0; i < 600; i++) {
    try {
      if (await evaluate(expression)) return;
    } catch (error) {
      failure = error;
    }
    await new Promise(resolve => setTimeout(resolve, 150));
  }
  throw new Error('timeout ' + expression, {cause: failure});
}
const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
const checkpoint = `(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');return (await createM3SaveStore(()=>true,()=>true).read()).run})()`;
try {
  await cmd('Runtime.enable');
  await cmd('Page.bringToFront');
  await cmd('Page.navigate', {url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('background-pause',47);state.openingCard=state.openingCandidates[0];
    await createM3SaveStore(()=>true,()=>true).withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate', {url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && !document.querySelector("#pause").disabled');
  const {targetId:otherTab} = await send('Target.createTarget', {url:'about:blank'});
  const {sessionId:otherSession} = await send('Target.attachToTarget', {targetId:otherTab,flatten:true});
  await send('Page.bringToFront', {}, otherSession);
  await until('document.hidden');
  await until(`(${checkpoint}).then(run=>run.clock.paused)`);
  const hidden = await evaluate(checkpoint);
  await wait(1500);
  const stillHidden = await evaluate(checkpoint);
  assert.equal(stillHidden.clock.targetUs, hidden.clock.targetUs, 'Hidden time must not be credited');
  assert.equal(stillHidden.queue.nowUs, hidden.queue.nowUs, 'Hidden combat must remain stopped');
  await cmd('Page.bringToFront');
  await until('!document.hidden && document.querySelector("#pause").textContent === "继续"');
  await wait(500);
  assert.equal((await evaluate(checkpoint)).clock.targetUs, hidden.clock.targetUs, 'Returning must not catch up or auto-resume');
  // Repeated hidden/freeze notifications must never toggle a paused game on.
  await send('Page.bringToFront', {}, otherSession);
  await until('document.hidden');
  await cmd('Page.setWebLifecycleState', {state:'frozen'});
  await wait(1200);
  await cmd('Page.setWebLifecycleState', {state:'active'});
  await cmd('Page.bringToFront');
  await until('!document.hidden && document.querySelector("#pause").textContent === "继续"');
  assert.equal((await evaluate(checkpoint)).clock.targetUs, hidden.clock.targetUs);
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#pause").textContent === "暂停"');
  await until(`(${checkpoint}).then(run=>!run.clock.paused)`);
  await wait(1100);
  await until('!document.querySelector("#pause").disabled');
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#pause").textContent === "继续"');
  await until(`(${checkpoint}).then(run=>run.clock.paused && run.queue.nowUs > ${hidden.queue.nowUs})`);
  const resumed = await evaluate(checkpoint);
  assert.ok(resumed.queue.nowUs - hidden.queue.nowUs < 3_000_000, 'Resume must advance foreground time only');
  await cmd('Page.reload');
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelector("#pause").textContent === "继续"');
  assert.equal((await evaluate(checkpoint)).clock.paused,true);
  assert.deepEqual(errors, []);
  console.log('PASS: hidden auto-pause/save, no background time or combat, foreground stays paused, repeated hide/freeze, manual resume and reload');
} catch (error) {
  console.error(await evaluate(`JSON.stringify({hidden:document.hidden,pause:document.querySelector('#pause')?.outerHTML,feedback:document.querySelector('#feedback')?.textContent,save:document.querySelector('#save')?.textContent})`));
  console.error(await evaluate(`(${checkpoint}).then(run=>({clock:run.clock,nowUs:run.queue.nowUs}))`));
  throw error;
} finally {await browser.stop(ws);await server?.close();}
