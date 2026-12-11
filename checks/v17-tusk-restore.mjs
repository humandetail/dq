import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-tusk-" });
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
try {
  await cmd('Runtime.enable');
  const rows=[];
  const scenarios=['sigil','shard','barrier','punch'].flatMap(kind=>[kind,kind+'-skin']);
  for(const scenario of scenarios) {
    await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const fixture=await evaluate(`(async()=>{
      const scenario=${JSON.stringify(scenario)};const skin=scenario.endsWith('-skin');
      const kind=scenario.replace('-skin','');
      const skill=kind==='sigil'?(skin?'A276':'A269'):kind==='punch'?'A270':'A268';
      const {newMatch,enqueue,drain,inspectBuildPlacement}=await import('/src/game/m2/match.ts');
      const {map}=await import('/src/game/m2/map.ts');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');
      const {emptySeasons}=await import('/src/game/m2/seasons.ts');
      let run;
      for(let seed=1;seed<=200;seed++){const next=newMatch('tusk-browser-'+scenario,seed,emptySeasons());if(next.openingCandidates.includes('i602')){run=next;break;}}
      if(!run)throw Error('No natural opening');
      const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
      const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));return run.commandResults[id];};
      issue('pack',{type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});
      const choice=issue('opening',{type:'choose-opening',card:'i602'});
      let action;
      for(let radius=96;radius<=384&&!action;radius+=32)for(let step=0;step<16;step++){
        const point={x:Math.round((map.worker.x+radius*Math.cos(step*Math.PI/8))/32)*32,y:Math.round((map.worker.y+radius*Math.sin(step*Math.PI/8))/32)*32};
        const next={type:'build-card',cardId:choice.createdId,point};if(inspectBuildPlacement(run,next).ok){action=next;break;}
      }
      if(!action)throw Error('No legal placement');
      const built=issue('build',action);advance(run.queue.nowUs+1000000);
      const tower=run.structures.find(t=>t.id===built.createdId);
      if(skin)issue('skin',{type:'choose-skin',towerId:tower.id,choice:'S502'});
      issue('learn',{type:'learn-skill',towerId:tower.id,skillId:skill});

      issue('auto-off',{type:'set-auto-mode',towerId:tower.id,key:skill,enabled:false});
      issue('cast',{type:'cast-hero',towerId:tower.id,skillId:skill,point:{x:tower.x+800,y:tower.y}});
      advance(run.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);
      if(kind==='sigil')advance(run.queue.nowUs+1000000);
      if(kind==='shard')advance(run.queue.nowUs+300000);
      if(kind==='barrier')advance(run.queue.nowUs+850000);
      if(kind==='punch') {
        for(let step=0;step<3000&&!Object.keys(run.walrusFlights??{}).length&&run.phase==='running';step++)advance(run.queue.nowUs+20000);
        if(!Object.keys(run.walrusFlights??{}).length)throw Error('No natural Walrus attack '+run.queue.nowUs+' '+run.phase);
        advance(run.queue.nowUs+100000);
      }
      run.clock.paused=true;run.clock.targetUs=run.queue.nowUs;
      const expected={scenario,kind,skin,matchId:run.matchId,towerId:tower.id,templateId:tower.templateId,mana:tower.mana,
        sigil:tower.frozenSigil??null,shard:tower.iceShards??null,barriers:run.iceBarriers??[],flights:run.walrusFlights??{},
        livingVictims:Object.values(run.walrusFlights??{}).map(f=>({targetId:f.targetId,alive:run.enemies.some(e=>e.id===f.targetId)}))};
      const store=createM3SaveStore(()=>true,()=>true);
      await store.withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return expected;
    })()`);
    await cmd('Page.navigate',{url:base+'/m2.html'});
    await until('document.querySelector("#field")?.dataset.ready === "true"');
    const visual=fixture.kind==='punch'?'walrusFlights':'renderedTusk';
    await until(`Boolean(document.querySelector('#field').dataset[${JSON.stringify(visual)}])`);
    const first=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    const origin=await evaluate('performance.timeOrigin');
    await cmd('Page.reload');
    await until(`performance.timeOrigin > ${origin}`);
    await until('document.querySelector("#field")?.dataset.ready === "true"');
    await until(`Boolean(document.querySelector('#field').dataset[${JSON.stringify(visual)}])`);
    const second=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    assert.equal(first,second);
    const before=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const t=run.structures.find(t=>t.id===${fixture.towerId});return {matchId:run.matchId,paused:run.clock.paused,mana:t.mana,sigil:t.frozenSigil??null,shard:t.iceShards??null,barriers:run.iceBarriers??[],flights:run.walrusFlights??{}};})()`);
    assert.equal(before.matchId,fixture.matchId);assert.ok(before.paused);assert.equal(before.mana,fixture.mana);
    for(const key of ['sigil','shard','barriers','flights'])assert.deepEqual(before[key],fixture[key]);
    await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("继续")');
    await evaluate('document.querySelector("#pause").click()');
    // A shard turns into an independent barrier; observe that transition too.
    if(fixture.kind==='shard')await until('document.querySelector("#field").dataset.renderedTusk.includes(":O00")');
    await until(`!document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    await evaluate('document.querySelector("#pause").click()');
    await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");return (await createM3SaveStore(()=>true,()=>true).read()).run.clock.paused;})()');
    const after=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const t=run.structures.find(t=>t.id===${fixture.towerId});return {matchId:run.matchId,templateId:t.templateId,sigil:t.frozenSigil??null,shard:t.iceShards??null,barriers:run.iceBarriers??[],flights:run.walrusFlights??{}};})()`);
    assert.equal(after.matchId,fixture.matchId);assert.equal(after.templateId,fixture.templateId);
    assert.equal(after.sigil,null);assert.equal(after.shard,null);assert.deepEqual(after.barriers,[]);assert.deepEqual(after.flights,{});
    assert.deepEqual(errors,[]);rows.push({fixture,before,first,second,after});
    await mkdir('docs/evidence/map-17.2.6',{recursive:true});
    await writeFile('docs/evidence/map-17.2.6/tusk-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===scenarios.length?'PASS':'IN_PROGRESS'},null,2)+'\n');
  }
  console.log(JSON.stringify({result:'PASS',scenarios:rows.length}));
}finally{await browser.stop(ws);await server.close();}
