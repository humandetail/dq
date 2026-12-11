import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-energy-circle-check-'});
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
  await cmd('Page.navigate', {url:base+'/m2.html?seed=47'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelector("#field").dataset.circleModel !== undefined');
  assert.equal(await evaluate('document.querySelector("#field").dataset.circleModel'), 'w000', 'A fresh match must draw the default energy circle');
  await evaluate('document.querySelector("#choices button").click()');
  await until('document.querySelector(".command-backdrop").hidden');
  const circleGroup = `document.querySelector('[role="group"][aria-label="能量圈外观"]')`;
  await until(circleGroup + `.querySelector('button[value="S545"]')?.disabled === false`);
  await evaluate(circleGroup + `.querySelector('button[value="S545"]').click()`);
  await until('document.querySelector("#field").dataset.circleModel === "g201"');
  await evaluate(circleGroup + `.querySelector('button[value=""]').click()`);
  await until('document.querySelector("#field").dataset.circleModel === "w000"');
  await evaluate('globalThis.__circleBeforeReload = true');
  await cmd('Page.reload');
  await until('!globalThis.__circleBeforeReload && document.querySelector("#field")?.dataset.ready === "true" && document.querySelector("#field").dataset.circleModel !== undefined');
  assert.equal(await evaluate('document.querySelector("#field").dataset.circleModel'), 'w000', 'Reload must preserve the default model');
  assert.equal(await evaluate('document.querySelector("#field").dataset.assetError'), undefined);
  assert.deepEqual(errors, []);
  await evaluate(`document.querySelector('[data-command="能量圈"]').click()`);
  await until(`document.querySelector('.selection-strip button[aria-label="能量圈"]')`);
  await evaluate(`document.querySelector('.selection-strip button[aria-label="能量圈"]').dispatchEvent(new MouseEvent('dblclick'))`);
  await evaluate('new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))');
  const screenshot = await cmd('Page.captureScreenshot', {format:'png'});
  await mkdir('docs/evidence/energy-circle', {recursive:true});
  await writeFile('docs/evidence/energy-circle/default.png', Buffer.from(screenshot.data, 'base64'));
  console.log('PASS: default w000 model, circle skin, reset to default and reload; no asset or runtime errors');
} finally {await browser.stop(ws);await server?.close();}
