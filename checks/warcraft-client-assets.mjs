import assert from 'node:assert/strict';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  server:{host:'127.0.0.1',port:0,watch:null},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-ground-model-check-'});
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
const { readFile, writeFile, mkdir } = await import('node:fs/promises');
const bindings = JSON.parse(await readFile('src/assets/m2/bindings.json', 'utf8'));
const manifest = JSON.parse(await readFile('src/assets/m2/models.json', 'utf8'));
const referenced = new Set(Object.values(bindings).map(binding => binding.asset));
for (const id of referenced) for (const dependency of Object.values(manifest[id].dependencies ?? {})) referenced.add(dependency);
const assets = [...referenced];
const results = [];
const directory = 'docs/evidence/warcraft-client';
await mkdir(directory, {recursive:true});
try {
  await cmd('Runtime.enable');
  await cmd('Emulation.setDeviceMetricsOverride', {width:1200,height:900,deviceScaleFactor:1,mobile:false});
  for (let offset = 0; offset < assets.length; offset += 8) {
    await cmd('Page.navigate', {url:base+'/src/game/m2/save.ts'});
    await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const batch = assets.slice(offset, offset+8);
    const rows = await evaluate(`(async()=>{
      document.body.innerHTML='<canvas width="1200" height="900"></canvas>';
      document.body.style='margin:0;background:#18201e';
      const THREE=await import('/node_modules/.vite/deps/three.js');
      const {loadM2Model}=await import('/src/m2-models.ts');
      const canvas=document.querySelector('canvas');
      const gl=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
      gl.depthFunc(gl.LEQUAL);
      gl.clearColor(.08,.1,.09,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
      const camera=new THREE.PerspectiveCamera(40,300/450,.01,100);
      camera.position.set(3,2.4,4);camera.lookAt(0,.8,0);camera.updateMatrixWorld();
      const rows=[];
      for(const [i,id] of ${JSON.stringify(batch)}.entries()) {
        try {
          const draw=await loadM2Model(id,gl);
          gl.viewport(i%4*300, i<4?450:0,300,450);
          gl.enable(gl.SCISSOR_TEST);gl.scissor(i%4*300,i<4?450:0,300,450);
          for(const clip of ['Walk','Attack','Death','Spell','Stand']) {
            gl.depthMask(true);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
            draw(camera,0,0,.4,550,clip);
          }
          gl.disable(gl.SCISSOR_TEST);
          const error=gl.getError();if(error)throw Error('GL '+error);
          draw.dispose();
          rows.push({id,status:'passed'});
        }catch(e){rows.push({id,status:'failed',error:String(e)});}
      }
      return rows;
    })()`);
    results.push(...rows);
    console.log('GPU models',results.length,'/',assets.length,'failed',results.filter(r=>r.status==='failed').length);
    if (offset === 0) {const {data}=await cmd('Page.captureScreenshot',{format:'png'});await writeFile(directory+'/client-models.png',Buffer.from(data,'base64'));}
  }
  await writeFile(directory+'/gpu-models.json', JSON.stringify({results,exceptions:errors},null,2)+'\n');
  assert.deepEqual(results.filter(r=>r.status==='failed'), []);
  assert.deepEqual(errors, []);
} finally {await browser.stop(ws);await server?.close();}
