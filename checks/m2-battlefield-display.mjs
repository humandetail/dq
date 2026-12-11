import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-battlefield-display-check-'});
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
try {
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride', {width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate', {url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('battlefield-display',47);
    state.clock.paused=true;state.openingCard=state.openingCandidates[0];
    state.structures=[{id:900,x:state.worker.x-200,y:state.worker.y+150,templateId:'H019',hero:newHero('H019'),population:20,radius:72,pending:null,qualification:null,life:{hp:500,maximum:1000,staticMaximum:1000,regen:0,lastUs:0},mana:100,manaMaximum:200}];
    state.population=20;
    state.inventory=[{id:901,itemId:'i109',slot:null,charges:0,point:{x:state.worker.x+250,y:state.worker.y+150}}];
    state.cards=[{id:902,card:'i501',slot:null,hp:75,charges:1,point:{x:state.worker.x+550,y:state.worker.y+150}}];
    state.nextId=1000;
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate', {url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelectorAll(".ground-marker:not(.energy-marker)").length === 2');
  assert.equal(await evaluate('[...document.querySelectorAll(".ground-marker:not(.energy-marker)")].every(node=>node.hidden)'), true);
  assert.equal(await evaluate('document.querySelector(".energy-marker").hidden'), false);
  // Hover must work with a hero selected, independently of worker pickup targeting.
  await evaluate(`document.querySelector('.hero-shortcuts button:last-child').click()`);
  await until('document.querySelector(".selection-vital.mana")?.hidden === false');
  for (const id of [901,902]) {
    const point = await evaluate(`(()=>{const node=document.querySelector('[data-ground-id="${id}"]'),rect=document.querySelector('#field').getBoundingClientRect();return {x:rect.left+parseFloat(node.style.left),y:rect.top+parseFloat(node.style.top)-10}})()`);
    let hit = false;
    for (const dy of [-15,-30,0]) {
      for (const dx of [0,-10,10]) {
        await cmd('Input.dispatchMouseEvent', {type:'mouseMoved',x:point.x+dx,y:point.y+dy});
        await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
        hit = await evaluate(`!document.querySelector('[data-ground-id="${id}"]').hidden`);
        if (hit) break;
      }
      if (hit) break;
    }
    assert.ok(hit, `Hovering model ${id} must reveal its name`);
    assert.equal(await evaluate('document.querySelectorAll(".ground-marker:not(.energy-marker):not([hidden])").length'), 1);
    assert.equal(await evaluate(`document.querySelector('[data-ground-id="${id}"] img') === null`), true);
  }
  await cmd('Input.dispatchMouseEvent', {type:'mouseMoved',x:20,y:25});
  await until('[...document.querySelectorAll(".ground-marker:not(.energy-marker)")].every(node=>node.hidden)');
  assert.equal(await evaluate('document.querySelector("#toggle-vitals").getAttribute("aria-pressed")'), 'true');
  await evaluate('document.querySelector("#toggle-vitals").click()');
  assert.equal(await evaluate('[...document.querySelectorAll(".unit-marker,.selection-vital")].every(node=>getComputedStyle(node).visibility === "hidden")'), true);
  assert.equal(await evaluate('document.querySelector("#toggle-vitals").getAttribute("aria-pressed")'), 'false');
  await evaluate('document.querySelector("#toggle-vitals").click()');
  assert.equal(await evaluate('[...document.querySelectorAll(".unit-marker,.selection-vital:not([hidden])")].every(node=>getComputedStyle(node).visibility === "visible")'), true);
  await cmd('Emulation.setDeviceMetricsOverride', {width:390,height:844,deviceScaleFactor:1,mobile:true});
  await evaluate('document.querySelector("#mobile-menu").click()');
  assert.equal(await evaluate('document.querySelector("#toggle-vitals").getClientRects().length > 0'), true);
  await evaluate('document.querySelector("#toggle-vitals").click()');
  assert.equal(await evaluate('document.querySelector(".selection-vital.mana").getAttribute("aria-label")?.startsWith("魔法")'), true);
  assert.equal(await evaluate('getComputedStyle(document.querySelector(".selection-vital.mana")).visibility'), 'hidden');
  await cmd('Emulation.setDeviceMetricsOverride', {width:1366,height:768,deviceScaleFactor:1,mobile:false});
  const screenshot = await cmd('Page.captureScreenshot', {format:'png'});
  await mkdir('docs/evidence/battlefield-display', {recursive:true});
  await writeFile('docs/evidence/battlefield-display/hidden.png', Buffer.from(screenshot.data,'base64'));
  assert.deepEqual(errors, []);
  console.log('PASS: item/card model hover names, leave hides labels, global HP/mana visibility and mobile menu toggle');
} finally {await browser.stop(ws);await server?.close();}
