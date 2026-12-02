import assert from 'node:assert/strict';
import {mkdir,writeFile} from 'node:fs/promises';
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
async function capture(name) {
  await mkdir('/tmp/td3-warcraft-evidence',{recursive:true});
  const {data}=await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile('/tmp/td3-warcraft-evidence/'+name,Buffer.from(data,'base64'));
}
try {
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete"');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('warcraft-ui',42);state.clock.paused=true;state.openingCard='i558';
    state.structures=['H019','H019','H021'].map((templateId,index)=>({id:900+index,templateId,hero:newHero(templateId),x:state.worker.x+160+index*160,y:state.worker.y,radius:48,population:20,pending:null,qualification:null}));
    state.population=60;state.populationLimit=90;state.nextId=4000;
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelectorAll(".hero-shortcuts button").length===4');
  if(await evaluate('!document.querySelector(".command-backdrop").hidden')) await key('Escape','Escape');
  await key('F1','F1');
  await until('document.querySelector(".unit-info h2").textContent.includes("流浪")');
  await evaluate(`document.querySelector('.hero-shortcuts button:nth-child(3)').dispatchEvent(new MouseEvent('click',{bubbles:true,shiftKey:true}));document.querySelector('.hero-shortcuts button:nth-child(4)').dispatchEvent(new MouseEvent('click',{bubbles:true,shiftKey:true}))`);
  await until('document.querySelectorAll(".selection-strip button").length===3');
  await key('Tab','Tab');
  await until('document.querySelector(".unit-info h2").textContent.includes("流浪")');
  await key('Tab','Tab');
  await until('document.querySelector(".unit-info h2").textContent.includes("小小")');
  await key('1','Digit1',2);
  await key('F8','F8');
  await key('1','Digit1',8);
  await key('1','Digit1');
  await until('document.querySelectorAll(".selection-strip button").length===4');
  const before=await evaluate('document.querySelector("#field").dataset.cameraFocus');
  await evaluate(`(()=>{const map=document.querySelector('.command-minimap'),r=map.getBoundingClientRect();map.dispatchEvent(new MouseEvent('click',{clientX:r.left+r.width*.2,clientY:r.top+r.height*.2,bubbles:true}))})()`);
  await until('document.querySelector("#field").dataset.cameraFocus!=='+JSON.stringify(before));
  await key('F8','F8');
  await key('h','KeyH');
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();return row?.run.unitStances?.[-1]?.kind==='hold'})()`);
  await evaluate('document.querySelector("#pause").click()');
  await capture('desktop.png');
  for (const [width,height] of [[320,568],[390,844],[430,932],[844,390]]) {
    await cmd('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:true});
    await cmd('Emulation.setTouchEmulationEnabled',{enabled:true});
    await until('document.querySelector(".touch-tools").getBoundingClientRect().height>0');
    async function tap(selector) {
      const point = await evaluate(`(() => {
        const node = document.querySelector(${JSON.stringify(selector)}), r = node.getBoundingClientRect();
        if (!r.width || !r.height || !node.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))) throw Error('Unreachable '+${JSON.stringify(selector)});
        return {x:r.x+r.width/2,y:r.y+r.height/2,id:1};
      })()`);
      await cmd('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[point]});
      await cmd('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
    }
    await capture(`mobile-battle-${width}.png`);
    assert.ok(await evaluate(`document.querySelector('.extra-touch-tools').hidden`));
    await tap('#touch-tools-menu');
    await capture(`mobile-tools-${width}.png`);
    assert.ok(await evaluate(`(() => {
      const buttons=[...document.querySelectorAll('.extra-touch-tools button')];
      return buttons.every(button => {const r=button.getBoundingClientRect();return r.width>=44&&r.height>=44&&r.left>=0&&r.right<=innerWidth&&r.top>=0&&r.bottom<=innerHeight});
    })()`));
    const commandWidth = await evaluate(`document.querySelector('.twelve-slots button').getBoundingClientRect().width`);
    await tap('#touch-map');
    assert.equal(await evaluate(`document.querySelector('.twelve-slots button').getBoundingClientRect().width`), commandWidth, 'Minimap must not squeeze commands');
    assert.ok(await evaluate(`document.querySelector('.extra-touch-tools').hidden`));
    await tap('#mobile-menu');
    await capture(`mobile-menu-${width}.png`);
    await tap('.mobile-camera-menu');
    await tap('#mobile-menu');
    await tap('.mobile-camera-menu');
    const layout=await evaluate(`(()=>{const r=document.querySelector('#field').getBoundingClientRect();return {height:r.height,overflow:document.documentElement.scrollWidth>innerWidth}})()`);
    assert.equal(layout.overflow,false);assert.ok(layout.height>=150,JSON.stringify({width,height,...layout}));

    assert.ok(await evaluate('document.querySelector(".command-minimap").getBoundingClientRect().height>0'));
    assert.ok(await evaluate(`(()=>{const r=document.querySelector('.twelve-slots button').getBoundingClientRect();return r.top>=0&&r.bottom<=innerHeight})()`), 'Commands must remain visible with the minimap expanded');
    await capture(`mobile-map-${width}.png`);
    await tap('#touch-tools-menu');
    await tap('#touch-map');
  }
  // Install a genuine terminal snapshot after releasing the application's writer lock.
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});await until('location.pathname.endsWith("save.ts") && document.readyState==="complete"');
  await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const store=createM3SaveStore(()=>true,()=>true);const row=await store.read();const run=row.run;run.phase='failed';run.wave=12;run.result={reason:'capacity',atUs:run.queue.nowUs,points:71};run.queue.pending=[];await store.withWriter(writer=>writer.commit(row,row.profile,run,row.migration))})()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector(".failure-dialog")?.open');
  assert.ok(await evaluate('document.querySelector("#failure-details").textContent.includes("71 / 70")'));
  await until('!document.querySelector("#failure-restart").disabled');
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});
  await mkdir('/tmp/td3-warcraft-evidence',{recursive:true});
  const shot=await cmd('Page.captureScreenshot',{format:'png'});await writeFile('/tmp/td3-warcraft-evidence/failure-mobile.png',Buffer.from(shot.data,'base64'));
  const box=await evaluate(`(()=>{const r=document.querySelector('.failure-dialog').getBoundingClientRect();return {x:r.x,y:r.y,right:r.right,bottom:r.bottom}})()`);
  assert.ok(box.x>=0&&box.y>=0&&box.right<=390&&box.bottom<=844);
  await evaluate('document.querySelector("#failure-inspect").click()');
  assert.equal(await evaluate('document.querySelector(".failure-dialog").open'),false);
  await cmd('Page.reload');await until('document.querySelector(".failure-dialog")?.open');
  await until('!document.querySelector("#failure-restart").disabled');
  await evaluate('document.querySelector("#failure-restart").click()');
  try { await until('!document.querySelector(".failure-dialog").open && document.querySelectorAll("#choices button").length===4'); }
  catch(error) { console.log(await evaluate(`({restartDisabled:document.querySelector('#restart').disabled,feedback:document.querySelector('#feedback').textContent,save:document.querySelector('#save').textContent,choices:document.querySelectorAll('#choices button').length,dialog:document.querySelector('.failure-dialog').open})`));throw error; }
  assert.ok(await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();return row.run.matchId!=='warcraft-ui'&&row.run.phase==='running'&&row.run.rulesMode==='team-one'})()`));
  assert.deepEqual(errors,[]);
  console.log('PASS: subgroup Tab, append control group, F1/F8, live minimap, hold, mobile tools and terminal dialog reload');
} finally {await browser.stop(ws);await server?.close();}
