import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-invoker-" });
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
  const allScenarios=['balls','ghost','emp','meteor','wall','forge','alacrity'].flatMap(kind=>[kind,kind+'-skin']);
  const scenarios=process.env.V17_INVOKER_RESTORE_SCENARIOS?.split(',')??allScenarios;
  assert.ok(scenarios.length>0&&scenarios.every(scenario=>allScenarios.includes(scenario)));
  for(const scenario of scenarios) {
    await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
    await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const fixture=await evaluate(`(async()=>{
      const scenario=${JSON.stringify(scenario)},skin=scenario.endsWith('-skin'),kind=scenario.replace('-skin','');
      const {newMatch,enqueue,drain}=await import('/src/game/m2/match.ts');
      const {newHero}=await import('/src/game/m2/hero.ts');
      const {map}=await import('/src/game/m2/map.ts');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');
      const {emptySeasons}=await import('/src/game/m2/seasons.ts');
      const run=newMatch('invoker-browser-'+scenario,47,emptySeasons());
      const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
      const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));};
      issue('pack',{type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});
      issue('opening',{type:'choose-opening',card:run.openingCandidates[0]});
      run.queue.pending=[];run.enemies=[];
      const hero=newHero('H068');hero.level=20;hero.points=20;hero.natural={STR:100,AGI:100,INT:400};hero.ranks={A285:1,A286:1,A287:1,A288:1};
      const tower={x:map.worker.x+160,y:map.worker.y,id:900,templateId:'H068',radius:72,population:20,qualification:null,pending:null,hero,autoModes:Object.fromEntries(Array.from({length:10},(_,i)=>['A'+(292+i),false]))};
      run.structures=[tower];run.nextId=2000;
      if(skin)issue('skin',{type:'choose-skin',towerId:900,choice:'S802'});
      const cast=(skillId,options={})=>{issue('cast-'+run.queue.nowUs,{type:'cast-hero',towerId:900,skillId,...options});const event=run.queue.pending.find(e=>e.payload.type==='hero-spell');if(event)advance(event.dueUs);};
      const combination={balls:'QWE',ghost:'QQW',emp:'WWW',meteor:'EEW',wall:'QQE',forge:'EEQ',alacrity:'WWE'}[kind];
      for(const letter of combination)cast({Q:'A285',W:'A286',E:'A287'}[letter]);
      cast('A288');advance(run.queue.nowUs+100001);
      const skill=tower.invoker.slots[0];
      if(kind==='alacrity'){
        const ally={...tower,x:tower.x+200,y:tower.y+160,id:901,hero:structuredClone(tower.hero)};delete ally.invoker;run.structures.push(ally);
        cast(skill,{targetId:901});ally.x+=128; // The already attached effect must follow the current ally, not this cast point.
      }else if(kind!=='balls')cast(skill,{point:{x:tower.x+300,y:tower.y}});
      if(kind==='emp')advance(run.queue.nowUs+1000000);
      if(kind==='meteor')advance(run.queue.nowUs+1600000);
      if(kind==='forge')advance(run.queue.nowUs+100001);
      run.clock.paused=true;run.clock.speed=4;run.clock.targetUs=run.queue.nowUs;
      const expected={scenario,kind,skin,controlledHero:true,normalAcquisitionAcceptance:false,matchId:run.matchId,towerId:900,templateId:tower.templateId,
        invoker:tower.invoker,mana:tower.mana,ghost:tower.ghostWalk??null,emp:tower.emp??null,meteor:tower.meteor??null,walls:run.iceWalls??{},summons:run.summons??[],effects:run.battleAnimations??[]};
      const store=createM3SaveStore(()=>true,()=>true);
      await store.withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return expected;
    })()`);
    const needle=fixture.kind==='ghost'?':ghost-walk':fixture.kind==='emp'?fixture.skin?':q092:':':q083:':fixture.kind==='meteor'?fixture.skin?':q088:':':q079:':fixture.kind==='wall'?fixture.skin?':q090:':':q081:':fixture.kind==='forge'?fixture.skin?':b222':':b221':fixture.kind==='alacrity'?':alacrity':':T';
    const visual=fixture.kind==='alacrity'?'allyEffects':'renderedInvoker';
    await cmd('Page.navigate',{url:base+'/m2.html'});
    await until('document.querySelector("#field")?.dataset.ready === "true"');
    const visible=`document.querySelector('#field').dataset[${JSON.stringify(visual)}]?.includes(${JSON.stringify(needle)})`;
    await until(visible);
    const first=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);
    const origin=await evaluate('performance.timeOrigin');await cmd('Page.reload');
    await until(`performance.timeOrigin > ${origin}`);await until('document.querySelector("#field")?.dataset.ready === "true"');await until(visible);
    const second=await evaluate(`document.querySelector('#field').dataset[${JSON.stringify(visual)}]`);assert.equal(first,second);
    if(fixture.kind==='alacrity'){
      const name=fixture.skin?'alacrity-skin':'alacrity';
      const renderedX=Number(first.split(',').find(entry=>entry.split(':')[1]===name).split(':')[2]);
      const castX=fixture.effects.find(effect=>effect.unitId===name).x/100;
      assert.ok(Math.abs(renderedX-(castX+1.28))<.2,'effect follows current ally attachment');
      assert.ok(Math.abs(renderedX-castX)>.9,'effect leaves previous cast point');
    }
    if(fixture.scenario==='balls-skin'||fixture.scenario==='forge-skin'){
      await until('document.querySelector(".hero-shortcuts button:nth-child(2)")');
      await evaluate('document.querySelector(".hero-shortcuts button:nth-child(2)").click()');
      await until('document.querySelector(".unit-marker[data-unit-id=ally900]")?.classList.contains("selected")');
      const shot=await cmd('Page.captureScreenshot',{format:'png'});
      await writeFile('docs/evidence/map-17.2.6/invoker-'+fixture.scenario+'-ui.png',Buffer.from(shot.data,'base64'));
    }
    const before=await evaluate(`(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const t=run.structures.find(t=>t.id===900);return {matchId:run.matchId,paused:run.clock.paused,mana:t.mana,invoker:t.invoker,ghost:t.ghostWalk??null,emp:t.emp??null,meteor:t.meteor??null,walls:run.iceWalls??{},summons:run.summons??[],effects:run.battleAnimations??[]};})()`);
    assert.equal(before.matchId,fixture.matchId);assert.ok(before.paused);assert.equal(before.mana,fixture.mana);
    for(const key of ['invoker','ghost','emp','meteor','walls','summons','effects'])assert.deepEqual(before[key],fixture[key]);
    if(fixture.kind!=='balls'){
      await until('document.querySelector("#pause")?.disabled === false && document.querySelector("#pause").textContent.includes("继续")');await evaluate('document.querySelector("#pause").click()');
      await until(`!(${visible})`);await evaluate('document.querySelector("#pause").click()');
      await until('(async()=>{const {createM3SaveStore}=await import("/src/game/m2/save.ts");return (await createM3SaveStore(()=>true,()=>true).read()).run.clock.paused;})()');
    }
    assert.deepEqual(errors,[]);rows.push({fixture,before,first,second});
    await mkdir('docs/evidence/map-17.2.6',{recursive:true});
    await writeFile(process.env.V17_INVOKER_RESTORE_EVIDENCE??'docs/evidence/map-17.2.6/invoker-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===scenarios.length?'PASS':'IN_PROGRESS',normalAcquisitionAcceptance:false},null,2)+'\n');
  }
  console.log(JSON.stringify({result:'PASS',scenarios:rows.length,controlledHero:true}));
}finally{await browser.stop(ws);await server.close();}
