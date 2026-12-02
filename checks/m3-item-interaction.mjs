import assert from 'node:assert/strict';
import {mkdir,writeFile} from 'node:fs/promises';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const server=process.env.M2_ORIGIN?undefined:await createServer({server:{host:'127.0.0.1',port:0,watch:null}});await server?.listen();
const base=(process.env.M2_ORIGIN??server.resolvedUrls.local[0]).replace(/\/$/,'');
const browser=createChrome({prefix:'td3-item-interaction-'}),ws=new WebSocket(await browser.launch());
await new Promise(r=>ws.addEventListener('open',r,{once:true}));
let serial=0;const pending=new Map(),errors=[];
ws.addEventListener('message',e=>{const d=JSON.parse(e.data);if(d.method==='Runtime.exceptionThrown')errors.push(d.params.exceptionDetails.text);const p=pending.get(d.id);if(p){pending.delete(d.id);d.error?p.reject(Error(d.error.message)):p.resolve(d.result);}});
function send(method,params={},sessionId){return new Promise((resolve,reject)=>{const id=++serial;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params,sessionId}));});}
const {targetId}=await send('Target.createTarget',{url:'about:blank'}),{sessionId}=await send('Target.attachToTarget',{targetId,flatten:true});
const cmd=(method,params={})=>send(method,params,sessionId);
async function evaluate(expression){const r=await cmd('Runtime.evaluate',{expression,awaitPromise:true,returnByValue:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value;}
async function until(expression,timeout=15000){const start=Date.now();while(Date.now()-start<timeout){if(await evaluate(expression))return;await new Promise(r=>setTimeout(r,100));}throw Error('timeout '+expression);}
const runExpression=`(await (await import('/src/game/m2/save.ts')).createM3SaveStore(()=>true,()=>true).read()).run`;
const run=()=>evaluate(`(async()=>${runExpression})()`);
async function click(point,button='left'){await cmd('Input.dispatchMouseEvent',{type:'mousePressed',...point,button,clickCount:1});await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',...point,button,clickCount:1});}
async function center(selector){return evaluate(`(()=>{const r=document.querySelector(${JSON.stringify(selector)}).getBoundingClientRect();return{x:r.left+r.width/2,y:r.top+r.height/2}})()`);}
async function project(point,height=0){return evaluate(`(()=>{const f=document.querySelector('#field'),r=f.getBoundingClientRect(),m=f.dataset.cameraProjection.split(',').map(Number),x=${point.x}/100,z=${point.y}/100,y=${height},w=m[3]*x+m[7]*y+m[11]*z+m[15];return{x:r.left+(1+(m[0]*x+m[4]*y+m[8]*z+m[12])/w)*r.width/2,y:r.top+(1-(m[1]*x+m[5]*y+m[9]*z+m[13])/w)*r.height/2}})()`);}
async function setup(groundItemId = 'i109'){
 await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});await until('document.readyState==="complete" && location.pathname.endsWith("save.ts")');
 await cmd('Storage.clearDataForOrigin',{origin:base,storageTypes:'indexeddb'});
 await evaluate(`(async()=>{const {newMatch}=await import('/src/game/m2/match.ts'),{newHero}=await import('/src/game/m2/hero.ts'),{createM3SaveStore}=await import('/src/game/m2/save.ts');const s=newMatch('item-click-test',42);s.openingCard='i558';s.clock.paused=true;s.inventory=[{id:901,itemId:'i006',slot:0,charges:1,point:{...s.worker}},{id:902,itemId:'${groundItemId}',slot:null,charges:0,point:{x:s.worker.x-220,y:s.worker.y}}];s.structures=[{id:900,templateId:'H021',hero:newHero('H021'),x:s.worker.x+230,y:s.worker.y,radius:72,population:20,pending:null,qualification:null}];s.books=[{id:903,bookId:'i127',slot:1,charges:2}];s.population=20;s.nextId=1000;await createM3SaveStore(()=>true,()=>true).withWriter(w=>w.commit(undefined,{score:0,claims:[]},s,{source:'none'}));})()`);
 // Vite transforms the expanded asset graph on first load; interaction deadlines below remain unchanged.
 await cmd('Page.navigate',{url:base+'/m2.html'});await until('document.querySelector("#field")?.dataset.ready==="true" && document.querySelector("#field").dataset.groundItemModels==="902" && document.querySelector("[data-item-id=i006]")',60000);
 await evaluate(`(()=>{if(!document.querySelector('.command-backdrop').hidden)document.querySelector('.command-window>nav button:last-child').click();document.querySelector('.hero-shortcuts button:first-child').dispatchEvent(new MouseEvent('dblclick',{bubbles:true}));for(let i=0;i<8;i++)document.querySelector('#zoom-in').click()})()`);
 await until('document.querySelector("#field").dataset.cameraZoom==="4"');
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
}
async function capture(name){const {data}=await cmd('Page.captureScreenshot',{format:'png'});await writeFile('/tmp/td3-item-interaction/'+name+'.png',Buffer.from(data,'base64'));}
const results=[];
try{
 await mkdir('/tmp/td3-item-interaction',{recursive:true});await cmd('Runtime.enable');await cmd('Emulation.setDeviceMetricsOverride',{width:1366,height:1000,deviceScaleFactor:1,mobile:false});


 // A transfer must cancel an existing use target as well as work from idle.
 for(const aimingFirst of [false,true]){
   await setup();
   const bookHero=(await run()).structures[0];
   if(aimingFirst)await click(await center('.six-slots button:nth-child(2)'));
   await click(await center('.six-slots button:nth-child(2)'),'right');
   await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
   await click(await project(bookHero,1));
   await evaluate('document.querySelector("#pause").click()');
   let bookTransferred=false;
   try{await until(`(async()=>(${runExpression}).inventory.some(item=>item.id===903&&item.towerId===900))()`,3500);bookTransferred=true;}catch{}
   const bookAfter=await run();
   const bookTransfer={name:aimingFirst?'right-click book cancels pending use and transfers':'right-click experience book then tower model',pass:bookTransferred,
     book:bookAfter.books?.find(book=>book.id===903),item:bookAfter.inventory.find(item=>item.id===903),xp:bookAfter.structures[0].hero.xp};
   console.log(JSON.stringify(bookTransfer));
   await capture(aimingFirst?'experience-book-cancel-use':'experience-book-transfer');
   assert.ok(bookTransferred,'Right-click must transfer the experience book, without consuming it');
   assert.equal(bookTransfer.item.charges,2);
   assert.equal(bookTransfer.xp,bookHero.hero.xp);
   results.push(bookTransfer);
   if(!aimingFirst){
     await evaluate('globalThis.__itemBeforeReload=true');
     await cmd('Page.reload');
     await until('!globalThis.__itemBeforeReload && document.querySelector("#field")?.dataset.ready==="true" && document.querySelector("#field").dataset.simulationReady==="true"',60000);
     const resumed=await run();
     const resumedBook=resumed.inventory.find(item=>item.id===903);
     assert.equal(resumed.matchId,bookAfter.matchId);
     assert.equal(resumedBook.towerId,900);
     assert.equal(resumedBook.charges,2);
     assert.equal(resumed.structures[0].hero.xp,0);
     results.push({name:'tower-held experience book survives browser reload',pass:true});
   }
 }

 await setup();
 const bookState=await run();
 const bookDropPoint={x:bookState.worker.x-160,y:bookState.worker.y-130};
 await click(await center('.six-slots button:nth-child(2)'),'right');
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 await click(await project(bookDropPoint));
 await evaluate('document.querySelector("#pause").click()');
 await until(`(async()=>(${runExpression}).inventory.some(item=>item.id===903&&item.slot===null))()`);
 const droppedBook=(await run()).inventory.find(item=>item.id===903);
 assert.equal(droppedBook.itemId,'i127');
 assert.equal(droppedBook.charges,2);
 assert.ok(Math.hypot(droppedBook.point.x-bookDropPoint.x,droppedBook.point.y-bookDropPoint.y)<10);
 await until('document.querySelector("#field").dataset.groundItemModels.split(",").includes("903")');
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 await capture('experience-book-dropped');
 await click(await project(droppedBook.point,.18),'right');
 await until(`(async()=>(${runExpression}).books.some(book=>book.id===903&&book.charges===2))()`);
 const recoveredBook=(await run()).books.find(book=>book.id===903);
 assert.equal(recoveredBook.bookId,'i127');
 assert.equal((await run()).structures[0].hero.xp,0);
 results.push({name:'experience book drops and picks up with identity and charges preserved',pass:true});
 await click(await center(`.six-slots button:nth-child(${recoveredBook.slot+1})`));
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 await click(await project(bookState.structures[0],1));
 await until(`(async()=>{const state=${runExpression};return state.books.some(book=>book.id===903&&book.charges===1)&&state.structures[0].hero.xp>0})()`);
 const usedBook=(await run()).books.find(book=>book.id===903);
 results.push({name:'explicit left-click experience book use consumes exactly one charge',pass:true,charges:usedBook.charges});
 await capture('experience-book-used');
 await setup();
 const initial=await run(),ground=initial.inventory.find(i=>i.id===902),body=await project(ground.point,.18),label=await center('[data-ground-id="902"]');
 await capture('ground-before');
 console.log({body,label,distance:Math.hypot(body.x-label.x,body.y-label.y)});
 assert.ok(Math.hypot(body.x-label.x,body.y-label.y)>30,'The model-body click must be outside the old name/anchor hit area');
 await click(body,'right');await evaluate('document.querySelector("#pause").click()');
 let picked=false;try{await until(`(async()=>(${runExpression}).inventory.find(i=>i.id===902)?.slot!==null)()`,3500);picked=true;}catch{}
 results.push({name:'desktop ground model right-click pickup',pass:picked});await capture('ground-after');
 if(!picked){await click(await center('[data-ground-id="902"]'),'right');await until(`(async()=>(${runExpression}).inventory.find(i=>i.id===902)?.slot!==null)()`);console.log('CONTROL: label right-click picks up the same item');}

 // The second object uses a different visual size, with a rotated overhead camera.
 await setup('i411');
 await evaluate("document.querySelector('#view-top').click();document.querySelector('#rotate-left').click();document.querySelector('.hero-shortcuts button:first-child').dispatchEvent(new MouseEvent('dblclick',{bubbles:true}));for(let i=0;i<8;i++)document.querySelector('#zoom-in').click()");
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 const keyOnGround=(await run()).inventory.find(item=>item.id===902);
 await capture('key-overhead-before');
 await click(await project(keyOnGround.point,.3),'right');
 await evaluate('document.querySelector("#pause").click()');
 await until(`(async()=>(${runExpression}).inventory.some(item=>item.id===902&&item.slot!==null))()`);
 results.push({name:'size-1 key model pickup with rotated overhead camera',pass:true});

 // Use real mouse events on the model in the battlefield, not a shortcut portrait.
 await setup();
 const tower=(await run()).structures[0];
 await click(await center('[data-item-id=i006]'),'right');
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 await capture('consumable-carrying');
 await click(await project(tower,1));
 await evaluate('document.querySelector("#pause").click()');
 await until(`(async()=>(${runExpression}).inventory.some(item=>item.id===901&&item.towerId===900))()`);
 const transferred=(await run()).inventory.find(item=>item.id===901);
 assert.equal(transferred.itemId,'i006');
 assert.equal(transferred.charges,1,'Right-click transfer must preserve consumable charges');
 results.push({name:'right-click consumable then left-click tower model',pass:true,charges:transferred.charges});
 await capture('consumable-transferred');

 await setup();
 const worker=(await run()).worker;
 const destination={x:worker.x-160,y:worker.y-130};
 await click(await center('[data-item-id=i006]'),'right');
 await evaluate('new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))');
 await click(await project(destination));
 await evaluate('document.querySelector("#pause").click()');
 await until(`(async()=>(${runExpression}).inventory.some(item=>item.id===901&&item.slot===null))()`);
 const dropped=(await run()).inventory.find(item=>item.id===901);
 assert.equal(dropped.itemId,'i006');
 assert.equal(dropped.charges,1,'Right-click drop must preserve consumable charges');
 assert.ok(Math.hypot(dropped.point.x-destination.x,dropped.point.y-destination.y)<10,JSON.stringify({dropped:dropped.point,destination}));
 results.push({name:'right-click consumable then left-click empty ground',pass:true,charges:dropped.charges});
 await capture('consumable-dropped');
 console.log(JSON.stringify({results,errors},null,2));await writeFile('/tmp/td3-item-interaction/results.json',JSON.stringify({results,errors},null,2));
 assert.ok(results.every(r=>r.pass),'Ground model hit and requested inventory interactions must work');assert.deepEqual(errors,[]);
}catch(error){
 console.log(await evaluate(`({field:{...document.querySelector('#field')?.dataset},loading:document.querySelector('#loading-screen')?.textContent,save:document.querySelector('#save')?.textContent,feedback:document.querySelector('#feedback')?.textContent,errors:${JSON.stringify(errors)}})`));
 await capture('failure');
 throw error;
}finally{await browser.stop(ws);await server?.close();}
