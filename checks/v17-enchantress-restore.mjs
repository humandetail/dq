import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-enchantress-" });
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
}try {
  await cmd('Runtime.enable');
  const rows=[];
  for(const skill of ['A265','A273','A267','A274']) {
    await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const fixture=await evaluate(`(async()=>{
      const skill=${JSON.stringify(skill)};const skin=skill==='A273'||skill==='A274';
      const nature=skill==='A265'||skill==='A273';
      const {newMatch,enqueue,drain,inspectBuildPlacement}=await import('/src/game/m2/match.ts');
      const {map}=await import('/src/game/m2/map.ts');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');
      const {emptySeasons}=await import('/src/game/m2/seasons.ts');
      let run;
      for(let seed=1;seed<=200;seed++){const next=newMatch('enchantress-browser-'+skill,seed,emptySeasons());if(next.openingCandidates.includes('i601')){run=next;break;}}
      if(!run)throw Error('No natural opening');
      const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
      const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));return run.commandResults[id];};
      issue('pack',{type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});
      const choice=issue('opening',{type:'choose-opening',card:'i601'});
      let action;
      for(let radius=96;radius<=384&&!action;radius+=32)for(let step=0;step<16;step++){
        const point={x:Math.round((map.worker.x+radius*Math.cos(step*Math.PI/8))/32)*32,y:Math.round((map.worker.y+radius*Math.sin(step*Math.PI/8))/32)*32};
        const next={type:'build-card',cardId:choice.createdId,point};if(inspectBuildPlacement(run,next).ok){action=next;break;}
      }
      if(!action)throw Error('No legal placement');
      const built=issue('build',action);advance(run.queue.nowUs+1000000);
      const tower=run.structures.find(t=>t.id===built.createdId);
      if(skin)issue('skin',{type:'choose-skin',towerId:tower.id,choice:'S492'});
      issue('learn',{type:'learn-skill',towerId:tower.id,skillId:skill});
      let shot;
      if(nature){
        issue('cast',{type:'cast-hero',towerId:tower.id,skillId:skill});
        advance(run.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);
        advance(run.queue.pending.find(e=>e.payload.type==='natures-aid').dueUs);
      } else {
        for(let step=0;step<3000&&!shot&&run.phase==='running';step++){
          advance(run.queue.nowUs+50000);
          shot=run.queue.pending.find(e=>e.payload.type==='weapon-impact'&&e.payload.shot.impetusPaid);
        }
        if(!shot)throw Error('No natural Impetus shot '+run.queue.nowUs+' '+run.phase);
        issue('auto-off',{type:'toggle-flame-arrows',towerId:tower.id});
      }
      run.clock.paused=true;run.clock.targetUs=run.queue.nowUs;
      const expected={matchId:run.matchId,towerId:tower.id,skill,nature,templateId:tower.templateId,mana:tower.mana,
        aid:tower.naturesAid??null,shot:shot?{timerId:shot.timerId,dueUs:shot.dueUs,shot:shot.payload.shot}:null,kills:run.kills??0};
      const store=createM3SaveStore(()=>true,()=>true);
      await store.withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return expected;
    })()`);
    await cmd('Page.navigate',{url:base+'/m2.html'});
    await until('document.querySelector("#field")?.dataset.ready === "true"');
    const visual=fixture.nature?'renderedAttendants':'renderedImpetus';
    await until(`Boolean(document.querySelector('#field').dataset[${JSON.stringify(visual)}])`);
    const first=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    const origin=await evaluate('performance.timeOrigin');
    await cmd('Page.reload');
    await until(`performance.timeOrigin > ${origin}`);
    await until('document.querySelector("#field")?.dataset.ready === "true"');
    await until(`Boolean(document.querySelector('#field').dataset[${JSON.stringify(visual)}])`);
    const second=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    assert.equal(first,second);
    const before=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const t=run.structures.find(t=>t.id===${fixture.towerId});return {matchId:run.matchId,paused:run.clock.paused,mana:t.mana,aid:t.naturesAid??null,shot:run.queue.pending.find(e=>e.timerId===${fixture.shot?.timerId??-1})??null};})()`);
    assert.equal(before.matchId,fixture.matchId);assert.ok(before.paused);assert.equal(before.mana,fixture.mana);
    assert.deepEqual(before.aid,fixture.aid);if(fixture.shot)assert.deepEqual(before.shot.payload.shot,fixture.shot.shot);
    await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("继续")');
    await evaluate('document.querySelector("#pause").click()');
    await until(`!document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    await evaluate('document.querySelector("#pause").click()');
    await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");return (await createM3SaveStore(()=>true,()=>true).read()).run.clock.paused;})()');
    const after=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const t=run.structures.find(t=>t.id===${fixture.towerId});return {matchId:run.matchId,mana:t.mana,aid:t.naturesAid??null,templateId:t.templateId,kills:run.kills??0,hits:run.recentHits??[]};})()`);
    assert.equal(after.matchId,fixture.matchId);assert.equal(after.templateId,fixture.templateId);assert.equal(after.aid,null);
    if(!fixture.nature)assert.ok(after.hits.some(h=>h.casterId===fixture.towerId));
    assert.deepEqual(errors,[]);rows.push({fixture,before,first,second,after});
    await mkdir('docs/evidence/map-17.2.6',{recursive:true});
    await writeFile('docs/evidence/map-17.2.6/enchantress-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===4?'PASS':'IN_PROGRESS'},null,2)+'\n');
  }
  console.log(JSON.stringify({result:'PASS',scenarios:rows.length}));
}finally{await browser.stop(ws);await server.close();}
