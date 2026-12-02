import assert from 'node:assert/strict';
import {mkdir,writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {homedir} from 'node:os';
import {join} from 'node:path';
import {pathToFileURL} from 'node:url';
const {createChrome} = await import(pathToFileURL(process.env.TD3_CHROME_HELPER ?? join(homedir(), '.agents/skills/oil-ui/scripts/chrome.mjs')).href);
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-parity-controls-'});
const ws=new WebSocket(await browser.launch());
await new Promise(resolve=>ws.addEventListener('open',resolve,{once:true}));
let seq=0;const pending=new Map();const errors=[];
ws.addEventListener('message',event=>{const data=JSON.parse(event.data);if(data.method==='Runtime.exceptionThrown')errors.push(data.params.exceptionDetails.text);const p=pending.get(data.id);if(p){pending.delete(data.id);data.error?p.reject(new Error(data.error.message)):p.resolve(data.result);}});
function send(method,params={},sessionId){return new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params,sessionId}));});}
const {targetId}=await send('Target.createTarget',{url:'about:blank'});
const {sessionId}=await send('Target.attachToTarget',{targetId,flatten:true});
const cmd=(method,params={})=>send(method,params,sessionId);
async function evaluate(expression){const r=await cmd('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value;}
async function until(expression, attempts = 150) {
  let failure;
  for (let i = 0; i < attempts; i++) {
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
  await mkdir('/tmp/td3-parity-controls',{recursive:true});
  const {data}=await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile('/tmp/td3-parity-controls/'+name,Buffer.from(data,'base64'));
}
async function clickAt(x, y, button = 'left') {
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', x, y});
  await cmd('Input.dispatchMouseEvent', {type: 'mousePressed', x, y, button, clickCount: 1});
  await cmd('Input.dispatchMouseEvent', {type: 'mouseReleased', x, y, button, clickCount: 1});
}
async function click(selector) {
  const point = await evaluate(`(() => {const node=document.querySelector(${JSON.stringify(selector)}), r=node.getBoundingClientRect();
    const x=r.x+r.width/2,y=r.y+r.height/2;
    return {x,y};})()`);
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', ...point});
  await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
  assert.ok(await evaluate(`document.querySelector(${JSON.stringify(selector)}).contains(document.elementFromPoint(${point.x},${point.y}))`), 'Unreachable ' + selector);
  await clickAt(point.x, point.y);
}
try {
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride', {width: 1440, height: 900, deviceScaleFactor: 1, mobile: false});
  await cmd('Page.navigate', {url: base + '/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');
    const run=newMatch('client-parity-controls',42);run.clock.paused=true;run.openingCard='i558';run.gold=20000;
    const first={id:900,templateId:'H019',hero:newHero('H019'),x:run.worker.x+192,y:run.worker.y,
      radius:48,population:20,pending:null,qualification:null,mana:20,manaMaximum:100,
      life:{hp:500,maximum:1000,staticMaximum:1000,lastUs:0,regen:0},
      heroSpellReady:{A061:5_000_000},skullReadyUs:9_000_000,bloodlust:{untilUs:4_000_000,amount:.2},
      godsStrength:{untilUs:7_000_000,rank:1,variant:'A063'},runeBuffs:{i719:9_000_000},pressTheAttack:{untilUs:8_000_000,rank:1}};
    first.hero.ranks={A061:1,A063:1};first.autoModes={A061:false,A063:false};
    run.structures=[first,{...first,id:901,x:first.x+240,templateId:'H021',hero:newHero('H021')}];
    run.population=40;run.populationLimit=90;
    run.inventory=[{id:1001,itemId:'i255',towerId:900,slot:0,charges:3,point:{x:first.x,y:first.y}},
      {id:1002,itemId:'i276',towerId:900,slot:1,charges:0,point:{x:first.x,y:first.y}}];
    run.enemies=[{id:3000,unitId:'m001',x:first.x-300,y:first.y-250,hp:100000,maxHp:100000,mana:0,manaMax:0,
      manaTickUs:0,armor:0,points:1,layer:'ground',radius:16,speed:0,waypoint:0,previousWaypoint:null,initialOverlaps:[],wave:1,
      stunUntilUs:3_000_000,coldArrow:{factor:.8,expiresUs:6_000_000}}];
    run.enemies.push({...run.enemies[0],id:3001,x:first.x+300,abilities:['Amim'],stunUntilUs:undefined,coldArrow:undefined});
    run.nextId=4000;
    const store=createM3SaveStore(()=>true,()=>true);
    await store.withWriter(writer=>writer.commit(undefined,{score:0,claims:[]},run,{source:'none'}));
  })()`);
  await cmd('Page.navigate', {url: base + '/m2.html'});
  // This checks input behavior on the development server; production cold-start timing has its own loading check.
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelectorAll(".hero-shortcuts button").length===3', 400);
  if (await evaluate('!document.querySelector(".command-backdrop").hidden')) await key('Escape', 'Escape');
  await key('F1', 'F1');
  await key('F1', 'F1');
  await until('document.querySelector("[data-skill=A061] .skill-cooldown")?.textContent==="5"');
  assert.equal(await evaluate('document.querySelector("[data-item-id=i255] .item-charges").textContent'), '3');
  assert.equal(await evaluate('document.querySelector("[data-item-id=i255] .skill-cooldown").textContent'), '9');
  assert.equal(await evaluate(`document.querySelector('[data-selection-id="900"] .health').hidden`), false);
  assert.equal(await evaluate(`document.querySelector('[data-selection-id="900"] .mana').hidden`), false);
  assert.ok(await evaluate(`document.querySelector('[data-command="攻击"]').classList.contains('original-command')`));
  assert.ok(await evaluate(`document.querySelector('[data-buff=Bblo]').getAttribute('aria-label').includes('剩余 4 秒')`));
  assert.ok(await evaluate(`document.querySelector('[data-buff=B046]').getAttribute('aria-label').includes('剩余 7 秒')`));
  assert.ok(await evaluate(`document.querySelector('[data-buff=B052]').getAttribute('aria-label').startsWith('力量神符')`));
  assert.ok(await evaluate(`document.querySelector('[data-buff=pressTheAttack]').classList.contains('text-buff')`));
  await click('[data-buff=Bblo]');
  await until('!document.querySelector(".unit-buff-details").hidden');
  assert.ok(await evaluate('document.querySelector(".unit-buff-details").textContent.includes("攻击速度提高")'));
  await key('F1', 'F1');
  await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
  assert.equal(await evaluate('document.activeElement.dataset.buff'), 'Bblo', 'Status focus survives a command-panel rebuild');
  await until('document.querySelector(".command-minimap").dataset.terrain === "true"');
  assert.ok(await evaluate(`(async()=>{const {map}=await import('/src/game/m2/map.ts');
    const points=JSON.parse(document.querySelector('.command-minimap').dataset.viewFootprint);
    return points.length>=3 && points.every(p=>p.x>=map.bounds.minX-.01&&p.x<=map.bounds.maxX+.01&&p.y>=map.bounds.minY-.01&&p.y<=map.bounds.maxY+.01);})()`));

  // A body click above the legacy 30 px selection circle must still select this model.
  for (let i=0;i<8;i++) await click('#zoom-in');
  await until('Number(document.querySelector("#field").dataset.cameraZoom)===4');
  await key('F8', 'F8');
  await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
  const upperBody = await evaluate(`(() => {const r=document.querySelector('[data-unit-id="ally900"]').getBoundingClientRect();
    return {x:r.x+r.width/2,y:r.y+r.height/2-16};})()`);
  await clickAt(upperBody.x, upperBody.y);
  await until(`document.querySelector('[data-selection-id="900"]')?.getAttribute('aria-pressed')==='true'`);
  await capture('model-body-hit.png');
  await key('w', 'KeyW');
  const empty = await evaluate(`(()=>{const r=document.querySelector('#field').getBoundingClientRect();return {x:r.x+40,y:r.y+40}})()`);
  const enemyPoint = await evaluate(`(()=>{const r=document.querySelector('[data-unit-id="enemy3000"]').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', ...enemyPoint});
  await until('document.querySelector("#field").dataset.commandMode === "target"');
  await until('document.querySelector("#field").dataset.targetShape === "circle" && Number(document.querySelector("#field").dataset.targetCastRange)>0');
  await capture('spell-range-and-area.png');
  await key('Escape', 'Escape');
  await until('document.querySelector("#field").dataset.targetShape === "" && document.querySelector("#field").dataset.targetCastRange === ""');
  await click('[data-item-id=i276]');
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', ...empty});
  await until('document.querySelector("#field").dataset.commandMode === "invalid"');
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', ...enemyPoint});
  await until('document.querySelector("#field").dataset.commandMode === "target" && document.querySelector("#field").dataset.targetEligible === "3000"');
  const immunePoint = await evaluate(`(()=>{const r=document.querySelector('[data-unit-id="enemy3001"]').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
  await cmd('Input.dispatchMouseEvent', {type: 'mouseMoved', ...immunePoint});
  await until('document.querySelector("#field").dataset.commandMode === "invalid" && document.querySelector("#field").dataset.targetUnit === "3001"');
  await capture('immune-target.png');
  await key('Escape', 'Escape');
  await until('document.querySelector("#field").dataset.targetEligible === ""');
  assert.equal(await evaluate('document.querySelector(".touch-actions").hidden'), true);

  for (const camera of ['#rotate-right', '#view-top', '#view-oblique']) {
    await click(camera);
    await key('F1','F1'); await key('F1','F1');
    await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
    const point = await evaluate(`(()=>{const r=document.querySelector('[data-unit-id="ally901"]').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
    await clickAt(point.x, point.y);
    await until(`document.querySelector('[data-selection-id="901"]')?.getAttribute('aria-pressed')==='true'`);
  }
  const enemy = await evaluate(`(()=>{const r=document.querySelector('[data-unit-id="enemy3000"]').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
  await clickAt(enemy.x, enemy.y);
  await until(`document.querySelector('.unit-info h2').textContent==='农民'`);
  assert.equal(await evaluate('document.querySelectorAll(".unit-buffs button").length'), 2);
  assert.equal(await evaluate('document.querySelector(".six-slots .skill-cooldown")'), null);
  await key('F1', 'F1');

  // Keyboard navigation stays in a window and returns to its actual opener.
  await click('.command-tools button:first-child');
  await evaluate('document.querySelector(".command-window>nav button:last-child").focus()');
  await key('Tab', 'Tab');
  assert.ok(await evaluate('document.querySelector(".command-window").contains(document.activeElement)'));
  await key('Escape', 'Escape');
  assert.ok(await evaluate('document.activeElement===document.querySelector(".command-tools button:first-child")'));

  const before = await evaluate('document.querySelector("#field").dataset.cameraFocus');
  const minimap = await evaluate(`(()=>{const r=document.querySelector('.command-minimap').getBoundingClientRect();return {x:r.x,y:r.y,w:r.width,h:r.height}})()`);
  await cmd('Input.dispatchMouseEvent', {type:'mousePressed',x:minimap.x+minimap.w*.25,y:minimap.y+minimap.h*.25,button:'left',clickCount:1});
  await cmd('Input.dispatchMouseEvent', {type:'mouseMoved',x:minimap.x+minimap.w*.75,y:minimap.y+minimap.h*.75,buttons:1});
  await cmd('Input.dispatchMouseEvent', {type:'mouseReleased',x:minimap.x+minimap.w*.75,y:minimap.y+minimap.h*.75,button:'left',clickCount:1});
  await until('document.querySelector("#field").dataset.cameraFocus!=='+JSON.stringify(before));
  await key('F1','F1'); await key('F1','F1');
  await capture('hud-and-minimap.png');
  await until('document.querySelector(".unit-portrait").dataset.portraitStatus === "animated"');
  const portraitFrame = await evaluate('document.querySelector(".unit-portrait").dataset.portraitFrame');
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:2,mobile:true});
  await cmd('Emulation.setTouchEmulationEnabled',{enabled:true});
  await until('document.querySelector(".portrait-canvas").hidden');
  const buffTarget = await evaluate(`(()=>{const n=document.querySelector('[data-buff=Bblo]'),r=n.getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2,width:r.width,height:r.height,id:1}})()`);
  assert.ok(buffTarget.width >= 44 && buffTarget.height >= 44);
  await cmd('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x:buffTarget.x,y:buffTarget.y,id:1}]});
  await cmd('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await until('!document.querySelector(".unit-buff-details").hidden && document.querySelector("#skill-tooltip").hidden');
  await capture('phone-buff-details.png');
  await click('#pause');
  await until(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');return (await createM3SaveStore(()=>true,()=>true).read()).run.queue.nowUs>1_000_000})()`);
  assert.equal(await evaluate('document.querySelector(".unit-portrait").dataset.portraitFrame'), portraitFrame, 'Hidden phone portrait must not keep rendering');
  await click('#pause');
  await capture('phone-hidden-portrait.png');
  assert.deepEqual(errors, []);
  console.log('PASS: physical body/rotated selection, target cursor, shared cooldown/charges, native command art, selection vitals, minimap drag, dialog focus, source buffs, 44px touch targets and stopped hidden portrait');
} catch (error) {
  console.log(await evaluate(`({field:{...document.querySelector('#field')?.dataset}, feedback:document.querySelector('#feedback')?.textContent,
    prompt:document.querySelector('.touch-actions')?.textContent, selected:document.querySelector('.unit-info h2')?.textContent,
    loading:document.querySelector('#loading-status')?.textContent, heroes:document.querySelector('.hero-shortcuts')?.children.length})`));
  console.log('Runtime errors:', errors);
  await capture('failure.png');
  throw error;
} finally {await browser.stop(ws);await server?.close();}
