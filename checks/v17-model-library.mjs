import assert from "node:assert/strict";
import { mkdir, writeFile, readFile } from "node:fs/promises";
import { createServer } from "vite";
import { parseMDX } from "war3-model";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-library-" });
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
const directory = process.env.V17_MODEL_EVIDENCE_DIR ?? 'docs/evidence/map-17.2.6/concentrated-validation/model-library';
const bindings = JSON.parse(await readFile('src/assets/m2/bindings.json','utf8'));
const manifest = JSON.parse(await readFile('src/assets/m2/models.json','utf8'));
const ground = JSON.parse(await readFile('src/assets/m2/ground-items.json','utf8'));
const portraits = JSON.parse(await readFile('src/assets/m2/portraits.json','utf8'));
const referenced = new Set(Object.values(bindings).map(binding=>binding.asset));
for(const entry of [...Object.values(ground.items),...Object.values(portraits)])referenced.add(entry.asset);
referenced.add(ground.asset);
for(const asset of referenced)for(const child of Object.values(manifest[asset].dependencies??{}))referenced.add(child);
const allAssets = [...referenced];
const offset = Number(process.env.V17_MODEL_OFFSET ?? 0);
const limit = Number(process.env.V17_MODEL_LIMIT ?? allAssets.length);
const selectedIds = process.env.V17_MODEL_IDS?.split(",");
const assets = selectedIds ? allAssets.filter(id=>selectedIds.includes(id)) : allAssets.slice(offset,offset+limit);
const framingOverrides = {};
// This wing's authored Info box is over 100 times its actual mesh size.
// Frame the measured geometry rather than making visibility depend on subpixels.
const wing = 'map1726-db04a77031845d3e-effect';
if (assets.includes(wing)) {
  const bytes = await readFile(`src/assets/m2/${wing}/model.mdx`);
  const model = parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
  const minimum = [Infinity, Infinity, Infinity], maximum = [-Infinity, -Infinity, -Infinity];
  for (const mesh of model.Geosets) for (let index = 0; index < mesh.Vertices.length; index++) {
    minimum[index % 3] = Math.min(minimum[index % 3], mesh.Vertices[index]);
    maximum[index % 3] = Math.max(maximum[index % 3], mesh.Vertices[index]);
  }
  assert.ok(model.Info.MaximumExtent[2] - model.Info.MinimumExtent[2] > 100 * (maximum[2] - minimum[2]));
  framingOverrides[wing] = { MinimumExtent: minimum, MaximumExtent: maximum };
}
const invisibleDeath = new Set(['map625-f859f03856051222-structure-upgrade-first','map625-f859f03856051222-structure-upgrade-second','map1726-c68f696c9cd6a87e']);
for(const id of assets.filter(id=>invisibleDeath.has(id))) {
  const bytes=await readFile(`src/assets/m2/${id}/model.mdx`);
  const model=parseMDX(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength));
  const death=model.Sequences.find(sequence=>sequence.Name==='Death');
  assert.deepEqual([...death.Interval],id.startsWith("map625-")?[303333,304833]:[42000,51400]);
  for(const [index] of model.Geosets.entries()) {
    const alpha=model.GeosetAnims.find(animation=>animation.GeosetId===index).Alpha;
    assert.equal(alpha.LineType,0);assert.equal(alpha.GlobalSeqId,null);
    assert.equal(alpha.Keys.findLast(key=>key.Frame<=death.Interval[0]).Vector[0],0);
    assert.ok(alpha.Keys.filter(key=>key.Frame>death.Interval[0]&&key.Frame<=death.Interval[1]).every(key=>key.Vector[0]===0));
  }
  if(id==='map1726-c68f696c9cd6a87e')for(const emitter of model.ParticleEmitters2){
    const rate=emitter.EmissionRate;
    assert.equal(rate.LineType,0);assert.equal(rate.GlobalSeqId,null);
    assert.equal(rate.Keys.findLast(key=>key.Frame<=death.Interval[0]).Vector[0],0);
    assert.ok(rate.Keys.filter(key=>key.Frame>death.Interval[0]&&key.Frame<=death.Interval[1]).every(key=>key.Vector[0]===0));
  }
}
const rows=[];
try {
  await mkdir(directory,{recursive:true});
  await cmd('Runtime.enable');await cmd('Page.enable');
  await cmd('Emulation.setDeviceMetricsOverride',{width:1200,height:900,deviceScaleFactor:1,mobile:false});
  for(let start=0;start<assets.length;start+=8){
    await loadPage('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    const batch=assets.slice(start,start+8).map(id=>({id,...manifest[id],framingBounds:framingOverrides[id],portraitContent:Object.entries(portraits).find(([,entry])=>entry.asset===id&&entry.source==='dedicated')?.[0],expectedInvisible:invisibleDeath.has(id)?{Death:'Raw MDX Death hides every geoset; Lightning Revenant also stops all seven emitters. Independently asserted from source tracks.'}:{}}));
    const result=await evaluate(`(async()=>{
      document.body.innerHTML='<canvas width="1200" height="900"></canvas>';
      const THREE=await import('/node_modules/.vite/deps/three.js');
      const {loadM2Model}=await import('/src/m2-models.ts');
      const {createM2Portrait}=await import('/src/m2-portrait.ts');
      const canvas=document.querySelector('canvas'),gl=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
      gl.depthFunc(gl.LEQUAL);gl.clearColor(.25,.25,.25,1);
      const camera=new THREE.PerspectiveCamera(40,300/450,.01,100);
      camera.position.set(3,2.4,4);camera.lookAt(0,.8,0);camera.updateMatrixWorld();
      const rows=[];
      for(const [index,entry] of ${JSON.stringify(batch)}.entries()){
        let draw;
        try {
          draw=await loadM2Model(entry.id,gl);
          const x=index%4*300,y=index<4?450:0;
          if(entry.portraitContent){
            const container=document.createElement('div');
            container.style.cssText='position:absolute;left:'+x+'px;top:'+(900-y-450)+'px;width:300px;height:450px';
            document.body.append(container);
            const portrait=createM2Portrait(container,()=>draw.source);
            const samples=[];
            for(const time of [0,100,250,500,1000,2000]){
              portrait.update(entry.portraitContent,time);
              const nativeCanvas=container.querySelector('canvas'),context=nativeCanvas.getContext('webgl2');
              const data=new Uint8Array(nativeCanvas.width*nativeCanvas.height*4);
              context.readPixels(0,0,nativeCanvas.width,nativeCanvas.height,context.RGBA,context.UNSIGNED_BYTE,data);
              let lit=0;for(let i=0;i<data.length;i+=4)if(Math.abs(data[i]-9)>4||Math.abs(data[i+1]-11)>4||Math.abs(data[i+2]-10)>4)lit++;
              samples.push({time,lit,gl:context.getError(),status:container.dataset.portraitStatus,sequence:container.dataset.portraitSequence});
            }
            const failures=[];
            if(!samples.some(sample=>sample.lit>0))failures.push('Native portrait has no visible sample');
            if(samples.some(sample=>sample.gl!==0||sample.status!=='animated'))failures.push('Native portrait rendering failed');
            rows.push({id:entry.id,status:failures.length?'failed':'passed',failures,scope:'Actual portrait component with native camera and sequence',samples});
            portrait.dispose();continue;
          }
          gl.viewport(x,y,300,450);gl.enable(gl.SCISSOR_TEST);gl.scissor(x,y,300,450);
          const samples=[];
          const model=draw.source.model;
          const point=new THREE.Vector3();
          const framing=new THREE.Box3();
          const sphere=new THREE.Sphere();
          const direction=new THREE.Vector3(3,2.4,4).normalize();
          for(const clip of ['Stand',...(entry.noWalk||entry.static?[]:['Walk']),...(entry.noAttack||entry.static?[]:['Attack']),...(entry.noDeath||entry.static?[]:['Death'])]){
            draw.reset();
            const duration=draw.duration(clip)??0;
            const birth=model.Sequences.find(sequence=>sequence.Name.trim().toLowerCase()==="birth");
            const birthDuration=entry.static&&birth?birth.Interval[1]-birth.Interval[0]:0;
            const times=[...new Set([0,16,33,50,100,250,500,1000,2000,duration*.25,duration*.5,duration*.9,birthDuration*.25,birthDuration*.5,birthDuration*.9,birthDuration+250])].sort((a,b)=>a-b);
            for(const time of times){
              draw.beginFrame();gl.depthMask(true);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
              const options={instanceId:entry.id+clip,timeMs:time,...(entry.id==='map1726-4bcac6105df34a1f-effect'?{sequence:5}:{})};
              // Ribbon-only effects require their attached source to move.
              const moving=entry.static&&model.RibbonEmitters.length>0;
              const position=moving?time/1000*.4:0;
              const state=draw(camera,position,0,.4,time,clip,1,0,undefined,false,options);
              framing.min.fromArray((entry.framingBounds??draw.source.bounds).MinimumExtent);
              framing.max.fromArray((entry.framingBounds??draw.source.bounds).MaximumExtent);
              framing.applyMatrix4(state.matrix);
              for(const [,history] of draw.history().playback.instances){
                for(const emitter of history.particles)for(const particle of emitter.particles)
                  framing.expandByPoint(point.fromArray(particle.pos).applyMatrix4(state.matrix));
                for(const emitter of history.ribbons)for(let vertex=0;vertex<emitter.vertices.length;vertex+=3)
                  framing.expandByPoint(point.fromArray(emitter.vertices,vertex).applyMatrix4(state.matrix));
              }
              framing.getBoundingSphere(sphere);
              sphere.radius=Math.max(.5,sphere.radius);
              const distance=sphere.radius/Math.sin(Math.atan(Math.tan(camera.fov*Math.PI/360)*camera.aspect))*1.2;
              camera.near=Math.max(.001,distance/1000);camera.far=distance*5+100;
              camera.position.copy(sphere.center).addScaledVector(direction,distance);
              camera.lookAt(sphere.center);camera.updateProjectionMatrix();camera.updateMatrixWorld();
              gl.depthMask(true);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
              draw(camera,position,0,.4,time,clip,1,0,undefined,false,options);
              const data=new Uint8Array(300*450*4);gl.readPixels(x,y,300,450,gl.RGBA,gl.UNSIGNED_BYTE,data);
              let lit=0;for(let i=0;i<data.length;i+=4)if(Math.abs(data[i]-64)>4||Math.abs(data[i+1]-64)>4||Math.abs(data[i+2]-64)>4)lit++;
              samples.push({clip,time,lit,substitute:state.substitute??null,children:state.children,particles:state.particles,ribbons:state.ribbons,gl:gl.getError()});
              draw.endFrame();
            }
          }
          const failures=[];
          if(samples.some(row=>row.gl!==0))failures.push('WebGL error');
          for(const clip of new Set(samples.map(row=>row.clip)))if(!entry.attachmentsOnly&&!entry.expectedInvisible[clip]&&!samples.some(row=>row.clip===clip&&row.lit>0))failures.push(clip+' has no visible sample');
          rows.push({id:entry.id,status:failures.length?'failed':entry.attachmentsOnly?'attachments_only':'passed',failures,expectedInvisible:entry.expectedInvisible,samples});
        }catch(error){rows.push({id:entry.id,status:'failed',error:error.stack??String(error)});}
        finally{draw?.dispose();gl.disable(gl.SCISSOR_TEST);}
      }
      return rows;
    })()`);
    rows.push(...result);
    await writeFile(directory+`/batch-${offset+start}.json`,JSON.stringify({rows:result,errors},null,2)+'\n');
    if(start===0||result.some(row=>row.status==='failed')){
      const screenshot=await cmd('Page.captureScreenshot',{format:'png'});
      await writeFile(directory+`/batch-${offset+start}.png`,Buffer.from(screenshot.data,'base64'));
    }
    console.log(JSON.stringify({checked:rows.length,selected:assets.length,total:allAssets.length,failures:rows.filter(row=>row.status==='failed').length}));
  }
  await writeFile(directory+`/result-${offset}.json`,JSON.stringify({scope:'All bound assets plus attachment dependency closure; normalized model visibility, native binding scale checked separately',offset,selected:assets.length,total:allAssets.length,rows,errors},null,2)+'\n');
  assert.deepEqual(rows.filter(row=>row.status==='failed'),[]);
  assert.deepEqual(errors,[]);
}finally{await browser.stop(ws);await server.close();}
