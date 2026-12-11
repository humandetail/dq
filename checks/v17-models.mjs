import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const selectedIds = process.argv.length > 2 ? process.argv.slice(2) : ['H062','H063','T414','T418','T397','sniper-target','sniper-dragon-target','m591','m592','m593','m601','m602','m603'];
const browser = createChrome({ prefix: "td3-v17-models-" });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener("open", resolve, { once: true }));
let sequence = 0;
const pending = new Map(), errors = [];
ws.addEventListener("message", event => {
  const message = JSON.parse(event.data);
  if (message.method === "Runtime.exceptionThrown") errors.push(message.params.exceptionDetails.text);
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

try {
  await cmd("Runtime.enable");
  await cmd("Page.navigate", { url: `${base}/src/game/m2/save.ts` });
  for (let attempt = 0; attempt < 100; attempt++) {
    if (await evaluate('document.readyState === "complete" && location.pathname.endsWith("save.ts")')) break;
    await new Promise(resolve => setTimeout(resolve, 100));
  }
  const result = await evaluate(`(async () => {
    document.body.innerHTML = '<canvas width="640" height="480"></canvas>';
    const THREE = await import('/node_modules/.vite/deps/three.js');
    const {loadM2Model} = await import('/src/m2-models.ts');
    const bindings = (await import('/src/assets/m2/bindings.json')).default;
    const manifest = (await import('/src/assets/m2/models.json')).default;
    const gl = document.querySelector('canvas').getContext('webgl2', {preserveDrawingBuffer:true});
    const camera = new THREE.PerspectiveCamera(40, 640/480, .01, 100);
    camera.position.set(0,5.2,12); camera.lookAt(0,1.2,0); camera.updateMatrixWorld();
    gl.viewport(0,0,640,480); gl.depthFunc(gl.LEQUAL);
    const rows=[];
    for (const id of ${JSON.stringify(selectedIds)}) {
      // This native source effect is centered 455 units above its origin and
      // scaled2 by Lua. Aim at that height instead of cropping it out.
      camera.position.set(0,id==='walrus-source-skin'?12:5.2,id==='walrus-source-skin'?18:12);
      camera.lookAt(0,id==='walrus-source-skin'?9.1:1.2,0); camera.updateMatrixWorld();
      const binding=bindings[id];
      const draw=await loadM2Model(binding.asset,gl);
      const samples=[];
      const entry = manifest[binding.asset];
      const size = binding.nativeScale === undefined ? binding.size : binding.nativeScale * .01 / entry.scale;
      const modeUnit = /^m[aw][0-9]{2}$/.test(id);
      const unitClips = ['Stand', ...(modeUnit||id==='H069'||id==='G108'?['Walk']:[]), ...(entry.noAttack ? [] : ['Attack']), ...(entry.noDeath ? [] : ['Death'])];
      for(const clip of modeUnit || /^[HGmbnE][0-9]{3}$/.test(id) ? unitClips : ['Stand']) {
        for(const time of [0,100,250,500,1000]) {
          draw.beginFrame(); gl.depthMask(true); gl.clearColor(0,0,0,1); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
          const state=draw(camera,0,0,0,time,clip,size,0,undefined,false,
            {instanceId:id+clip,timeMs:time,nativeOrigin:binding.nativeScale!==undefined});
          const data=new Uint8Array(640*480*4); gl.readPixels(0,0,640,480,gl.RGBA,gl.UNSIGNED_BYTE,data);
          let lit=0;for(let i=0;i<data.length;i+=4)if(data[i]>12||data[i+1]>12||data[i+2]>12)lit++;
          const attachments = id === 'H068' || id === 'G102' ? ['sprite first','sprite second','sprite third'].map(name=>state.attachmentPoint(name)?.toArray()) : undefined;
          samples.push({clip,time,frame:state.frame,lit,gl:gl.getError(),substitute:state.substitute??null,particles:state.particles,ribbons:state.ribbons,...(attachments?{attachments}:{})});
          draw.endFrame();
        }
      }
      const opacitySamples=[];
      if(id==='H070'||id==='G109')for(const alpha of [255,216,178,140,102,63,25,0]) {
        draw.reset();draw.beginFrame();gl.depthMask(true);gl.clearColor(0,0,0,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
        draw(camera,0,0,0,250,'Stand',size,0,undefined,false,{instanceId:'opacity-'+alpha,timeMs:250,nativeOrigin:true,opacity:alpha/255});
        const data=new Uint8Array(640*480*4);gl.readPixels(0,0,640,480,gl.RGBA,gl.UNSIGNED_BYTE,data);
        let energy=0;for(let i=0;i<data.length;i+=4)energy+=data[i]+data[i+1]+data[i+2];
        opacitySamples.push({alpha,energy,gl:gl.getError()});draw.endFrame();
      }
      const birth=draw.source.model.Sequences.find(clip=>clip.Name.trim().toLowerCase()==='birth');
      draw.dispose(); rows.push({id,asset:binding.asset,nativeScale:binding.nativeScale??null,samples,birth:birth?[...birth.Interval]:null,...(opacitySamples.length?{opacitySamples}:{})});
    }
    return rows;
  })()`);
  await mkdir('docs/evidence/map-17.2.6', {recursive:true});
  await writeFile(process.env.V17_MODELS_EVIDENCE ?? 'docs/evidence/map-17.2.6/challenge-sniper-webgl.json', JSON.stringify({rows:result,errors},null,2)+'\n');
  for(const row of result) {
    if(['Disenchant','cold-feet','cold-feet-skin','jakiro-fire'].includes(row.id)) {
      assert.ok(row.birth,row.id+' has its native Birth');
      for(const sample of row.samples.filter(sample=>sample.time<row.birth[1]-row.birth[0]))
        assert.equal(sample.frame,row.birth[0]+sample.time,row.id+' starts with native Birth');
    }
    assert.ok(row.samples.every(sample=>sample.gl===0), row.id+' WebGL');
    if(row.opacitySamples){
      assert.ok(row.opacitySamples.every(sample=>sample.gl===0),row.id+' opacity WebGL');
      const dim=row.opacitySamples.find(sample=>sample.alpha===25).energy;
      const bright=row.opacitySamples.find(sample=>sample.alpha===216).energy;
      const hidden=row.opacitySamples.find(sample=>sample.alpha===0).energy;
      assert.ok(bright>dim&&dim>hidden,row.id+' per-rank alpha reaches the shader');
    }
    if(row.id==='H068'||row.id==='G102')for(const sample of row.samples) {
      assert.ok(sample.attachments.every(point=>point?.length===3&&point.every(Number.isFinite)),row.id+' native sprite attachments');
      assert.equal(new Set(sample.attachments.map(point=>point.join(','))).size,3,row.id+' distinct sprite positions');
    }
    for(const clip of new Set(row.samples.map(sample=>sample.clip))) {
      assert.ok(row.samples.some(sample=>sample.clip===clip&&sample.lit>0),row.id+' '+clip+' visible');
      assert.ok(row.samples.filter(sample=>sample.clip===clip).every(sample=>sample.substitute===null),row.id+' '+clip+' native clip');
    }
  }
  assert.deepEqual(errors,[]);
  console.log(JSON.stringify({models:result.length,result:'PASS'}));
} finally {
  await browser.stop(ws);
  await server.close();
}
