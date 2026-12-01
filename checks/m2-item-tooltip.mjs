import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({server:{host:'127.0.0.1',port:0,watch:null}});
await server?.listen();
const base = process.env.M2_ORIGIN ?? server.resolvedUrls.local[0].replace(/\/$/,'');
const directory = process.env.M2_EVIDENCE_DIR ?? '/tmp/td3-item-tooltip-evidence';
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
  await mkdir(directory,{recursive:true});
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const state=newMatch('skill-tooltip-acceptance',42);state.clock.paused=true;
    const hero=newHero('H021');hero.level=18;hero.points=4;hero.ranks={A068:3,A069:2};
    state.structures=[{id:900,templateId:'H021',x:state.worker.x+150,y:state.worker.y,radius:72,population:20,qualification:null,pending:null,hero}];
    state.population=20;state.nextId=1000;state.inventory=[{id:901,itemId:'i109',towerId:900,slot:0,charges:0,point:{...state.worker}},{id:902,itemId:'i207',towerId:900,slot:1,charges:0,point:{...state.worker}}];
    state.inventory.push({id:903,itemId:'i262',slot:0,charges:0,point:{...state.worker}});
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelector(".hero-shortcuts")?.children.length === 2');
  await evaluate(`document.querySelector('.command-window>nav button:last-child').click();document.querySelector('.hero-shortcuts button:last-child').click()`);
  await until('document.querySelector("[data-skill=A067]")');

  async function hover(id) {
    const p=await evaluate(`(()=>{const r=document.querySelector('[data-item-id="${id}"]').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
    await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',...p});
    await until('!document.querySelector("#skill-tooltip").hidden');
    return evaluate('document.querySelector("#skill-tooltip").textContent');
  }
  const passive=await hover('i109');
  assert.match(passive,/巨人力量腰带/);assert.match(passive,/力量/);assert.match(passive,/携带生效/);assert.match(passive,/右键拿起/);assert.match(passive,/Alt＋Q/);
  await evaluate(`document.querySelector('.hero-shortcuts button:first-child').click()`);
  await until('document.querySelector("[data-item-id=i262]")');
  await hover('i262');
  await evaluate('document.querySelector("[data-item-id=i262]").focus();document.querySelector("[data-item-id=i262]").dispatchEvent(new MouseEvent("contextmenu",{bubbles:true,cancelable:true,button:2}))');
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true,'Right-click pickup must immediately hide the item tooltip');
  await new Promise(resolve=>setTimeout(resolve,1100));
  await evaluate('document.querySelector("[data-item-id=i262]").focus()');
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true,'Focus and periodic rebuild must not reopen the tooltip while carrying');
  await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:400,y:200});
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true);
  const {data:operationImage}=await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile(directory+'/right-click-clear.png',Buffer.from(operationImage,'base64'));
  await key('Escape','Escape');
  await hover('i262');
  await evaluate(`document.querySelector('.hero-shortcuts button:last-child').click()`);
  await until('document.querySelector("[data-item-id=i207]")');
  const active=await hover('i207');
  assert.match(active,/原力法杖/);assert.match(active,/合成材料/);assert.match(active,/点击施放/);
  await evaluate('document.querySelector("[data-item-id=i207]").click()');
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true,'Point targeting must hide the item tooltip');
  await evaluate('document.querySelector("[data-item-id=i207]").focus()');
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true);
  await key('Escape','Escape');
  await hover('i207');
  await evaluate('window.originalItem=document.querySelector("[data-item-id=i207]");document.querySelector("#pause").click()');
  await until('!window.originalItem.isConnected && !document.querySelector("#skill-tooltip").hidden');
  assert.match(await evaluate('document.querySelector("#skill-tooltip").textContent'),/原力法杖/);
  await evaluate('document.querySelector("#pause").click()');
  await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:400,y:200});
  await until('document.querySelector("#skill-tooltip").hidden');
  await evaluate('document.querySelector("[data-item-id=i109]").focus()');
  await until('!document.querySelector("#skill-tooltip").hidden');
  assert.match(await evaluate('document.querySelector("#skill-tooltip").textContent'),/巨人力量腰带/);
  for(const [width,height] of [[1366,768],[390,844]]) {
    await cmd('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
    await until(`innerWidth===${width}`);
    if(width===390) await evaluate(`document.querySelector('.touch-tools button:nth-child(2)').click()`);
    await until(`document.querySelector('[data-item-id="i207"]').checkVisibility()`);
    await hover('i207');
    assert.ok(await evaluate(`(()=>{const r=document.querySelector('#skill-tooltip').getBoundingClientRect();return r.left>=0&&r.top>=0&&r.right<=innerWidth&&r.bottom<=innerHeight})()`));
    const {data}=await cmd('Page.captureScreenshot',{format:'png'});await writeFile(directory+'/'+width+'.png',Buffer.from(data,'base64'));
  }
  await evaluate(`document.querySelector('.command-tools button').click()`);
  assert.equal(await evaluate('document.querySelector("#skill-tooltip").hidden'),true);
  assert.deepEqual(errors,[]);
  console.log('PASS: right-click carry and point targeting hide tooltips; focus/rebuild cannot reopen them; idle descriptions, keyboard focus and viewport bounds remain valid');
} finally {await browser.stop(ws);await server?.close();}
