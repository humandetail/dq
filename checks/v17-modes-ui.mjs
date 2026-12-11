import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-mode-ui-" });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener("open", resolve, { once: true }));
let sequence = 0;
const pending = new Map(), errors = [];
ws.addEventListener("message", event => {
  const message = JSON.parse(event.data);
  if (message.method === "Runtime.exceptionThrown") errors.push(message.params.exceptionDetails.exception?.description ?? message.params.exceptionDetails.text);
  const request = pending.get(message.id);
  if (request) {
    pending.delete(message.id);
    message.error ? request.reject(Error(message.error.message)) : request.resolve(message.result);
  }
});
function send(method, params = {}, sessionId) {
  return new Promise((resolve, reject) => {
    const id = ++sequence;
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params, sessionId }));
  });
}
const { targetId } = await send("Target.createTarget", { url: "about:blank" });
const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
const cmd = (method, params = {}) => send(method, params, sessionId);
async function evaluate(expression) {
  const result = await cmd("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true });
  if (result.exceptionDetails) throw Error(JSON.stringify(result.exceptionDetails));
  return result.result.value;
}

async function until(expression) {
  for (let attempt=0;attempt<200;attempt++) {
    assert.deepEqual(errors, []);
    if(await evaluate(expression))return;
    await new Promise(resolve=>setTimeout(resolve,150));
  }
  throw Error('timeout: '+expression+' '+JSON.stringify(await evaluate('({loading:document.querySelector("#loading-detail")?.textContent,save:document.querySelector("#save")?.textContent,field:document.querySelector("#field")?.dataset})')));
}
async function loadPage(method,params={}) {
  const loaded=new Promise(resolve=>{
    const listener=event=>{const message=JSON.parse(event.data);if(message.method==='Page.loadEventFired'&&message.sessionId===sessionId){ws.removeEventListener('message',listener);resolve();}};
    ws.addEventListener('message',listener);
  });
  await cmd(method,params);await loaded;
}
const directory = 'docs/evidence/map-17.2.6/concentrated-validation/mode-ui';
const read = `(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const value=await createM3SaveStore(()=>true,()=>true).read();if(!value)return null;const run=value.run;return {matchId:run.matchId,mode:run.mode,opening:run.openingCard,paused:run.clock.paused,gold:run.gold,lumber:run.lumber,tokens:run.mysteryRefreshTokens,progression:run.progression};})()`;
const networkErrors = [];
async function chooseOpening() {
  // Paused commands queue until play resumes, including the opening transaction.
  await until('!document.querySelector("#pause").disabled');
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{return !(await ${read}).paused;})()`);
  await until('document.querySelector("#choices button")?.disabled === false');
  await evaluate('document.querySelector("#choices button").click()');
  await until(`(async()=>{return (await ${read}).opening !== null;})()`);
  await until('!document.querySelector("#pause").disabled');
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{return (await ${read}).paused;})()`);
}
ws.addEventListener('message', event => {
  const message = JSON.parse(event.data);
  if (message.sessionId !== sessionId) return;
  if (message.method === 'Page.javascriptDialogOpening') void cmd('Page.handleJavaScriptDialog', {accept:true});
  if (message.method === 'Network.responseReceived' && message.params.response.status >= 400)
    networkErrors.push({url:message.params.response.url,status:message.params.response.status});
});
try {
  await mkdir(directory,{recursive:true});
  await cmd('Runtime.enable');await cmd('Page.enable');await cmd('Network.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:900,deviceScaleFactor:1,mobile:false});
  await loadPage('Page.navigate',{url:base+'/m2.html?seed=47'});
  await until('document.querySelector("#field")?.dataset.ready === "true" && !document.querySelector("#pause").disabled');
  await evaluate('document.querySelector("#pause").click()');
  await until(`(async()=>{return (await ${read})?.paused;})()`);
  assert.deepEqual((await evaluate(read)).mode,{mode:'normal',level:1,continuation:'finish'});
  await chooseOpening();
  const rows=[];
  for (const [mode,continuation] of [['hard','endless'],['nightmare','endless'],['nightmare','abyss'],['hell','abyss'],['fast','endless'],['extreme','finish'],['normal','finish']]) {
    await evaluate(`Array.from(document.querySelectorAll('.command-tools button')).find(button=>button.textContent==='对局').click()`);
    await until('document.querySelector(".mode-controls")?.getBoundingClientRect().width>0');
    const controls = await evaluate(`(()=>{const [mode,next]=document.querySelectorAll('.mode-controls select');return {options:Array.from(mode.options).map(option=>option.value),eliteLocked:mode.querySelector('[value=elite]').disabled};})()`);
    assert.equal(controls.options.length,7);assert.ok(controls.eliteLocked);
    await evaluate(`(()=>{const [mode,next]=document.querySelectorAll('.mode-controls select');mode.value=${JSON.stringify(mode)};mode.dispatchEvent(new Event('change'));next.value=${JSON.stringify(continuation)};})()`);
    if(mode==='extreme') {
      const text=await evaluate('document.querySelector(".mode-controls").innerText');
      assert.ok(text.includes('力量、敏捷、智力各 20'));
      assert.deepEqual(await evaluate('(()=>{const input=document.querySelector(".mode-controls input");return {value:input.value,disabled:input.disabled};})()'),{value:'1',disabled:true});
    }
    const previous=await evaluate(read);
    await until('!document.querySelector("#restart").disabled');
    await evaluate('document.querySelector("#restart").click()');
    await until(`(async()=>{const value=await ${read};return value && value.matchId!==${JSON.stringify(previous.matchId)};})()`);
    await until('!document.querySelector("#pause").disabled');
    await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{return (await ${read}).paused;})()`);
    await chooseOpening();
    const before=await evaluate(read);
    assert.deepEqual(before.mode,{mode,level:1,continuation});
    assert.equal(before.tokens,1);assert.equal(before.gold,2300);assert.equal(before.lumber,100);
    await loadPage('Page.reload');
    await until('document.querySelector("#field")?.dataset.ready === "true" && !document.querySelector("#pause").disabled');
    assert.deepEqual(await evaluate(read),before);
    rows.push({...before,reload:'PASS'});console.log(JSON.stringify({mode,continuation,reload:'PASS'}));
  }
  await evaluate(`Array.from(document.querySelectorAll('.command-tools button')).find(button=>button.textContent==='对局').click()`);
  await evaluate(`(()=>{const mode=document.querySelector('.mode-controls select');mode.value='extreme';mode.dispatchEvent(new Event('change'));document.querySelector('.mode-controls').scrollIntoView({block:'center'});})()`);
  const desktop=await cmd('Page.captureScreenshot',{format:'png'});await writeFile(directory+'/desktop.png',Buffer.from(desktop.data,'base64'));
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});
  await evaluate(`document.querySelector('.mode-controls').scrollIntoView({block:'center'})`);
  const mobile=await cmd('Page.captureScreenshot',{format:'png'});await writeFile(directory+'/mobile.png',Buffer.from(mobile.data,'base64'));
  const layout=await evaluate('({viewport:innerWidth,width:document.documentElement.scrollWidth,context:document.querySelector("#field").dataset.contextStatus})');
  assert.ok(layout.width<=layout.viewport,JSON.stringify(layout));
  assert.deepEqual(errors,[]);assert.deepEqual(networkErrors,[]);
  await writeFile(directory+'/result.json',JSON.stringify({rows,layout,errors,networkErrors},null,2)+'\n');
} finally {await browser.stop(ws);await server.close();}
