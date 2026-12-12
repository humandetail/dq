import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { homedir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const { createChrome } = await import(pathToFileURL(process.env.TD3_CHROME_HELPER ??
  join(homedir(), ".agents/skills/oil-ui/scripts/chrome.mjs")).href);

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-scene-runtime-" });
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
  await cmd("Emulation.setDeviceMetricsOverride", {width: 1000, height: 700, deviceScaleFactor: 1, mobile: false});
  await cmd("Page.navigate", {url: `${base}/src/game/m2/save.ts`});
  for (let attempt = 0; attempt < 100; attempt++) {
    if (await evaluate('document.readyState === "complete" && location.pathname.endsWith("save.ts")')) break;
    await new Promise(resolve => setTimeout(resolve, 100));
  }
  const initial = await evaluate(`(async()=>{
    document.body.innerHTML='<canvas id="field" style="width:1000px;height:700px"></canvas>';
    document.body.style='margin:0';
    const {createM2Scene}=await import('/src/m2-scene.ts');
    const {newMatch}=await import('/src/game/m2/match.ts');
    const {newHero}=await import('/src/game/m2/hero.ts');
    const run=newMatch('scene-runtime',1);run.clock.paused=true;run.queue.nowUs=2_000_000;
    run.structures=[{id:900,templateId:'H021',hero:newHero('H021'),x:run.worker.x+192,y:run.worker.y,
      radius:48,population:20,pending:null,qualification:null,mana:20,manaMaximum:100,
      life:{hp:500,maximum:1000,staticMaximum:1000,lastUs:0,regen:0}}];
    const canvas=document.querySelector('canvas');
    const nativeFetch=window.fetch.bind(window), requests=[];
    window.fetch=async (...args)=>{requests.push(String(args[0]));return nativeFetch(...args)};
    const draw=await createM2Scene(canvas,()=>{},()=>{},()=>{},run);
    draw.focusAt(run.structures[0]);draw(run);
    window.fixture={draw,run,canvas,gl:canvas.getContext('webgl2'),requests};
    fixture.readPixels=()=>{const value=new Uint8Array(canvas.width*canvas.height*4);fixture.gl.readPixels(0,0,canvas.width,canvas.height,fixture.gl.RGBA,fixture.gl.UNSIGNED_BYTE,value);return value};
    fixture.beforePixels=fixture.readPixels();
    fixture.beforeRequests=requests.length;
    const worker = draw.screenAt(run.worker);
    return {gl:fixture.gl.getError(),instances:canvas.dataset.modelInstances,projection:canvas.dataset.cameraProjection,
      eastRight:draw.screenAt(run.structures[0]).x > worker.x,
      northUp:draw.screenAt({x:run.worker.x,y:run.worker.y+192}).y < worker.y};
  })()`);
  const recovery = await evaluate(`(async()=>{
    const {draw,run,canvas,gl}=fixture;
    const extension=gl.getExtension('WEBGL_lose_context');
    const lost=new Promise(resolve=>canvas.addEventListener('webglcontextlost',resolve,{once:true}));
    extension.loseContext();await lost;
    const statusLost=canvas.dataset.contextStatus;
    await new Promise(resolve=>setTimeout(resolve,100));
    const restored=new Promise(resolve=>canvas.addEventListener('webglcontextrestored',resolve,{once:true}));
    extension.restoreContext();await restored;
    for(let attempt=0;attempt<200 && canvas.dataset.contextStatus!=='ready';attempt++) await new Promise(resolve=>setTimeout(resolve,20));
    draw(run);
    const pixels=fixture.readPixels();
    const changed=pixels.reduce((count,value,index)=>count+(value!==fixture.beforePixels[index]?1:0),0);
    const differences=[];
    for(let i=0;i<pixels.length;i+=4)if(pixels.slice(i,i+3).some((v,j)=>v!==fixture.beforePixels[i+j]))differences.push({x:i/4%canvas.width,y:Math.floor(i/4/canvas.width),delta:Math.max(...pixels.slice(i,i+3).map((v,j)=>Math.abs(v-fixture.beforePixels[i+j])))});
    return {requestIncrease:fixture.requests.length-fixture.beforeRequests,changed,differenceMax:Math.max(0,...differences.map(p=>p.delta)),differenceBounds:[Math.min(...differences.map(p=>p.x)),Math.min(...differences.map(p=>p.y)),Math.max(...differences.map(p=>p.x)),Math.max(...differences.map(p=>p.y))],statusLost,statusRestored:canvas.dataset.contextStatus,gl:gl.getError(),instances:canvas.dataset.modelInstances,
      projection:canvas.dataset.cameraProjection,matchId:run.matchId};
  })()`);
  const inFlight = await evaluate(`(async()=>{
    const {draw,run,canvas,gl}=fixture;
    const nativeFetch=window.fetch.bind(window);
    let start,release;
    const started=new Promise(resolve=>start=resolve), gate=new Promise(resolve=>release=resolve);
    window.fetch=async(...args)=>{start();await gate;return nativeFetch(...args)};
    const next={...run,structures:[...run.structures,{...run.structures[0],id:901,templateId:'G057',x:run.structures[0].x+240}]};
    const pending=draw.preloadMatch(next).then(()=>false,()=>true);
    await started;
    const extension=gl.getExtension('WEBGL_lose_context');
    const lost=new Promise(resolve=>canvas.addEventListener('webglcontextlost',resolve,{once:true}));
    extension.loseContext();await lost;
    await new Promise(resolve=>setTimeout(resolve,100));
    const restored=new Promise(resolve=>canvas.addEventListener('webglcontextrestored',resolve,{once:true}));
    extension.restoreContext();await restored;
    await new Promise(resolve=>setTimeout(resolve,20));
    const waitingStatus=canvas.dataset.contextStatus;
    release();
    for(let attempt=0;attempt<400 && canvas.dataset.contextStatus!=='ready';attempt++) await new Promise(resolve=>setTimeout(resolve,20));
    draw(next);fixture.run=next;
    const invalidated=await pending;
    const bindings=(await import('/src/assets/m2/bindings.json')).default;
    return {waitingStatus,status:canvas.dataset.contextStatus,gl:gl.getError(),invalidated,
      loaded:!!draw.modelSource(bindings.G057.asset),instances:canvas.dataset.modelInstances,
      // Dev data: URLs are decoded independently for distinct source assets;
      // count real network requests, not reads of an inline asset string.
      duplicateRequests:fixture.requests.filter(url=>!url.startsWith('data:')).length-
        new Set(fixture.requests.filter(url=>!url.startsWith('data:'))).size,duplicates:[...new Set(fixture.requests.filter((url,index)=>fixture.requests.indexOf(url)!==index))].map(url=>({length:url.length,header:url.startsWith('data:')?atob(url.split(',')[1].slice(0,12)):url}))};
  })()`);
  const geometry = await evaluate(`(async()=>{
    const {draw,run,canvas,gl,readPixels}=fixture;
    const THREE=await import('/node_modules/.vite/deps/three.js');
    const center={x:run.worker.x+500,y:run.worker.y+600};
    draw.setView('top');draw.focusAt(center);draw.zoomView(10);draw.showTargetPreview();draw(run);
    const target = {x:center.x+200,y:center.y-100};
    const screen = draw.screenAt(target);
    const rect = canvas.getBoundingClientRect();
    const picked = draw.pointAt({clientX:rect.left+screen.x,clientY:rect.top+screen.y});
    const pickError = Math.hypot(picked.x-target.x,picked.y-target.y);
    const baseline=readPixels();
    const projection=new THREE.Matrix4().fromArray(canvas.dataset.cameraProjection.split(',').map(Number));
    function changedAt(point, pixels) {
      const p=new THREE.Vector3(point.x/100,.16,point.y/100).applyMatrix4(projection);
      // readPixels sees the framebuffer before the canvas CSS transform.
      const scaleX = new DOMMatrix(getComputedStyle(canvas).transform).a;
      const x=Math.round((scaleX*p.x+1)*canvas.width/2),y=Math.round((p.y+1)*canvas.height/2);
      let changed=0;
      for(let dy=-2;dy<=2;dy++)for(let dx=-2;dx<=2;dx++) {
        const offset=((y+dy)*canvas.width+x+dx)*4;
        if(Math.abs(pixels[offset]-baseline[offset])+Math.abs(pixels[offset+1]-baseline[offset+1])+Math.abs(pixels[offset+2]-baseline[offset+2])>40)changed++;
      }
      return changed;
    }
    const shape={type:'sweep',from:{x:center.x-200,y:center.y},to:center,range:400,radiusStart:100,radiusEnd:150};
    const rear={x:shape.from.x-100,y:center.y},front={x:shape.from.x+550,y:center.y};
    draw.showTargetPreview({valid:true,shape});draw(run);const rounded=readPixels();
    draw.showTargetPreview({valid:true,shape:{...shape,transverse:true}});draw(run);const flat=readPixels();
    draw.showTargetPreview({valid:true,castRange:{center,radius:350},shape:{type:'circle',center,radius:200}});draw(run);const circle=readPixels();
    const result={pickError,roundedRear:changedAt(rear,rounded),roundedFront:changedAt(front,rounded),
      flatRear:changedAt(rear,flat),flatFront:changedAt(front,flat),circleEdge:changedAt({x:center.x+200,y:center.y},circle),
      circleSamples:[0,Math.PI/2,Math.PI,Math.PI*1.5].map(angle=>changedAt({x:center.x+200*Math.cos(angle),y:center.y+200*Math.sin(angle)},circle)),castRange:canvas.dataset.targetCastRange,gl:gl.getError()};
    draw.showTargetPreview();draw(run);
    draw.setView('oblique');draw.setOrbit(true);draw.zoomView(.1);draw(run);
    return result;
  })()`);
  await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:500,y:400});
  await cmd('Input.dispatchMouseEvent',{type:'mousePressed',x:500,y:400,button:'left',clickCount:1});
  await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:600,y:50,buttons:1});
  await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',x:600,y:50,button:'left',clickCount:1});
  const footprint = await evaluate(`(async()=>{
    const {draw,run,canvas}=fixture;draw.setOrbit(false);draw(run);
    const {map}=await import('/src/game/m2/map.ts');
    const THREE=await import('/node_modules/.vite/deps/three.js');
    const points=draw.viewFootprint();
    const matrix=new THREE.Matrix4().fromArray(canvas.dataset.cameraProjection.split(',').map(Number));
    return {pitch:Number(canvas.dataset.cameraPitch),points,
      onMap:points.every(p=>p.x>=map.bounds.minX-1e-8&&p.x<=map.bounds.maxX+1e-8&&p.y>=map.bounds.minY-1e-8&&p.y<=map.bounds.maxY+1e-8),
      inFrustum:points.every(p=>new THREE.Vector3(p.x/100,0,p.y/100).applyMatrix4(matrix).toArray().every(v=>Math.abs(v)<=1+1e-8))};
  })()`);
  const result={initial,recovery,inFlight,geometry,footprint,errors};
  console.log(JSON.stringify(result));
  await mkdir('/tmp/td3-scene-runtime',{recursive:true});
  await writeFile('/tmp/td3-scene-runtime/results.json',JSON.stringify(result,null,2));
  if (!process.env.M2_SCENE_REPRO) {
    assert.equal(initial.eastRight,true);
    assert.equal(initial.northUp,true);
    assert.equal(recovery.gl,0);
    assert.equal(recovery.statusRestored,'ready');
    assert.equal(recovery.projection,initial.projection);
    assert.equal(recovery.requestIncrease,0);
    assert.equal(recovery.changed,0,'Recovered paused scene must preserve its visible pixels');
    assert.equal(inFlight.waitingStatus,'restoring');
    assert.equal(inFlight.status,'ready');
    assert.equal(inFlight.gl,0);
    assert.equal(inFlight.invalidated,true);
    assert.equal(inFlight.loaded,true);
    assert.equal(inFlight.duplicateRequests,0);
    assert.ok(Number(inFlight.instances)>=3);
    assert.ok(geometry.pickError < 1e-6);
    assert.ok(geometry.roundedRear>0&&geometry.roundedFront>0);
    assert.equal(geometry.flatRear,0);assert.equal(geometry.flatFront,0);
    assert.ok(geometry.circleEdge>0);assert.equal(geometry.castRange,'350');
    assert.equal(geometry.gl,0);
    assert.equal(footprint.pitch,18);assert.ok(footprint.points.length>=3);
    assert.equal(footprint.onMap,true);assert.equal(footprint.inFrustum,true);
    assert.deepEqual(errors,[]);
  }
  await evaluate('fixture.draw.dispose()');
} finally {
  await browser.stop(ws);
  await server.close();
}
