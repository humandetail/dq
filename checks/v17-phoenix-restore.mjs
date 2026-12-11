import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-phoenix-" });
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
  for(const skill of ['A258','A259','A263']) {
    await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const fixture=await evaluate(`(async()=>{
      const skill=${JSON.stringify(skill)};
      const {newMatch,enqueue,drain,inspectBuildPlacement}=await import('/src/game/m2/match.ts');
      const {map}=await import('/src/game/m2/map.ts');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');
      const {emptySeasons}=await import('/src/game/m2/seasons.ts');
      let run;
      for(let seed=1;seed<=200;seed++){const next=newMatch('phoenix-browser-'+skill,seed,emptySeasons());if(next.openingCandidates.includes('i600')){run=next;break;}}
      if(!run)throw Error('No natural opening offer');
      const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
      const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));return run.commandResults[id];};
      issue('pack',{type:'use-item',itemId:run.inventory.find(item=>item.itemId==='i004').id});
      const choice=issue('opening',{type:'choose-opening',card:'i600'});
      let action;
      for(let radius=96;radius<=384&&!action;radius+=32)for(let step=0;step<16;step++){
        const point={x:Math.round((map.worker.x+radius*Math.cos(step*Math.PI/8))/32)*32,y:Math.round((map.worker.y+radius*Math.sin(step*Math.PI/8))/32)*32};
        const next={type:'build-card',cardId:choice.createdId,point};
        if(inspectBuildPlacement(run,next).ok){action=next;break;}
      }
      if(!action)throw Error('No legal build point');
      const built=issue('build',action);advance(run.queue.nowUs+1000000);
      const tower=run.structures.find(unit=>unit.id===built.createdId);
      issue('skin',{type:'choose-skin',towerId:tower.id,choice:'S472'});
      issue('learn',{type:'learn-skill',towerId:tower.id,skillId:skill});
      const point=skill==='A263'?undefined:{x:tower.x+(tower.x+300<=map.bounds.maxX?300:-300),y:tower.y};
      issue('cast',{type:'cast-hero',towerId:tower.id,skillId:skill,point});
      advance(run.queue.pending.find(event=>event.payload.type==='hero-spell').dueUs);
      const eventType=skill==='A258'?'phoenix-spirits':skill==='A259'?'phoenix-ray':'phoenix-supernova';
      advance(run.queue.pending.find(event=>event.payload.type===eventType).dueUs);
      run.clock.paused=true;run.clock.targetUs=run.queue.nowUs;
      const field=skill==='A258'?'fireSpirits':skill==='A259'?'sunRay':'supernova';
      const expected={matchId:run.matchId,towerId:tower.id,skill,field,progress:tower[field],mana:tower.mana,hp:tower.life.hp,maximum:tower.life.maximum};
      const store=createM3SaveStore(()=>true,()=>true);
      await store.withWriter(session=>session.checkpoint?session.restart(session.checkpoint,{score:0,claims:[],seasons:run.seasons},run):session.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return expected;
    })()`);
    await cmd('Page.navigate',{url:base+'/m2.html'});
    await until('document.querySelector("#field")?.dataset.ready === "true" && /已载入|已保存/.test(document.querySelector("#save")?.textContent)');
    await cmd('Page.reload');
    await until('document.querySelector("#field")?.dataset.ready === "true" && /已载入|已保存/.test(document.querySelector("#save")?.textContent)');
    const before=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return {matchId:row.run.matchId,progress:t[${JSON.stringify(fixture.field)}],paused:row.run.clock.paused,mana:t.mana,hp:t.life.hp};})()`);
    assert.equal(before.matchId,fixture.matchId);assert.deepEqual(before.progress,fixture.progress);assert.ok(before.paused);assert.equal(before.mana,fixture.mana);
    if(skill==='A259'){
      await until('document.querySelectorAll(".hero-shortcuts button").length > 1');
      await evaluate('document.querySelectorAll(".hero-shortcuts button")[1].click()');
      await until('document.querySelector("[data-skill=A261]")?.textContent.includes("停止炙烤")');
      await evaluate('document.querySelector("[data-skill=A261]").click()');
    }
    await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("继续")');
    await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return !t[${JSON.stringify(fixture.field)}];})()`);
    await evaluate('document.querySelector("#pause").click()');
    await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");const row=await createM3SaveStore(()=>true,()=>true).read();return row.run.clock.paused;})()');
    const after=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const row=await createM3SaveStore(()=>true,()=>true).read();const t=row.run.structures.find(t=>t.id===${fixture.towerId});return {matchId:row.run.matchId,progress:t[${JSON.stringify(fixture.field)}]??null,templateId:t.templateId,paused:row.run.clock.paused,hp:t.life.hp,maximum:t.life.maximum,mana:t.mana,manaMaximum:t.manaMaximum};})()`);
    assert.equal(after.matchId,fixture.matchId);assert.equal(after.progress,null);assert.equal(after.templateId,'G089');
    if(skill==='A263'){assert.equal(after.hp,after.maximum);assert.equal(after.mana,after.manaMaximum);}
    assert.deepEqual(errors,[]);
    rows.push({fixture,before,after});
    await mkdir('docs/evidence/map-17.2.6',{recursive:true});
    await writeFile('docs/evidence/map-17.2.6/phoenix-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===3?'PASS':'IN_PROGRESS'},null,2)+'\n');
  }
  console.log(JSON.stringify({result:'PASS',skills:rows.length}));
} finally { await browser.stop(ws);await server.close(); }
