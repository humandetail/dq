import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
async function player() {
const browser=createChrome({prefix:'td3-opening-choice-check-'});
const ws=new WebSocket(await browser.launch());
await new Promise(resolve=>ws.addEventListener('open',resolve,{once:true}));
let seq=0;const pending=new Map();const errors=[];
ws.addEventListener('message',event=>{const data=JSON.parse(event.data);if(data.method==='Runtime.exceptionThrown')errors.push(data.params.exceptionDetails.exception?.description ?? data.params.exceptionDetails.text);const p=pending.get(data.id);if(p){pending.delete(data.id);data.error?p.reject(new Error(data.error.message)):p.resolve(data.result);}});
function send(method,params={},sessionId){return new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params,sessionId}));});}
const {targetId}=await send('Target.createTarget',{url:'about:blank'});
const {sessionId}=await send('Target.attachToTarget',{targetId,flatten:true});
const cmd=(method,params={})=>send(method,params,sessionId);
async function evaluate(expression){const r=await cmd('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value;}
async function until(expression) {
  let failure;
  for (let i = 0; i < 400; i++) {
    try {
      if (await evaluate(expression)) return;
    } catch (error) {
      failure = error;
    }
    await new Promise(resolve => setTimeout(resolve, 150));
  }
  throw new Error('timeout ' + expression + JSON.stringify(errors) + await evaluate('document.body.innerText.slice(0,500)'), {cause: failure});
}
async function project(x,z,y=0) {
  return evaluate(`(() => {
    const field = document.querySelector('#field');
    const m = field.dataset.cameraProjection.split(',').map(Number);
    const rect = field.getBoundingClientRect();
    const x = ${x}/100, y = ${y}, z = ${z}/100;
    const w = m[3]*x+m[7]*y+m[11]*z+m[15];
    return {x:rect.left+(1+(m[0]*x+m[4]*y+m[8]*z+m[12])/w)*rect.width/2,
      y:rect.top+(1-(m[1]*x+m[5]*y+m[9]*z+m[13])/w)*rect.height/2};
  })()`);
}
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1280,height:800,deviceScaleFactor:1,mobile:false});
  return {cmd,evaluate,until,errors,project,close:()=>browser.stop(ws),
    click:selector=>evaluate(`document.querySelector(${JSON.stringify(selector)}).click()`)};
}
const host = await player();
const guest = await player();
const ready = '.coop-room [data-ready]';
const canReady = 'document.querySelector(".coop-room[open] [data-ready]:enabled")';
const active = 'document.querySelector("#field")?.dataset.ready === "true"';
try {
  await host.cmd('Page.navigate',{url:base+'/m2.html?seed=47#host'});
  await host.until('document.querySelector("#difficulty")?.open');
  await host.evaluate(`const mode = document.querySelector("#difficulty select");mode.value="normal";mode.dispatchEvent(new Event("change"))`);
  await host.click('#difficulty button');
  await host.until('document.querySelector(".coop-room p")?.textContent.includes("邀请链接")');
  const url = await host.evaluate('document.querySelector(".coop-room input").value');
  console.log('Host listening');
  await guest.cmd('Page.navigate',{url});
  for (const client of [host,guest]) {
    await client.until('!!'+canReady);
    await client.click(ready);
  }
  for (const client of [host,guest]) await client.until(active+' && document.querySelectorAll("#choices button:enabled").length === 4');
  console.log('WebRTC connected');
  await host.click('#choices button');
  await host.until('document.querySelector("#wave").textContent.includes("等待队友")');
  await guest.click('#choices button:nth-child(2)');
  for (const client of [host,guest]) {
    await client.until('document.querySelector(".command-backdrop").hidden && document.querySelector(".coop-ally") !== null');
    assert.deepEqual(client.errors,[]);
  }
  console.log('Both heroes chosen');
  const before = await guest.evaluate('document.querySelector("#population-count").textContent');
  await guest.click('[data-command=建造]');
  await guest.until('document.querySelector(".twelve-slots [data-hotkey=q]")?.textContent.includes("箭塔")');
  await guest.click('.twelve-slots [data-hotkey=q]');
  await guest.until('!document.querySelector("#cancel-placement").hidden');
  const point = await guest.project(-2240,832);
  await guest.evaluate(`document.querySelector("#field").dispatchEvent(new MouseEvent("click",{bubbles:true,clientX:${point.x},clientY:${point.y}}))`);
  await guest.until(`document.querySelector("#population-count").textContent !== ${JSON.stringify(before)}`);
  assert.equal(await host.evaluate('document.querySelector("#population-count").textContent'),before);
  const population = await guest.evaluate('document.querySelector("#population-count").textContent');
  console.log('Independent construction',population);
  await guest.cmd('Page.reload');
  await host.until('document.querySelector(".coop-room")?.open');
  await guest.until('!!'+canReady);
  await guest.click(ready);
  await guest.until(active+' && document.querySelector(".command-backdrop").hidden');
  assert.equal(await guest.evaluate('document.querySelector("#population-count").textContent'),population);
  await host.until('document.querySelector("#pause").textContent === "继续"');
  await host.click('#speed');
  await host.click('#pause');
  await guest.until('document.querySelectorAll(".unit-marker.enemy").length >= 3');
  await host.click('#pause');
  for (const client of [host,guest]) await client.until('document.querySelector("#pause").textContent === "继续"');
  const enemies = '[...document.querySelectorAll(".unit-marker.enemy")].map(node=>node.dataset.unitId).sort()';
  const expected = await host.evaluate(enemies);
  assert.ok(expected.length > 0);
  await guest.until(`JSON.stringify(${enemies}) === '${JSON.stringify(expected)}'`);
  console.log('Shared wave and paused enemy IDs',expected.length);
  for (const client of [host,guest]) assert.deepEqual(client.errors,[]);
  console.log('PASS: invitation, readiness, hero selection, guest build, independent population and reconnection');
} finally {
  await Promise.all([host.close(),guest.close()]);
  await server?.close();
}
