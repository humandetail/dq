import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-exchange-skins-check-'});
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
async function clickCommand(selector) {
  await until(`document.querySelector('${selector}:enabled')?.getClientRects().length > 0`);
  await evaluate(`document.querySelector('${selector}').click()`);
}
const skinMenu = '[data-command="换肤"]';
const checkpoint=`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');return (await createM3SaveStore(()=>true,()=>true).read()).run})()`;
try {
  await cmd('Runtime.enable');await cmd('Page.bringToFront');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:768,deviceScaleFactor:1,mobile:false});
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
  await evaluate(`(async()=>{
    const {newMatch,restoreHeroState}=await import('/src/game/m2/match.ts');const {newHero}=await import('/src/game/m2/hero.ts');
    const {createM3SaveStore}=await import('/src/game/m2/save.ts');const state=newMatch('ssr-skins-ui',47);
    state.weeklyHero='i507';state.openingCard=state.openingCandidates[0];state.inventory=[];state.wave=41;state.population=20;state.gold=100000;
    const hero=newHero('H019');hero.ranks={A061:1};hero.paid=['A061'];
    state.structures=[{id:900,x:state.worker.x-200,y:state.worker.y+150,templateId:'H019',hero,population:20,radius:72,pending:null,qualification:null}];
    state.structures.push({id:950,x:state.worker.x+300,y:state.worker.y,templateId:'n001',population:5,radius:72,pending:null,qualification:null});
    state.population+=5;
    state.cards=[0,1,2].map(slot=>({id:901+slot,card:'i551',slot,hp:75,charges:1,point:{...state.worker}}));state.nextId=1000;
    restoreHeroState(state,false);
    await createM3SaveStore(()=>true,()=>true).withWriter(w=>w.commit(undefined,{score:1000,claims:[]},state,{source:'none'}));
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && !document.querySelector("#pause").disabled');
  await clickCommand('.hero-shortcuts button:first-child');
  const cast = async key => {
    await cmd('Input.dispatchKeyEvent', {type:'keyDown', key, code:'Key'+key.toUpperCase()});
    await until('document.querySelector("#field").dataset.commandMode === "target"');
    await evaluate(`(() => {
      const canvas = document.querySelector('#field');
      const rect = canvas.getBoundingClientRect();
      canvas.dispatchEvent(new MouseEvent('click', {bubbles:true,
        clientX:rect.left + rect.width * .6, clientY:rect.top + rect.height * .4}));
    })()`);
    await until('document.querySelector("#field").dataset.commandMode !== "target"');
  };
  await until('!!document.querySelector("[data-command=闪烁]")');
  const startWorker = (await evaluate(checkpoint)).worker;
  await cmd('Input.dispatchKeyEvent', {type:'keyDown', key:'t', code:'KeyT'});
  await evaluate(`(async () => {
    const {map} = await import('/src/game/m2/map.ts');
    const canvas = document.querySelector('.command-minimap');
    const rect = canvas.getBoundingClientRect();
    const {minX,minY,maxX,maxY} = map.bounds;
    canvas.dispatchEvent(new MouseEvent('click',{bubbles:true,
      clientX:rect.left + rect.width * (map.worker.x+300-minX)/(maxX-minX),
      clientY:rect.top + rect.height * (maxY-map.worker.y)/(maxY-minY)}));
  })()`);
  await until(`(${checkpoint}).then(run=>!run.structures.some(t=>t.id===950))`);
  await cmd('Input.dispatchKeyEvent', {type:'keyDown',key:'PageUp',code:'PageUp'});
  await until('document.querySelector("#field").dataset.cameraHeight === "600"');
  await cmd('Input.dispatchKeyEvent', {type:'keyDown',key:'Home',code:'Home'});
  await until('document.querySelector("#field").dataset.cameraHeight === "500"');
  await cast('q');
  await until(`(${checkpoint}).then(run=>run.worker.x !== ${startWorker.x})`);
  await clickCommand('[data-command="能量圈"]');
  await until('document.querySelector("[data-command=传送]")');
  await cast('q');
  await until(`(${checkpoint}).then(run=>!!run.circlePoint)`);
  const movedCircle = (await evaluate(checkpoint)).circlePoint;
  await cast('x');
  await until(`(${checkpoint}).then(run=>!!run.saleReadyUs)`);
  await evaluate(`document.querySelector('.hero-shortcuts button:last-child').click()`);
  await clickCommand(skinMenu);
  await until('document.querySelector("[data-skin=default]")?.disabled');
  await new Promise(resolve => setTimeout(resolve, 1500));
  assert.equal(await evaluate('document.querySelectorAll("[data-skin].original-icon-tile").length'), 4);
  await cmd('Input.dispatchKeyEvent',{type:'keyDown',key:'Escape',code:'Escape'});
  await clickCommand(skinMenu);
  await clickCommand('[data-command="返回"]');
  const before=await evaluate(checkpoint);
  for (const [choice,unit] of [['S013','G049'],['S014','G054'],['default','H019']]) {
    await clickCommand(skinMenu);
    await clickCommand(`[data-skin="${choice}"]`);
    await until(`(${checkpoint}).then(run=>run.structures.find(t=>t.id===900).templateId === '${unit}')`);
  }
  const restored=await evaluate(checkpoint);
  assert.deepEqual(restored.structures[0].hero.natural,before.structures[0].hero.natural);
  assert.deepEqual(restored.structures[0].hero.ranks,{A061:1});
  await clickCommand('.command-tools button:first-child');
  await until('document.querySelector("[data-command=武器铺一]") !== null');
  const originalArt = await evaluate(`(async () => {
    const {originalIconUrl} = await import('/src/m2-icons.ts');
    const matches = (label, id) => getComputedStyle(document.querySelector('[data-command="' + label + '"]'))
      .backgroundImage.includes(originalIconUrl(id));
    return [matches('武器铺一','w003'), matches('下一页','i400'),
      getComputedStyle(document.querySelector('[data-command=返回]')).backgroundImage.includes('command-cancel.png')];
  })()`);
  assert.deepEqual(originalArt, [true, true, true]);
  await mkdir('docs/evidence/ssr-and-skins',{recursive:true});
  const desktop = await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile('docs/evidence/ssr-and-skins/market.png',Buffer.from(desktop.data,'base64'));
  await cmd('Input.dispatchKeyEvent', {type:'keyDown', key:'Alt', code:'AltLeft'});
  await clickCommand('[data-shop="w021"]');
  await clickCommand('[data-goods="s023"]');
  await until(`(${checkpoint}).then(run=>run.welfareGoldClaimed)`);
  await until('document.querySelector("[data-goods=s023]")?.disabled');
  await clickCommand('[data-shop="w013"]');
  await until('document.querySelector("[data-goods=i360]")');
  await clickCommand('[data-command="下一页"]');
  await until('document.querySelector("[data-goods=i507]")');
  await clickCommand('[data-command="下一页"]');
  await until('document.querySelector("[data-goods=s024]")');
  await clickCommand('[data-shop="w003"]');
  await until('document.querySelector(".unit-portrait").dataset.contentId === "w003"');
  await clickCommand('[data-goods="i211"]');
  await until(`(${checkpoint}).then(run=>run.inventory.some(item=>item.itemId==="i211" && item.towerId===900))`);
  await clickCommand('[data-shop="w103"]');
  await until('document.querySelector("[data-goods=i145]") !== null');
  await clickCommand('[data-command="下一页"]');
  await until('document.querySelector("[data-goods=i202]") !== null');
  await clickCommand('[data-command="下一页"]');
  await until('document.querySelector("[data-goods=i282]") !== null');
  await clickCommand('.command-tools button:first-child');
  await until('document.querySelector("[data-command=商品图鉴]") !== null');
  await clickCommand('[data-command="下一页"]');
  await until('document.querySelector("[data-command=橙色成品商店]") !== null');
  await clickCommand('[data-command="下一页"]');
  await clickCommand('[data-command="商城英雄兑换商店一"]');
  await until('document.querySelector(".command-dock").dataset.vendor === "w105"');
  assert.equal(await evaluate('document.querySelectorAll("[data-hero-exchange]").length'),17);
  assert.equal(await evaluate('document.querySelectorAll(".twelve-slots [data-goods]").length'),11);
  await clickCommand('[data-shop="w125"]');
  await until('document.querySelector(".command-dock").dataset.vendor === "w125"');
  assert.equal(await evaluate('document.querySelectorAll(".twelve-slots [data-goods]").length'),3);
  await clickCommand('[data-shop="w105"]');
  await cmd('Input.dispatchKeyEvent', {type:'keyUp', key:'Alt', code:'AltLeft'});
  for (const [offer,card] of [['i543','i543'],['i542','i542'],['i541','i541']]) {
    await until(`document.querySelector('[data-hero-exchange="${offer}"]')?.disabled === false`);
    await clickCommand(`[data-goods="${offer}"]`);
    await until(`(${checkpoint}).then(run=>run.mallHeroClaims?.includes('${offer}') && run.cards.some(c=>c.card==='${card}'))`);
  }
  await until(`document.querySelector('[data-goods="i621"]').disabled`);
  assert.equal((await evaluate(checkpoint)).cards.filter(c=>c.card==='i551').length,0);
  await cmd('Page.reload');
  await until('document.querySelector("#field")?.dataset.ready === "true" && !document.querySelector("#pause").disabled');
  assert.deepEqual((await evaluate(checkpoint)).circlePoint, movedCircle);
  assert.ok((await evaluate(checkpoint)).inventory.some(item=>item.itemId==='i211' && item.towerId===900));
  assert.deepEqual((await evaluate(checkpoint)).mallHeroClaims,['i543','i542','i541']);
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});
  await evaluate(`document.querySelector('.hero-shortcuts button:last-child').click()`);
  await clickCommand(skinMenu);
  await clickCommand('[data-skin="S013"]');
  await until(`(${checkpoint}).then(run=>run.structures[0].templateId === 'G049')`);
  await clickCommand(skinMenu);
  await until('document.querySelector("[data-skin=S013]")?.disabled');
  assert.match(await evaluate('document.querySelector("#feedback").innerText'), /普通装备掉在脚边/);
  const shot=await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile('docs/evidence/ssr-and-skins/mobile-skin.png',Buffer.from(shot.data,'base64'));
  assert.deepEqual(errors,[]);
  console.log('PASS: worker blink/recycle, camera height, circle teleport/sale and reload, welfare, weekly stock, desktop/mobile skin switching and reset, exact attributes/skills after reset, map shops, stock pages, buyer inventory, 17 exchange offers, three distinct SSR exchanges and reload');
} finally {await browser.stop(ws);await server?.close();}
