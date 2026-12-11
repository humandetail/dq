import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {preview} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = await preview({preview:{host:'127.0.0.1',port:0},logLevel:'error'});
const base=server.resolvedUrls.local[0].replace(/\/$/,'');
const browser=createChrome({prefix:'td3-model-cache-'});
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
const samples=[];
async function open(label) {
  const start=performance.now();
  await cmd('Page.navigate',{url:base+'/m2.html?cache-check='+label});
  await until('location.search.includes('+JSON.stringify(label)+') && document.querySelector("#field")?.dataset.ready === "true" && document.querySelector("#field").dataset.workerModel');
  samples.push(await evaluate(`({label:${JSON.stringify(label)},startupMs:${performance.now()-start},assets:performance.getEntriesByType('resource').filter(e=>/\\.(mdx|blp)(?:\\?|$)/.test(e.name)).map(e=>({url:e.name,transferBytes:e.transferSize,bodyBytes:e.decodedBodySize,durationMs:e.duration}))})`));
}
try {
  await cmd('Runtime.enable');await cmd('Network.enable');await cmd('Page.bringToFront');
  await open('cold');
  await open('warm');
  if (!process.argv.includes('--baseline')) {
    const stored=await evaluate(`caches.open('td3-model-assets-v1').then(async cache=>(await cache.keys()).filter(request=>/\\.(mdx|blp)$/.test(new URL(request.url).pathname)).length)`);
    assert.ok(stored>0,'Successful models and textures must be persisted');
    await cmd('Network.clearBrowserCache');
    await cmd('Network.setBlockedURLs',{urls:['*.mdx','*.blp']});
    await open('blocked-network');
    assert.equal(await evaluate('document.querySelector("#field").dataset.assetError'),undefined);
    assert.equal(samples.at(-1).assets.reduce((sum,e)=>sum+e.transferBytes,0),0);
  }
  assert.deepEqual(errors,[]);
  await mkdir('docs/evidence/model-cache',{recursive:true});
  const name=process.argv.includes('--baseline')?'before':'after';
  await writeFile(`docs/evidence/model-cache/${name}.json`,JSON.stringify(samples,null,2)+'\n');
  console.log(JSON.stringify(samples.map(s=>({label:s.label,startupMs:Math.round(s.startupMs),modelRequests:s.assets.length,transferBytes:s.assets.reduce((n,e)=>n+e.transferBytes,0),bodyBytes:s.assets.reduce((n,e)=>n+e.bodyBytes,0)}))));
} finally {await browser.stop(ws);await new Promise(resolve=>server.httpServer.close(resolve));}
