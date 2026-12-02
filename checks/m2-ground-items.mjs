import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-ground-model-check-'});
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
  for (let i = 0; i < 150; i++) {
    try {
      if (await evaluate(expression)) return;
    } catch (error) {
      failure = error;
    }
    await new Promise(resolve => setTimeout(resolve, 150));
  }
  throw new Error('timeout ' + expression, {cause: failure});
}
async function key(key,code,modifiers=0){await cmd('Input.dispatchKeyEvent',{type:'keyDown',key,code,modifiers});await cmd('Input.dispatchKeyEvent',{type:'keyUp',key,code,modifiers});}
try {
  console.log('Checking ground models in isolated Chrome');
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('ground-models',42);state.clock.paused=true;
    const point={x:state.worker.x-320,y:state.worker.y};
    state.inventory=[{id:901,itemId:'i109',slot:null,charges:0,point},
      {id:902,itemId:'i401',slot:null,charges:1,point:{x:point.x,y:point.y-220}},
      {id:903,itemId:'i193',slot:0,charges:0,point:{...state.worker}}];
    state.cards=[{id:904,card:'i551',slot:null,point:{x:point.x+220,y:point.y-220},hp:20,charges:1}];
    state.nextId=1000;
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true"');
  await until('document.querySelector("#field").dataset.groundItemModels === "901,902,904"');
  assert.equal(await evaluate('document.querySelector("#field").dataset.assetError'),undefined);
  await evaluate(`document.querySelector('.command-window>nav button:last-child').click();document.querySelector('.hero-shortcuts button:first-child').dispatchEvent(new MouseEvent('dblclick',{bubbles:true}))`);
  await evaluate(`document.querySelector('.six-slots button:first-child').dispatchEvent(new PointerEvent('click',{bubbles:true,cancelable:true,pointerType:'touch'}))`);
  await evaluate(`Array.from(document.querySelectorAll('.touch-actions div button')).find(button=>button.textContent==='放到脚下').click()`);
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#field").dataset.groundItemModels === "901,902,903,904"');
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#pause").textContent.includes("继续")');
  await evaluate('globalThis.__groundModelsBeforeReload=true');
  await cmd('Page.reload');
  await until('!globalThis.__groundModelsBeforeReload && document.querySelector(".command-window") && document.querySelector("#field")?.dataset.ready === "true" && document.querySelector("#field").dataset.groundItemModels === "901,902,903,904"');
  await evaluate(`document.querySelector('.command-window>nav button:last-child').click()`);
  await evaluate(`(()=>{const marker=document.querySelector('[data-ground-id="901"]'),r=marker.getBoundingClientRect();document.querySelector('#field').dispatchEvent(new MouseEvent('contextmenu',{bubbles:true,cancelable:true,button:2,clientX:r.left+r.width/2,clientY:r.top+r.height/2}))})()`);
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#field").dataset.groundItemModels === "902,903,904"');
  assert.equal(await evaluate('document.querySelector("#field").dataset.assetError'),undefined);
  assert.deepEqual(errors,[]);
  const directory=process.env.M2_EVIDENCE_DIR ?? '/tmp/td3-ground-items';
  const {mkdir,writeFile}=await import('node:fs/promises');await mkdir(directory,{recursive:true});
  await evaluate(`document.querySelector('.hero-shortcuts button:first-child').dispatchEvent(new MouseEvent('dblclick',{bubbles:true}));for(let i=0;i<4;i++)document.querySelector('#zoom-in').click();new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))`);
  const {data}=await cmd('Page.captureScreenshot',{format:'png'});await writeFile(directory+'/ground-items.png',Buffer.from(data,'base64'));
  await evaluate(`(()=>{const marker=document.querySelector('[data-ground-id="904"]'),r=marker.getBoundingClientRect();document.querySelector('#field').dispatchEvent(new MouseEvent('contextmenu',{bubbles:true,cancelable:true,button:2,clientX:r.left+r.width/2,clientY:r.top+r.height/2}))})()`);
  await until('document.querySelector("#field").dataset.groundItemModels === "902,903"');
  assert.deepEqual(errors,[]);
  console.log('PASS: equipment, chest and card models; held items hidden; drop, reload and pickup lifecycle');
} finally {await browser.stop(ws);await server?.close();}
