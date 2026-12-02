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
  await cmd("Page.navigate", {url:base+'/src/game/m2/save.ts'});
  for (let i=0;i<150;i++) {
    if (await evaluate('document.readyState === "complete" && location.pathname.endsWith("save.ts")')) break;
    await new Promise(resolve=>setTimeout(resolve,100));
  }
  const result=await evaluate(`(async()=>{
    const THREE=await import('/node_modules/.vite/deps/three.js');
    const {ModelRenderer}=await import('/node_modules/war3-model/dist/es/war3-model.mjs');
    const {sampleM2Lighting,installM2ModelLighting}=await import('/src/m2-lighting.ts');
    const {disposeM2Renderer}=await import('/src/m2-model-dispose.ts');
    const canvas=document.createElement('canvas'); canvas.width=128;canvas.height=128;document.body.append(canvas);
    const gl=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
    const resources={buffers:new Set(),textures:new Set(),programs:new Set()};
    for(const [name,set]of [['Buffer',resources.buffers],['Texture',resources.textures],['Program',resources.programs]]){
      const add=gl['create'+name].bind(gl),remove=gl['delete'+name].bind(gl);
      gl['create'+name]=(...params)=>{const item=add(...params);set.add(item);return item};
      gl['delete'+name]=item=>{set.delete(item);return remove(item)};
    }
    const camera=new THREE.OrthographicCamera(-2,2,2,-2,.1,10);camera.position.z=5;camera.updateMatrixWorld();
    const output=[];
    for(const software of [false,true]) {
      const node={Name:'test',ObjectId:0,Parent:null,Flags:256,PivotPoint:new Float32Array(3)};
      const model={Version:800,Info:{},Sequences:[{Name:'Stand',Interval:new Uint32Array([0,1000]),NonLooping:0}],
        Textures:[{Image:'',ReplaceableId:1,Flags:0}],Materials:[{Layers:[{FilterMode:0,TextureID:0,Shading:16,Alpha:1}]}],
        Geosets:[{Vertices:new Float32Array([-1,-1,0,1,-1,0,0,1,0]),Normals:new Float32Array([0,0,1,0,0,1,0,0,1]),
          TVertices:[new Float32Array([0,0,1,0,.5,1])],VertexGroup:new Uint8Array([0,0,0]),Groups:[[0]],
          Faces:new Uint16Array([0,1,2]),MaterialID:0}],
        Bones:[node],Nodes:[node],PivotPoints:[node.PivotPoint],GlobalSequences:[],GeosetAnims:[],TextureAnims:[],
        Attachments:[],ParticleEmitters:[],ParticleEmitters2:[],RibbonEmitters:[],EventObjects:[],Cameras:[],Lights:[],Helpers:[],CollisionShapes:[]};
      const renderer=new ModelRenderer(model),apply=installM2ModelLighting(renderer,gl);
      const getParameter=gl.getParameter.bind(gl);
      if(software)gl.getParameter=key=>key===gl.MAX_VERTEX_UNIFORM_VECTORS?128:getParameter(key);
      renderer.initGL(gl);gl.getParameter=getParameter;
      renderer.setSequence(0);renderer.setTeamColor([1,1,1]);renderer.update(0);
      const identity=new THREE.Matrix3();
      function draw(light,boneAngle=0,unshaded=false,normalMatrix=identity){
        model.Materials[0].Layers[0].Shading=16+(unshaded?1:0);
        renderer.rendererData.nodes[0].matrix.set(new THREE.Matrix4().makeRotationY(boneAngle).elements);
        apply(light,normalMatrix.elements);gl.viewport(0,0,128,128);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
        renderer.render(camera.matrixWorldInverse.elements,camera.projectionMatrix.elements,{});
        const pixel=new Uint8Array(4);gl.readPixels(64,64,1,1,gl.RGBA,gl.UNSIGNED_BYTE,pixel);return [...pixel];
      }
      const white={direction:[0,0,1],color:[1,1,1],intensity:.6,ambientColor:[1,1,1],ambientIntensity:.2};
      const noon={...sampleM2Lighting(60000).unit,direction:[0,0,1]};
      const midnight={...sampleM2Lighting(180000).unit,direction:[0,0,1]};
      output.push({software:renderer.softwareSkinning,front:draw(white),boneRotated:draw(white,Math.PI/3),
        instanceRotated:draw(white,0,false,new THREE.Matrix3().getNormalMatrix(new THREE.Matrix4().makeRotationY(Math.PI/3))),
        noon:draw(noon),midnight:draw(midnight),unshadedNoon:draw(noon,0,true),unshadedMidnight:draw(midnight,0,true),error:gl.getError()});
      disposeM2Renderer(renderer,gl);
    }
    return {samples:output,released:{buffers:resources.buffers.size,textures:resources.textures.size,programs:resources.programs.size}};
  })()`);
  for(const row of result.samples){
    assert.ok(Math.abs(row.front[0]-204)<=1,JSON.stringify(row));
    assert.ok(Math.abs(row.boneRotated[0]-128)<=1,JSON.stringify(row));
    assert.ok(Math.abs(row.instanceRotated[0]-128)<=1,JSON.stringify(row));
    assert.notDeepEqual(row.noon,row.midnight);
    assert.deepEqual(row.unshadedNoon,row.unshadedMidnight);
    assert.deepEqual(row.unshadedNoon,[255,255,255,255]);
    assert.equal(row.error,0);
  }
  assert.equal(result.samples[0].software,false);assert.equal(result.samples[1].software,true);
  assert.deepEqual(result.released,{buffers:0,textures:0,programs:0});
  assert.deepEqual(errors,[]);
  await mkdir('/tmp/td3-parity-lighting',{recursive:true});
  await writeFile('/tmp/td3-parity-lighting/results.json',JSON.stringify(result,null,2)+'\n');
  console.log('PASS: source day/night, Unshaded, hardware/software bone normals, instance normal matrix, GL errors and zero retained resources');
} finally {await browser.stop(ws);await server.close();}
