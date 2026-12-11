import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-model-playback-" });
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
    document.body.innerHTML = '<canvas width="800" height="400"></canvas>';
    document.body.style = 'margin:0;background:#131a17';
    const THREE = await import('/node_modules/.vite/deps/three.js');
    const { loadM2Model } = await import('/src/m2-models.ts');
    const gl = document.querySelector('canvas').getContext('webgl2', {preserveDrawingBuffer:true});
    const buffers = new Set(), textures = new Set();
    let bufferCreates = 0, textureCreates = 0;
    for (const [kind, live] of [['Buffer', buffers], ['Texture', textures]]) {
      const create = gl['create' + kind].bind(gl), remove = gl['delete' + kind].bind(gl);
      gl['create' + kind] = (...args) => {
        const value = create(...args); live.add(value);
        if (kind === 'Buffer') bufferCreates++; else textureCreates++;
        return value;
      };
      gl['delete' + kind] = value => { live.delete(value); return remove(value); };
    }
    const camera = new THREE.PerspectiveCamera(40, 2, .01, 100);
    camera.position.set(0, 2.6, 6); camera.lookAt(0, .6, 0); camera.updateMatrixWorld();
    gl.viewport(0, 0, 800, 400); gl.depthFunc(gl.LEQUAL);
    const clear = () => { gl.depthMask(true); gl.clearColor(.08,.1,.09,1); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT); };
    const pixels = () => { const value = new Uint8Array(800*400*4); gl.readPixels(0,0,800,400,gl.RGBA,gl.UNSIGNED_BYTE,value); return value; };
    const lit = data => { let value=0; for(let i=0;i<data.length;i+=4) if(data[i]>32||data[i+1]>36||data[i+2]>34)value++; return value; };
    const draw = await loadM2Model('map625-93649e217191b0da-effect', gl);
    const rows=[];
    for (const time of [0,250,500,1000,2000]) {
      draw.beginFrame(); clear();
      const a=draw(camera,-.8,0,.4,time,'Stand',1,0,undefined,false,{instanceId:'a',timeMs:time});
      const b=draw(camera,.8,0,-.4,Math.max(0,time-250),'Stand',1,0,undefined,false,{instanceId:'b',timeMs:time});
      rows.push({time,a:{particles:a.particles,globals:a.globalFrames},b:{particles:b.particles,globals:b.globalFrames},lit:lit(pixels()),gl:gl.getError()});
      draw.endFrame();
    }
    draw.beginFrame(); clear();
    const a=draw(camera,-.8,0,.4,2000,'Stand',1,0,undefined,false,{instanceId:'a',timeMs:2000});
    const first=pixels();
    draw.endFrame();
    await new Promise(resolve=>setTimeout(resolve,100));
    draw.beginFrame(); clear();
    const paused=draw(camera,-.8,0,.4,2000,'Stand',1,0,undefined,false,{instanceId:'a',timeMs:2000});
    const second=pixels();
    draw.endFrame();
    const pausedSame=first.every((value,index)=>value===second[index]);
    for (let pass=0;pass<12;pass++) {
      draw.beginFrame(); clear();
      draw(camera,pass%2,0,.4,500,'Stand',1,0,undefined,false,{instanceId:'replacement'+pass,timeMs:2500+pass*100});
      draw.endFrame();
    }
    const createdBefore = {buffers:bufferCreates,textures:textureCreates};
    for (let pass=0;pass<12;pass++) {
      draw.beginFrame(); clear();
      draw(camera,pass%2,0,.4,500,'Stand',1,0,undefined,false,{instanceId:'second-replacement'+pass,timeMs:2500+pass*100});
      draw.endFrame();
    }
    const afterReplacement={instances:draw.instanceCount(),buffers:bufferCreates,textures:textureCreates};
    draw.dispose();
    const afterDispose={buffers:buffers.size,textures:textures.size};
    const ribbon=await loadM2Model('map625-2c56833bb5a79867-effect',gl);
    const ribbonRows=[];
    for(let time=0;time<=1000;time+=25) {
      ribbon.beginFrame(); clear();
      const state=ribbon(camera,0,0,.3,time,'Stand',1,0,undefined,false,{instanceId:'ribbon',timeMs:time});
      if(time%250===0)ribbonRows.push({time,ribbons:state.ribbons,lit:lit(pixels()),gl:gl.getError()});
      ribbon.endFrame();
    }
    ribbon.dispose();
    const bindings = (await import('/src/assets/m2/bindings.json')).default;
    const denseRibbon = await loadM2Model(bindings['phoenix-ray-end-ice'].asset, gl);
    const denseRibbonRows = [];
    for (const time of [0, 100, 250, 500, 1000, 1500]) {
      denseRibbon.beginFrame(); clear();
      const state = denseRibbon(camera, 0, 0, .3, time, 'Stand', 1, 0, undefined, false,
        {instanceId:'dense-ribbon', timeMs:time});
      denseRibbonRows.push({time, ribbons:state.ribbons, lit:lit(pixels()), gl:gl.getError()});
      denseRibbon.endFrame();
    }
    const denseBefore = pixels();
    await new Promise(resolve => setTimeout(resolve, 100));
    denseRibbon.beginFrame(); clear();
    denseRibbon(camera, 0, 0, .3, 1500, 'Stand', 1, 0, undefined, false,
      {instanceId:'dense-ribbon', timeMs:1500});
    const denseAfter = pixels();
    const denseRibbonPausedSame = denseBefore.every((value, index) => value === denseAfter[index]);
    denseRibbon.endFrame();
    denseRibbon.dispose();
    const nestedRows=[];
    for(const [id,clip] of [['map625-e8763f8b86c78ffd-effect','Stand'],['map625-13c5a1228c369978','Death'],['map625-2efc04dd0a32eeac','Stand']]) {
      const nested=await loadM2Model(id,gl);
      const samples=[];
      for(const time of [0,250,500,1000]) {
        nested.beginFrame(); clear();
        const state=nested(camera,0,0,.3,time,clip,1,0,undefined,false,{instanceId:id,timeMs:time});
        samples.push({time,children:state.children,lit:lit(pixels()),gl:gl.getError()});
        nested.endFrame();
      }
      nested.beginFrame(); clear();
      nested(camera,0,0,.3,1000,clip,1,0,undefined,false,{instanceId:id,timeMs:1000});
      const before=pixels(); nested.endFrame();
      nested.beginFrame(); clear();
      nested(camera,0,0,.3,1000,clip,1,0,undefined,false,{instanceId:id,timeMs:1000});
      const after=pixels(); nested.endFrame();
      nested.dispose();
      nestedRows.push({id,samples,pausedSame:before.every((value,index)=>value===after[index]),live:{buffers:buffers.size,textures:textures.size}});
    }
    const {createM2Lightning} = await import('/src/m2-lightning.ts');
    const beamCanvas = document.createElement('canvas');
    const beamRenderer = new THREE.WebGLRenderer({canvas:beamCanvas,preserveDrawingBuffer:true});
    beamRenderer.setSize(800,400);
    const beamScene = new THREE.Scene();
    const beamCamera = new THREE.PerspectiveCamera(46,2,.1,100);
    beamCamera.position.set(0,6,14); beamCamera.lookAt(0,0,0); beamCamera.updateMatrixWorld();
    const beam = await createM2Lightning(beamScene);
    const beamGl = beamRenderer.getContext();
    const beamPixels = () => {const data=new Uint8Array(800*400*4);beamGl.readPixels(0,0,800,400,beamGl.RGBA,beamGl.UNSIGNED_BYTE,data);return data;};
    const beamRows = [];
    let firePixels;
    for(const templateId of ['H065','G089']) {
      const state={queue:{nowUs:500000},structures:[{id:42,x:-690,y:0,sunRay:{templateId,angle:0}}]};
      beam.draw(beamCamera,state); beamRenderer.render(beamScene,beamCamera);
      const before = beamPixels();
      await new Promise(resolve=>setTimeout(resolve,100));
      beam.draw(beamCamera,state); beamRenderer.render(beamScene,beamCamera);
      const after = beamPixels();
      beamRows.push({templateId,lit:lit(before),pausedSame:before.every((value,index)=>value===after[index]),gl:beamGl.getError()});
      if(templateId==='H065')firePixels=before;
      else beamRows[1].differentTexturePixels=before.filter((value,index)=>value!==firePixels[index]).length;
      beam.draw(beamCamera,undefined);
    }
    beam.dispose();
    const beamAfterDispose={...beamRenderer.info.memory};
    beamRenderer.dispose();
    return {rows,pausedSame,pausedParticles:paused.particles,createdBefore,afterReplacement,afterDispose,ribbonRows,
      denseRibbonRows,denseRibbonPausedSame,
      nestedRows,beamRows,beamAfterDispose,finalLive:{buffers:buffers.size,textures:textures.size},error:gl.getError()};
  })()`);
  console.log(JSON.stringify(result));
  assert.ok(result.rows.some(row => row.a.particles > 0 && row.lit > 0));
  assert.ok(result.rows.every(row => row.gl === 0));
  assert.ok(result.pausedSame, "paused model must have identical pixels despite wall-clock time passing");
  assert.equal(result.afterReplacement.instances, 1);
  assert.deepEqual({ buffers: result.afterReplacement.buffers, textures: result.afterReplacement.textures }, result.createdBefore);
  assert.deepEqual(result.afterDispose, { buffers: 0, textures: 0 });
  assert.ok(result.ribbonRows.some(row => row.ribbons > 1 && row.lit > 0));
  assert.ok(result.ribbonRows.every(row => row.gl === 0));
  assert.ok(result.denseRibbonRows.some(row => row.ribbons > 200 && row.lit > 0));
  assert.ok(result.denseRibbonRows.every(row => row.gl === 0));
  assert.ok(result.denseRibbonPausedSame, "dense ribbons must retain identical paused pixels");
  for (const row of result.nestedRows) {
    assert.ok(row.samples.some(sample => sample.children > 0 && sample.lit > 0), row.id);
    assert.ok(row.samples.every(sample => sample.gl === 0), row.id);
    assert.ok(row.pausedSame, row.id);
    assert.deepEqual(row.live, { buffers: 0, textures: 0 });
  }
  assert.deepEqual(result.finalLive, { buffers: 0, textures: 0 });
  assert.ok(result.beamRows.every(row=>row.lit>0&&row.pausedSame&&row.gl===0));
  assert.ok(result.beamRows[1].differentTexturePixels>0);
  assert.deepEqual(result.beamAfterDispose,{geometries:0,textures:0});
  assert.equal(result.error, 0);
  assert.deepEqual(errors, []);
  const directory = process.env.M2_PLAYBACK_EVIDENCE ?? "/tmp/td3-model-playback";
  await mkdir(directory, { recursive: true });
  await writeFile(`${directory}/results.json`, JSON.stringify(result, null, 2));
} finally {
  await browser.stop(ws);
  await server.close();
}
