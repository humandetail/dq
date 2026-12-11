import assert from "node:assert/strict";
import { mkdir, writeFile } from "node:fs/promises";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const server = await createServer({ server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const base = server.resolvedUrls.local[0].replace(/\/$/, "");
const browser = createChrome({ prefix: "td3-v17-invoker-sequence-" });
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
try {
  await cmd('Runtime.enable');await cmd('Page.enable');const rows=[];
  for(const skin of [false,true]){
    await loadPage('Page.navigate',{url:base+'/src/game/m2/save.ts'});await until('document.readyState === "complete" && location.pathname.endsWith("save.ts")');
    const fixture=await evaluate(`(async()=>{
      const skin=${skin};
      const {newMatch,enqueue,drain}=await import('/src/game/m2/match.ts');const {newHero}=await import('/src/game/m2/hero.ts');
      const {map}=await import('/src/game/m2/map.ts');const {movementStepUs}=await import('/src/game/m2/movement.ts');
      const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {emptySeasons}=await import('/src/game/m2/seasons.ts');
      const run=newMatch('invoker-sequence-'+skin,47,emptySeasons());
      const advance=time=>{run.clock.targetUs=time;while(drain(run,10000)==='pending'){}};
      const issue=(id,action)=>{enqueue(run,{id,matchId:run.matchId,action});advance(run.queue.nowUs+1);if(!run.commandResults[id]?.ok)throw Error(id+JSON.stringify(run.commandResults[id]));};
      issue('pack',{type:'use-item',itemId:run.inventory.find(i=>i.itemId==='i004').id});issue('opening',{type:'choose-opening',card:run.openingCandidates[0]});run.queue.pending=[];
      const hero=newHero('H068');hero.level=20;hero.points=20;hero.natural={STR:100,AGI:100,INT:400};hero.ranks={A285:1,A286:1,A287:1,A288:1};
      const tower={x:map.worker.x+160,y:map.worker.y,id:900,templateId:'H068',radius:72,population:20,qualification:null,pending:null,hero};run.structures=[tower];run.nextId=2000;
      if(skin)issue('skin',{type:'choose-skin',towerId:900,choice:'S802'});
      for(let i=0;i<3;i++)issue('ice'+i,{type:'cast-hero',towerId:900,skillId:'A285'});issue('invoke',{type:'cast-hero',towerId:900,skillId:'A288'});advance(run.queue.nowUs+100001);
      run.enemies=[{x:tower.x+300,y:tower.y,id:950,unitId:'m001',layer:'ground',hp:100000000,maxHp:100000000,mana:0,armor:10000,points:1,speed:0,radius:2,initialOverlaps:[],abilities:[],wave:1,previousWaypoint:null,waypoint:map.entryWaypoint}];
      const {scheduleEvent}=await import('/src/game/event-queue.ts');scheduleEvent(run.queue,movementStepUs,{type:'movement'},movementStepUs);
      run.clock.paused=true;run.clock.speed=4;run.clock.targetUs=run.queue.nowUs;
      const store=createM3SaveStore(()=>true,()=>true);await store.withWriter(s=>s.checkpoint?s.restart(s.checkpoint,{score:0,claims:[],seasons:run.seasons},run):s.commit(undefined,{score:0,claims:[],seasons:run.seasons},run,{source:'none'}));
      return {skin,matchId:run.matchId,controlledHero:true,normalAcquisitionAcceptance:false};
    })()`);
    const read="(async()=>{const {createM3SaveStore}=await import('/src/game/m2/save.ts');const {run}=await createM3SaveStore(()=>true,()=>true).read();const tower=run?.structures.find(t=>t.id===900);return {matchId:run?.matchId,paused:run?.clock.paused,invoker:tower?.invoker,cooldowns:tower?.heroSpellReady,alacrity:tower?.alacrity,otherSlotColdSnap:!!run?.enemies[0]?.coldSnap};})()";
    const select=async()=>{await until('document.querySelector(".hero-shortcuts button:nth-child(2)")');await evaluate('document.querySelector(".hero-shortcuts button:nth-child(2)").click()');await until('document.querySelector(".unit-marker[data-unit-id=ally900]")?.classList.contains("selected")');};
    const openSequence=async()=>{
      const visible=await evaluate('(()=>{const b=Array.from(document.querySelectorAll(".unit-info button")).find(b=>b.textContent==="序列施法");return b.getBoundingClientRect().height>0;})()');
      if(!visible){
        await evaluate('document.querySelector("#touch-tools-menu").click()');
        await evaluate('Array.from(document.querySelectorAll("#extra-touch-tools button")).find(b=>b.textContent==="属性").click()');
      }
      await until('Array.from(document.querySelectorAll(".unit-info button")).find(b=>b.textContent==="序列施法")?.getBoundingClientRect().height>0');
      await evaluate('Array.from(document.querySelectorAll(".unit-info button")).find(b=>b.textContent==="序列施法").click()');
      await until('Boolean(document.querySelector("#invoker-sequence input")?.offsetParent)');
    };
    await loadPage('Page.navigate',{url:base+'/m2.html'});await until('document.querySelector("#field")?.dataset.ready === "true"');await select();await openSequence();
    await evaluate('(()=>{const input=document.querySelector("#invoker-sequence input");input.value="97";input.dispatchEvent(new Event("input",{bubbles:true}));input.form.requestSubmit();})()');
    await until('document.querySelector("#pause")?.disabled===false');await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{const value=await ${read};return value.invoker?.sequence==='97'&&value.invoker.sequenceIndex===0;})()`);
    await evaluate('document.querySelector("#pause").click()');await until(`(async()=>{return (await ${read}).paused;})()`);
    const configured=await evaluate(read);assert.ok(configured.paused);console.log(JSON.stringify({skin,stage:"configured",state:configured}));
    const origin=await evaluate('performance.timeOrigin');await loadPage('Page.reload');await until(`performance.timeOrigin>${origin}`);await until('document.querySelector("#field")?.dataset.ready === "true"');
    await select();await openSequence();assert.equal(await evaluate('document.querySelector("#invoker-sequence input").value'),'97');
    const screenshot=await cmd('Page.captureScreenshot',{format:'png'});await writeFile('docs/evidence/map-17.2.6/invoker-sequence-'+(skin?'skin':'normal')+'-ui.png',Buffer.from(screenshot.data,'base64'));
    await evaluate('document.querySelector("#invoker-sequence form").requestSubmit()');
    await until('document.querySelector("#pause")?.disabled===false');await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{const value=await ${read};return value.alacrity?.sourceId===900&&value.invoker.sequenceIndex===0&&value.invoker.slots.includes('A300')&&value.invoker.slots.includes('A298');})()`);
    await evaluate('document.querySelector("#pause").click()');await until(`(async()=>{return (await ${read}).paused;})()`);
    const running=await evaluate(read);console.log(JSON.stringify({skin,stage:'running',state:running}));assert.equal(running.otherSlotColdSnap,false);assert.equal(running.invoker.preparing,undefined);assert.ok(running.cooldowns.A300&&running.cooldowns.A298);
    const secondOrigin=await evaluate('performance.timeOrigin');await loadPage('Page.reload');await until(`performance.timeOrigin>${secondOrigin}`);await until('document.querySelector("#field")?.dataset.ready === "true"');
    const restored=await evaluate(read);console.log(JSON.stringify({skin,stage:'restored'}));assert.deepEqual(restored,running);
    await select();await openSequence();await evaluate('Array.from(document.querySelectorAll("#invoker-sequence button")).find(b=>b.textContent==="停止序列").click()');
    await until('document.querySelector("#pause")?.disabled===false');await evaluate('document.querySelector("#pause").click()');
    await until(`(async()=>{return (await ${read}).invoker.sequence===undefined;})()`);
    await evaluate('document.querySelector("#pause").click()');await until(`(async()=>{return (await ${read}).paused;})()`);const stopped=await evaluate(read);
    assert.deepEqual(stopped.invoker.slots,running.invoker.slots);assert.deepEqual(stopped.cooldowns,running.cooldowns);assert.equal(stopped.invoker.sequenceIndex,undefined);
    assert.deepEqual(errors,[]);rows.push({fixture,configured,running,restored,stopped});
    await writeFile('docs/evidence/map-17.2.6/invoker-sequence-restore-browser.json',JSON.stringify({rows,errors,result:rows.length===2?'PASS':'IN_PROGRESS',normalAcquisitionAcceptance:false},null,2)+'\n');
  }
  console.log(JSON.stringify({result:'PASS',scenarios:2}));
}finally{await browser.stop(ws);await server.close();}
