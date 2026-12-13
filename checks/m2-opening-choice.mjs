import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-opening-choice-check-'});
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
  await cmd('Page.navigate',{url:base+'/m2.html?seed=47'});
  await until('document.querySelector("#difficulty")?.open');
  assert.equal(await evaluate('document.querySelector("#difficulty button").disabled'),true);
  await key('Escape','Escape');
  assert.equal(await evaluate('document.querySelector("#difficulty").open'),true);
  await evaluate(`(() => {
    const mode = document.querySelector('#difficulty select');
    mode.value = 'nightmare';
    mode.dispatchEvent(new Event('change'));
    document.querySelector('#difficulty label select').value = 'abyss';
    document.querySelector('#difficulty button').click();
  })()`);
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelectorAll("#choices button").length === 4');
  await until('document.querySelector(".command-window").getAttribute("aria-label") === "选择开局英雄"');
  const read=`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');return (await createM3SaveStore(()=>true,()=>true).read()).run})()`;
  const initial=await evaluate(read);
  assert.equal(initial.mode.mode,'nightmare');
  assert.equal(initial.mode.continuation,'abyss');
  assert.equal(initial.openingChoicesUnlocked,true);
  assert.ok(!initial.inventory.some(item=>item.itemId==='i004'));
  assert.equal(initial.inventory.filter(item=>item.itemId==='i401').length,1);
  assert.equal(initial.inventory.filter(item=>item.itemId==='i411').length,2);
  assert.equal(await evaluate('document.querySelector(".command-window>nav").hidden'),true);
  await key('Escape','Escape');
  assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'),false);
  await evaluate(`document.querySelector('.command-backdrop').click();document.querySelector('.command-window>nav button:last-child').click();document.querySelector('.command-tools button:first-child').click()`);
  assert.equal(await evaluate('document.querySelector(".command-window").getAttribute("aria-label")'),'选择开局英雄');
  assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'),false);
  await cmd('Emulation.setTouchEmulationEnabled',{enabled:true});
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});
  // Simulate mobile engines that reject the :open pseudo-class.
  await cmd('Page.enable');
  await cmd('Page.addScriptToEvaluateOnNewDocument', {source: `
    for (const [object, method] of [[CSS, 'supports'], [document, 'querySelector'], [Element.prototype, 'matches']]) {
      const original = object[method];
      object[method] = function(selector, ...args) {
        return original.call(this, selector.replace(':open', ':unsupported-open'), ...args);
      };
    }
  `});
  await evaluate('globalThis.__beforeOpeningReload=true');
  await cmd('Page.reload');
  await until('!globalThis.__beforeOpeningReload && document.querySelector("#field")?.dataset.ready === "true" && document.querySelector(".command-window")?.getAttribute("aria-label") === "选择开局英雄"');
  assert.equal(await evaluate('CSS.supports("selector(select:open)")'), false);
  assert.equal(await evaluate('document.querySelectorAll("#choices button").length'), 4);
  const restored=await evaluate(read);
  assert.equal(await evaluate('document.querySelector("#difficulty").open'),false);
  assert.deepEqual(restored.mode,initial.mode);
  assert.deepEqual(restored.openingCandidates,initial.openingCandidates);
  assert.deepEqual(restored.inventory,initial.inventory);
  for (const [width,height] of [[568,320],[844,390],[320,568],[390,844]]) {
    await cmd('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:true});
    await until('document.querySelectorAll("#choices button").length === 4');
    const rows = await evaluate(`new Set([...document.querySelectorAll('#choices button')].map(button => button.offsetTop)).size`);
    assert.equal(rows, width < 540 ? 2 : 1);
    const heroes = await evaluate(`[...document.querySelectorAll('#choices button')].map(button => {
      const rect = button.getBoundingClientRect();
      return [rect.top + 2, rect.bottom - 2].every(y =>
        button.contains(document.elementFromPoint(rect.x + rect.width / 2, y)));
    })`);
    assert.deepEqual(heroes,[true,true,true,true],`Hero choices clipped at ${width}x${height}`);
  }
  assert.equal(await evaluate('document.querySelector(".command-window>nav").hidden'),true);
  const point = await evaluate(`(() => {
    const rect = document.querySelector('#choices button').getBoundingClientRect();
    return {x:rect.x + rect.width / 2, y:rect.y + rect.height / 2};
  })()`);
  await cmd('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[point]});
  await cmd('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await until('document.querySelector(".command-backdrop").hidden');
  const chosen=await evaluate(read);
  assert.ok(chosen.openingCandidates.includes(chosen.openingCard));
  assert.equal(chosen.cards.filter(card=>card.card===chosen.openingCard).length,1);
  await evaluate(`document.querySelector('.command-tools button:first-child').click()`);
  await until('document.querySelector("[data-command=商品图鉴]") !== null');
  await evaluate('document.querySelector("[data-command=商品图鉴]").click()');
  await until('document.querySelector(".command-window").getAttribute("aria-label") === "商店"');
  await key('Escape','Escape');
  assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'),true);
  await evaluate(`globalThis.confirm=()=>true;document.querySelector('#restart').click()`);
  await until('document.querySelector("#difficulty").open');
  await evaluate('document.querySelector("#difficulty button:last-child").click()');
  assert.equal((await evaluate(read)).matchId,chosen.matchId);
  await evaluate(`document.querySelector('#restart').click()`);
  await until('document.querySelector("#difficulty").open');
  await evaluate(`(() => {
    const mode = document.querySelector('#difficulty select');
    mode.value = 'hard';
    mode.dispatchEvent(new Event('change'));
    document.querySelector('#difficulty button').click();
  })()`);
  await until('document.querySelector(".command-window").getAttribute("aria-label") === "选择开局英雄" && !document.querySelector(".command-backdrop").hidden');
  await until('document.querySelectorAll("#choices button:enabled").length === 4');
  const restarted=await evaluate(read);
  assert.equal(restarted.mode.mode,"hard");
  assert.notEqual(restarted.matchId,chosen.matchId);
  assert.equal(restarted.openingCard,null);
  assert.equal(restarted.openingChoicesUnlocked,true);
  assert.ok(!restarted.inventory.some(item=>item.itemId==='i004'));
  await evaluate('document.dispatchEvent(new Event("freeze"))');
  await until('document.querySelector("#pause").textContent === "继续"');
  const lastChoice = await evaluate(`(() => {
    const button = document.querySelector('#choices button:last-child');
    const rect = button.getBoundingClientRect();
    return {card:button.dataset.icon, point:{x:rect.x + rect.width / 2, y:rect.y + rect.height / 2}};
  })()`);
  await cmd('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[lastChoice.point]});
  await cmd('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await until('document.querySelector(".command-backdrop").hidden');
  const pausedChoice = await evaluate(read);
  assert.equal(pausedChoice.openingCard, lastChoice.card);
  assert.equal(pausedChoice.clock.paused, true);
  assert.equal(pausedChoice.cards.filter(card => card.card === lastChoice.card).length, 1);
  assert.deepEqual(errors,[]);
  console.log('PASS: starter automatically consumed once, mandatory desktop/mobile choice, blocked dismissal, restore and normal close after choosing');
} finally {await browser.stop(ws);await server?.close();}
