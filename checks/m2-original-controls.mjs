import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-design-check-'});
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
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('original-controls',42);state.clock.paused=true;state.gold=20000;
    const first={...state.worker,x:state.worker.x+192,id:900,templateId:'H019',hero:newHero('H019'),population:20,radius:72,pending:null,qualification:null};
    first.hero.ranks={A061:1,A063:1};first.autoModes={A061:false,A063:false};
    const second={...first,x:first.x+192,id:901,hero:structuredClone(first.hero)};
    state.structures=[first,second];state.population=40;
    first.focusTarget=3000;second.focusTarget=3000;
    state.enemies=[{id:3000,unitId:'m001',x:first.x+100,y:first.y,hp:1000000,maxHp:1000000,mana:0,manaMax:0,manaTickUs:0,armor:0,points:1,layer:'fly',radius:1,speed:0,waypoint:0,previousWaypoint:null,initialOverlaps:[],wave:1}];
    state.inventory=[{id:1001,itemId:'i109',towerId:900,slot:0,charges:0,point:{x:first.x,y:first.y}},{id:1002,itemId:'i193',slot:0,charges:0,point:{...state.worker}}];state.nextId=4000;
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelectorAll(".hero-shortcuts button").length === 3');
  await evaluate(`document.querySelector('.command-window>nav button:last-child').click();document.querySelector('.hero-shortcuts button:first-child').dispatchEvent(new MouseEvent('dblclick',{bubbles:true}))`);
  await evaluate(`document.querySelector('.six-slots button:first-child').dispatchEvent(new MouseEvent('contextmenu',{bubbles:true,cancelable:true,button:2}))`);
  await evaluate(`(()=>{const field=document.querySelector('#field'),r=field.getBoundingClientRect();field.dispatchEvent(new MouseEvent('click',{bubbles:true,cancelable:true,clientX:r.left+r.width/2-60,clientY:r.top+r.height/2+40}))})()`);
  await evaluate(`document.querySelector('.hero-shortcuts button:nth-child(2)').click()`);
  await until('document.querySelector("[data-skill=A061]")');
  assert.equal(await evaluate('document.querySelector("[data-skill=A061] kbd").textContent'),'W');
  assert.equal(await evaluate('document.querySelector("[data-skill=A063] kbd").textContent'),'R');
  await key('w','KeyW');
  await until('document.querySelector(".touch-actions").textContent.includes("风暴之锤")');
  await key('Escape','Escape');
  await evaluate(`document.querySelector('.hero-shortcuts button:nth-child(2)').click();document.querySelector('.hero-shortcuts button:nth-child(3)').dispatchEvent(new MouseEvent('click',{bubbles:true,shiftKey:true}))`);
  await until('document.querySelectorAll(".selection-strip button").length === 2');
  await evaluate(`document.querySelector('.selection-strip button:first-child').click()`);
  assert.equal(await evaluate('document.querySelectorAll(".selection-strip button").length'),2);
  await key('s','KeyS');
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const run=(await createM3SaveStore(()=>true,()=>true).read()).run;return run.structures.every(tower=>tower.focusTarget===undefined)})()`);
  await evaluate('document.querySelector("#pause").click()');
  await key('a','KeyA');
  await evaluate(`(()=>{const marker=document.querySelector('.unit-marker.enemy'),r=marker.getBoundingClientRect();document.querySelector('#field').dispatchEvent(new MouseEvent('click',{bubbles:true,cancelable:true,clientX:r.left+r.width/2,clientY:r.top+r.height/2}))})()`);
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const run=(await createM3SaveStore(()=>true,()=>true).read()).run;return run.structures.length===2 && run.structures.every(tower=>tower.focusTarget===3000)})()`);
  await evaluate('document.querySelector("#pause").click()');
  await key('s','KeyS');
  await evaluate(`document.querySelector('.hero-shortcuts button:nth-child(2)').click();document.querySelector('.command-tools button:first-child').click();document.querySelector('.live-shop input').value='食人魔之斧';document.querySelector('.live-shop input').dispatchEvent(new Event('input'))`);
  await until('document.querySelector(".original-shop-buy")');
  assert.ok(await evaluate('document.querySelector(".goods-detail").textContent.includes("所选单位")'));
  await evaluate(`document.querySelector('.original-shop-buy').click();document.querySelector('.command-window>nav button:last-child').click()`);
  // Commands queue while paused; the confirmation is measured in real input time.
  await evaluate(`globalThis.confirm=()=>{throw new Error('Native confirmation dialog must not be used')};document.querySelector('[data-command="回收"]').click()`);
  assert.ok(await evaluate('document.querySelector("#feedback").textContent.includes("再次点击")'));
  await new Promise(resolve=>setTimeout(resolve,550));
  await evaluate(`document.querySelector('[data-command="回收"]').click()`);
  assert.ok(await evaluate('document.querySelector("#feedback").textContent.includes("再次点击")'));
  await evaluate(`document.querySelector('[data-command="回收"]').click()`);
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelectorAll(".hero-shortcuts button").length === 2');
  await evaluate(`document.querySelector('#pause').click()`);
  const snapshot=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');return (await createM3SaveStore(()=>true,()=>true).read()).run})()`);
  assert.ok(snapshot.inventory.some(item=>item.itemId==='i110' && item.slot===null),'Purchased equipment must leave the recycled buyer on the ground');
  assert.ok(!snapshot.structures.some(tower=>tower.id===900));
  assert.ok(snapshot.structures.some(tower=>tower.id===901));
  assert.equal(snapshot.structures.find(tower=>tower.id===901).focusTarget,undefined,'Stop must release focus on the entire selection');
  const dropped=snapshot.inventory.find(item=>item.id===1002);
  assert.equal(dropped.slot,null,'Clicking empty ground must drop the held item');
  assert.notDeepEqual(dropped.point,snapshot.worker,'The ground click must not be replaced with the owner feet');
  assert.ok(Math.hypot(dropped.point.x-snapshot.worker.x,dropped.point.y-snapshot.worker.y)<=1000);
  assert.deepEqual(errors,[]);
  console.log('PASS: original skill hotkeys, target mode, selected stop, point drop, selected buyer and timed hero recycle');
} finally {await browser.stop(ws);await server?.close();}
