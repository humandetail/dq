import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { homedir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const { createChrome } = await import(pathToFileURL(process.env.TD3_CHROME_HELPER ?? join(homedir(), ".agents/skills/oil-ui/scripts/chrome.mjs")).href);

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-parity-visuals-" });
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
  await cmd("Emulation.setDeviceMetricsOverride", {width:1200,height:800,deviceScaleFactor:1,mobile:false});
  await cmd("Page.navigate", {url:base+'/src/game/m2/save.ts'});
  for (let i=0;i<150;i++) {
    if (await evaluate('document.readyState === "complete" && location.pathname.endsWith("save.ts")')) break;
    await new Promise(resolve=>setTimeout(resolve,100));
  }
  const result=await evaluate(`(async()=>{
    const THREE=await import('/node_modules/.vite/deps/three.js');
    const {loadM2ModelSource}=await import('/src/m2-models.ts');
    const {createM2Portrait}=await import('/src/m2-portrait.ts');
    const {addM2Terrain}=await import('/src/m2-terrain.ts');
    const {createM2Shadows}=await import('/src/m2-shadows.ts');
    const {sampleM2Lighting}=await import('/src/m2-lighting.ts');
    const {map,terrain}=await import('/src/game/m2/map.ts');
    const bindings=(await import('/src/assets/m2/bindings.json')).default;
    document.body.innerHTML='<canvas id="world" width="1000" height="800"></canvas><div id="portrait"></div>';
    document.body.style='margin:0;background:#101916';
    const host=document.querySelector('#portrait');
    host.style='position:absolute;right:0;top:20px;width:196px;height:190px;background:#352b1d';
    const style=document.createElement('style');
    style.textContent='.portrait-canvas {width:100%;height:100%;display:block}.portrait-canvas[hidden]{display:none}';
    document.head.append(style);
    const resources={buffers:new Set(),textures:new Set(),programs:new Set()};
    const original=HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext=function(...args){
      const context=original.apply(this,args);
      if(this.className==='portrait-canvas' && context && !context.parityTracked){
        context.parityTracked=true;
        for(const [type,set] of [['Buffer',resources.buffers],['Texture',resources.textures],['Program',resources.programs]]){
          const add=context['create'+type].bind(context),remove=context['delete'+type].bind(context);
          context['create'+type]=(...params)=>{const value=add(...params);set.add(value);return value};
          context['delete'+type]=value=>{set.delete(value);return remove(value)};
        }
      }
      return context;
    };
    const sources=new Map();
    for(const id of ['H038','H019','w001']) sources.set(bindings[id].asset,await loadM2ModelSource(bindings[id].asset));
    const portrait=createM2Portrait(host,id=>sources.get(id));
    async function show(id,time){
      portrait.update(id,time);
      for(let i=0;i<150&&host.dataset.portraitStatus!=='animated';i++){
        await new Promise(resolve=>setTimeout(resolve,40));portrait.update(id,time);
      }
      if(host.dataset.portraitStatus!=='animated')throw Error(id+':'+host.dataset.portraitStatus+':'+host.dataset.portraitError);
      return {asset:host.dataset.portraitAsset,frame:Number(host.dataset.portraitFrame),camera:host.dataset.portraitCamera};
    }
    const first=await show('H038',0);
    portrait.update('H038',500);const advanced=Number(host.dataset.portraitFrame);
    await new Promise(resolve=>setTimeout(resolve,100));portrait.update('H038',500);
    const paused=Number(host.dataset.portraitFrame);
    portrait.update('H038',1000,{hidden:true});const hidden=host.querySelector('canvas').hidden;
    const switched=await show('H019',1000);
    portrait.update('G044',1250);
    const released={buffers:resources.buffers.size,textures:resources.textures.size,programs:resources.programs.size};
    for(let i=0;i<4;i++){await show(i%2?'H038':'w001',1500+i*250);portrait.update('G044',1750+i*250);}
    const repeatedRelease={buffers:resources.buffers.size,textures:resources.textures.size,programs:resources.programs.size};
    await show('w001',3000);
    const renderer=new THREE.WebGLRenderer({canvas:document.querySelector('#world'),antialias:true,preserveDrawingBuffer:true});
    renderer.setSize(1000,800);renderer.setPixelRatio(1);
    const gl=renderer.getContext();
    const scene=new THREE.Scene();scene.background=new THREE.Color('#23373b');
    const light=sampleM2Lighting(1000).terrain;
    scene.add(new THREE.AmbientLight(new THREE.Color(...light.ambientColor),light.ambientIntensity));
    const sun=new THREE.DirectionalLight(new THREE.Color(...light.color),light.intensity);
    sun.position.set(...light.direction).multiplyScalar(100);scene.add(sun);
    const surface=await addM2Terrain(scene,gl);
    const groundMeshes=scene.children.filter(mesh=>mesh.name.startsWith('source-ground-'));
    const groundTiles=groundMeshes.filter(mesh=>mesh.name.endsWith('-base'))
      .reduce((count,mesh)=>count+mesh.geometry.index.count/6,0);
    const groundAtlases=[...new Set(groundMeshes.map(mesh=>mesh.material.map))]
      .map(texture=>texture.userData.sourceSize);
    const overlay=scene.getObjectByName('source-build-overlay');
    const overlayInitiallyHidden=!overlay.visible;
    surface.setBuildOverlay(true);const overlayEnabled=overlay.visible;
    surface.setBuildOverlay(false);
    const shadows=await createM2Shadows(scene);
    shadows([{unitId:'w001',x:map.worker.x,y:map.worker.y},{unitId:'H019',x:map.worker.x+150,y:map.worker.y}]);
    const shadowCounts=scene.children.filter(x=>x.name.startsWith('source-')).map(x=>({name:x.name,count:x.count}));
    const camera=new THREE.PerspectiveCamera(46,1000/800,.1,500);
    const center={x:(map.bounds.minX+map.bounds.maxX)/200,z:(map.bounds.minY+map.bounds.maxY)/200};
    camera.position.set(center.x+10,95,center.z+98);camera.lookAt(center.x,0,center.z);camera.updateMatrixWorld();
    for(const time of [0,250,500,1000]){
      renderer.resetState();renderer.render(scene,camera);
      renderer.resetState();surface.renderModels(camera,time);
    }
    const instanced=scene.children.filter(x=>x.isInstancedMesh&&!x.name.startsWith('source-'));
    const sourceCounts=Object.fromEntries(['D005','D002','D006','D007'].map(id=>[id,terrain.doodads.filter(x=>x.id===id).length]));
    const glError=gl.getError();
    window.parityVisuals={portrait,surface,renderer};
    return {first,advanced,paused,hidden,switched,released,repeatedRelease,
      ground:[surface.cellsX,surface.cellsY],sourceCounts,groundTiles,groundAtlases,overlayInitiallyHidden,overlayEnabled,
      instancedLayers:instanced.map(x=>({instances:x.count,alphaTest:x.material.alphaTest,transparent:x.material.transparent})),
      shadowCounts,minimap:[surface.minimapCanvas.width,surface.minimapCanvas.height],glError};
  })()`);
  assert.notEqual(result.first.frame,result.advanced);
  assert.equal(result.advanced,result.paused);
  assert.equal(result.hidden,true);
  assert.notEqual(result.first.asset,result.switched.asset);
  assert.deepEqual(result.released,{buffers:0,textures:0,programs:0});
  assert.deepEqual(result.repeatedRelease,{buffers:0,textures:0,programs:0});
  assert.deepEqual(result.ground,[96,96]);
  assert.equal(result.groundTiles,96*96);
  assert.deepEqual(result.groundAtlases,[[512,256],[512,512],[512,512]]);
  assert.equal(result.overlayInitiallyHidden,true);
  assert.equal(result.overlayEnabled,true);
  assert.deepEqual(result.sourceCounts,{D005:69,D002:90,D006:56,D007:87});
  assert.equal(result.instancedLayers.filter(row=>row.instances===69).length,10);
  assert.equal(result.instancedLayers.filter(row=>row.instances===90).length,1);
  assert.equal(result.shadowCounts.find(row=>row.name==='source-unit-shadows').count,2);
  assert.deepEqual(result.minimap,[384,384]);
  assert.equal(result.glError,0);
  await mkdir('/tmp/td3-parity-visuals',{recursive:true});
  const shot=await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile('/tmp/td3-parity-visuals/terrain-portrait.png',Buffer.from(shot.data,'base64'));
  await writeFile('/tmp/td3-parity-visuals/results.json',JSON.stringify(result,null,2)+'\n');
  await evaluate('parityVisuals.portrait.dispose(); parityVisuals.surface.dispose(); parityVisuals.renderer.dispose()');
  assert.deepEqual(errors,[]);
  console.log('PASS: native portrait camera/animation/pause/switch/release, full tree materials, original doodads, minimap and source shadows');
} finally {await browser.stop(ws);await server.close();}
