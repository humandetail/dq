import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { newMatch, enqueue, drain, combatAttributes, attackRange, eventInProgress } from '../src/game/m2/match.ts';
import { map } from '../src/game/m2/map.ts';
import { effectiveMoveSpeed, movementRate, movementStepUs } from '../src/game/m2/movement.ts';
import { weapons, physicalDamage } from '../src/game/m2/combat.ts';

function advance(state,time){state.clock.targetUs=time;while(drain(state,10000)==='pending'){}}
function issue(state,action){const id='invoker-'+state.queue.nowUs;enqueue(state,{id,matchId:state.matchId,action});advance(state,state.queue.nowUs+1);assert.equal(state.commandResults[id].ok,true,JSON.stringify(state.commandResults[id]));}
function fixture(){
  const state=newMatch('invoker',47);state.queue.pending=[];state.inventory=[];
  const hero=newHero('H068');hero.level=20;hero.points=30;hero.natural={STR:100,AGI:100,INT:100};
  const tower={...map.worker,id:900,templateId:'H068',radius:72,population:20,qualification:null,pending:null,hero};
  state.structures=[tower];state.nextId=2000;
  return {state,tower};
}
function cast(state,skillId,point){issue(state,{type:'cast-hero',towerId:900,skillId,...(point?{point}:{})});const event=state.queue.pending.find(e=>e.payload.type==='hero-spell');if(event)advance(state,event.dueUs);}
function prepare(){const f=fixture();f.tower.hero.ranks={A285:1,A286:1,A287:1,A288:1};return f;}

test('Invoker learns all seven ranks of each element and permanently gains its own20 attribute per rank',()=>{
  const {state,tower}=fixture();
  for(const skillId of ['A285','A286','A287'])for(let rank=1;rank<=7;rank++)issue(state,{type:'learn-skill',towerId:900,skillId});
  assert.deepEqual(tower.hero.natural,{STR:240,AGI:240,INT:240});
  assert.deepEqual(tower.hero.ranks,{A285:7,A286:7,A287:7});
});

test('Element positions rotate independently, a full same-element trio keeps its cursor, and selectors do not roll cast equipment',()=>{
  const {state,tower}=prepare();state.inventory=[{id:901,itemId:'i134',slot:0,towerId:900,charges:1}];
  const random=state.randomState;
  for(let i=0;i<3;i++)cast(state,'A285');
  assert.deepEqual(combatAttributes(state,tower),{STR:145,AGI:145,INT:295}); // Equipped i134 contributes150 INT.
  assert.equal(tower.invoker.nextBall,0);cast(state,'A285');assert.equal(tower.invoker.nextBall,0);
  cast(state,'A286');cast(state,'A287');
  assert.deepEqual(tower.invoker.balls,['A286','A287','A285']);
  assert.deepEqual(combatAttributes(state,tower),{STR:115,AGI:115,INT:265});
  assert.equal(state.randomState,random);
  const restored=structuredClone(state);cast(restored,'A287');
  assert.deepEqual(restored.structures[0].invoker.balls,['A286','A287','A287']);
});

test('All ten source element proportions invoke their exact skill and the saved delayed reduction reads current levels',()=>{
  const rows=[['EEE','A292'],['EEW','A293'],['EEQ','A294'],['QQQ','A295'],['QQW','A296'],['QQE','A297'],['WWE','A298'],['WWQ','A299'],['WWW','A300'],['QWE','A301']];
  for(const [letters,skill]of rows){
    const {state,tower}=prepare();for(const letter of letters)cast(state,{Q:'A285',W:'A286',E:'A287'}[letter]);
    cast(state,'A288');const start=state.queue.nowUs;
    assert.deepEqual(tower.invoker.slots,[skill]);assert.equal(tower.hero.ranks[skill],1);
    assert.equal(tower.heroSpellReady.A288,start+4000000);
    advance(state,start+50000);const restored=structuredClone(state);restored.structures[0].hero.ranks.A285=7;
    advance(restored,start+100000);
    assert.equal(restored.structures[0].heroSpellReady.A288,start+3100000);
  }
});

test('Invoke alternates its two slots, refuses a duplicate in the other slot, and retains cooldowns of removed skills',()=>{
  const {state,tower}=prepare();
  const invoke=balls=>{advance(state,Math.max(state.queue.nowUs,tower.heroSpellReady?.A288??0));for(const ball of balls)cast(state,ball);cast(state,'A288');advance(state,state.queue.nowUs+100000);};
  invoke(['A287','A287','A287']);tower.heroSpellReady.A292=90000000;
  invoke(['A285','A285','A285']);assert.deepEqual(tower.invoker.slots,['A292','A295']);
  invoke(['A285','A285','A285']);assert.deepEqual(tower.invoker.slots,['A292','A295']);assert.equal(tower.invoker.nextSlot,0);
  invoke(['A286','A286','A286']);assert.deepEqual(tower.invoker.slots,['A300','A295']);
  assert.equal(tower.hero.ranks.A292,undefined);assert.equal(tower.heroSpellReady.A292,90000000);
  invoke(['A287','A287','A287']);assert.deepEqual(tower.invoker.slots,['A300','A292']);assert.equal(tower.heroSpellReady.A292,90000000);
});

test('Wex affects real weapon timing and Exort contributes80 flat damage per ball to the actual shot',()=>{
  const shoot=balls=>{
    const {state,tower}=prepare();for(const skill of balls)cast(state,skill);
    state.enemies=[{...map.worker,id:950,x:tower.x+200,y:tower.y,unitId:'m001',layer:'ground',hp:1e8,maxHp:1e8,mana:0,armor:0,points:1,speed:0,radius:32,initialOverlaps:[],abilities:[],wave:1,previousWaypoint:null,waypoint:map.entryWaypoint}];
    scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs);
    const rate=tower.attack.timing.rawRate;
    const fire=state.queue.pending.find(e=>e.payload.type==='weapon-fire');advance(state,fire.dueUs);
    const shot=state.queue.pending.find(e=>e.payload.type==='weapon-impact').payload.shot;
    return {rate,raw:shot.raw};
  };
  const base=shoot([]),wex=shoot(['A286','A286','A286']),exort=shoot(['A287','A287','A287']);
  assert.ok(Math.abs(wex.rate-base.rate-.6)<1e-10);
  assert.ok(Math.abs(exort.raw-base.raw-240)<1e-10);
});

function strikeEnemy(tower,id,point,unitId='m001',abilities=[]){return {...point,id,unitId,layer:'ground',hp:1e8,maxHp:1e8,mana:0,armor:10000,points:1,speed:0,radius:2,initialOverlaps:[],abilities,wave:1,previousWaypoint:null,waypoint:map.entryWaypoint};}

test('Sun Strike uses its .7s delay, closed400 circle and cast-time intelligence/fire snapshot, with divine immunity rules',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A292=1;tower.autoModes={A292:false};
  const point={x:tower.x+300,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,{x:point.x+400,y:point.y}),strikeEnemy(tower,951,{x:point.x+400.01,y:point.y}),strikeEnemy(tower,952,point,'m001',['Amim'])];
  cast(state,'A292',point);const start=state.queue.nowUs;
  assert.equal(tower.heroSpellReady.A292,start+10000000);
  advance(state,start+699999);assert.equal(state.recentHits,undefined);
  tower.hero.natural.INT=1000;tower.hero.ranks.A287=7;tower.hero.natural.AGI=200;
  const restored=structuredClone(state);advance(restored,start+700000);
  assert.equal(restored.recentHits.length,2);assert.equal(restored.enemies[1].hp,1e8);
  for(const hit of restored.recentHits)assert.ok(Math.abs(hit.amount-380*1.1*1.05*1.1)<1e-8);
});

test('Sun Strike distance steps use current caster distance and cap at300 percent on a large battlefield',()=>{
  const cases=[[0,0,1],[999.99,0,1],[1000,0,1.5],[1999.99,0,1.5],[2000,0,2],
    [1800,2400,2.5],[2400,3200,3],[3000,4000,3]];
  const point={x:map.bounds.maxX-32,y:map.bounds.maxY-32};
  for(const [dx,dy,factor] of cases.filter(([dx,dy])=>dx<map.bounds.maxX-map.bounds.minX-64&&dy<map.bounds.maxY-map.bounds.minY-64)){
    const {state,tower}=prepare();tower.hero.ranks.A292=1;tower.autoModes={A292:false};
    tower.x=point.x;tower.y=point.y;
    state.enemies=[strikeEnemy(tower,950,point)];
    cast(state,'A292',point);const start=state.queue.nowUs;
    tower.x=point.x-dx;tower.y=point.y-dy;
    advance(state,start+700000);
    assert.ok(Math.abs(state.recentHits[0].amount-380*factor*1.05*1.05*1.1)<1e-8,JSON.stringify({dx,dy,factor}));
  }
});

test('Sun Strike Scepter adds separate snapshots at each owned boss and gold monster, preserving overlapping bursts',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A292=1;tower.autoModes={A292:false};
  state.inventory=[{id:2001,itemId:'i310',slot:0,towerId:900,charges:0}];
  const near={x:tower.x+50,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,near,'m010',['N534']),strikeEnemy(tower,951,{x:near.x+20,y:near.y},'m010',['N534']),strikeEnemy(tower,952,tower),strikeEnemy(tower,953,{x:tower.x+1000,y:tower.y},'m999')];
  cast(state,'A292',{x:tower.x,y:tower.y});const start=state.queue.nowUs;
  const strikes=state.queue.pending.filter(e=>e.payload.type==='sun-strike');
  assert.equal(strikes.length,4);assert.deepEqual(strikes.map(e=>e.payload.point),[{x:tower.x,y:tower.y},near,{x:near.x+20,y:near.y},{x:tower.x+1000,y:tower.y}]);
  advance(state,start+700000);
  for(const id of [950,951,952])assert.equal(state.recentHits.filter(h=>h.targetId===id).length,3);
});

function alacrity(state,targetId){issue(state,{type:'cast-hero',towerId:900,skillId:'A298',targetId});advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);}

test('Alacrity snapshots elemental ranks for nine seconds, survives source recycling and restores its expiry',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A298=1;tower.hero.ranks.A287=2;tower.hero.ranks.A286=3;
  const ally={...tower,id:901,hero:structuredClone(tower.hero)};state.structures.push(ally);
  alacrity(state,901);const start=state.queue.nowUs;
  assert.deepEqual(ally.alacrity,{sourceId:900,untilUs:start+9000000,attack:300,speed:.8});
  tower.hero.ranks.A287=7;tower.hero.ranks.A286=7;
  issue(state,{type:'recycle-tower',towerId:900});
  const restored=structuredClone(state);advance(restored,start+8999999);
  assert.equal(restored.structures[0].alacrity.attack,300);
  advance(restored,start+9000000);assert.equal(restored.structures[0].alacrity,undefined);
});

test('Alacrity retargeting removes this caster contribution, while an older expiry cannot clear a newer caster buff',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A298=1;
  const ally={...tower,id:901,hero:structuredClone(tower.hero)};state.structures.push(ally);
  alacrity(state,901);
  advance(state,state.queue.nowUs+1000000);
  tower.heroSpellReady.A298=state.queue.nowUs;alacrity(state,900);
  assert.equal(ally.alacrity,undefined);assert.ok(tower.alacrity);
  const priorSelfExpiry=tower.alacrity.untilUs;
  // A second legitimate source has a stronger learned fire rank.
  ally.hero.ranks.A287=4;ally.heroSpellReady={};
  issue(state,{type:'cast-hero',towerId:901,skillId:'A298',targetId:900});
  advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);
  assert.equal(tower.alacrity.sourceId,901);assert.equal(tower.alacrity.attack,500);
  const restored=structuredClone(state);advance(restored,priorSelfExpiry);
  assert.equal(restored.structures[0].alacrity.sourceId,901);
});

test('Alacrity adds its fixed attack and haste to the actual allied weapon, without multiplying them into an elemental rank',()=>{
  const shoot=enabled=>{
    const {state,tower}=prepare();tower.hero.ranks.A298=1;tower.hero.ranks.A287=2;tower.hero.ranks.A286=3;tower.autoModes={A298:false};
    if(enabled){alacrity(state,900);advance(state,state.queue.nowUs+100001);}
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];
    scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs);
    const rate=tower.attack.timing.rawRate;
    advance(state,state.queue.pending.find(e=>e.payload.type==='weapon-fire').dueUs);
    const raw=state.queue.pending.find(e=>e.payload.type==='weapon-impact').payload.shot.raw;
    return {rate,raw};
  };
  const base=shoot(false),buffed=shoot(true);
  assert.ok(Math.abs(buffed.rate-base.rate-.8)<1e-10);assert.equal(buffed.raw-base.raw,300);
});

test('Ghost Walk uses its cast-time ice duration/500 aura and Scepter duration, excluding magic-immune enemies',()=>{
  for(const scepter of [false,true]){
    const {state,tower}=prepare();tower.hero.ranks.A296=1;tower.hero.ranks.A285=2;
    if(scepter)state.inventory=[{id:2001,itemId:'i310',slot:0,towerId:900,charges:0}];
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+500,y:tower.y}),strikeEnemy(tower,951,{x:tower.x+500.01,y:tower.y}),strikeEnemy(tower,952,tower,'m001',['Amim'])];
    for(const enemy of state.enemies)enemy.speed=300;
    cast(state,'A296');const start=state.queue.nowUs;
    assert.equal(tower.ghostWalk.untilUs,start+(scepter?9000000:7000000));
    assert.ok(Math.abs(effectiveMoveSpeed(state.enemies[0])-252)<1e-8);
    assert.equal(effectiveMoveSpeed(state.enemies[1]),300);assert.equal(effectiveMoveSpeed(state.enemies[2]),300);
    tower.hero.ranks.A285=7;
    const restored=structuredClone(state);advance(restored,tower.ghostWalk.untilUs);
    assert.equal(restored.structures[0].ghostWalk,undefined);assert.equal(effectiveMoveSpeed(restored.enemies[0]),300);
  }
});

test('Ghost Walk amplifies the real cast-equipment magic packet by current Wex level while leaving divine Sun Strike unchanged',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A296=1;tower.hero.ranks.A292=1;tower.autoModes={A292:false,A296:false};
  state.inventory=[{id:901,itemId:'i134',slot:0,towerId:900,charges:1}];
  cast(state,'A296');advance(state,state.queue.nowUs+100001);tower.hero.ranks.A286=7;
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y})];state.randomState=1;
  const base=structuredClone(state);delete base.structures[0].ghostWalk;
  cast(base,'A288');cast(state,'A288');
  assert.equal(base.recentHits.length,1);assert.equal(state.recentHits.length,1);
  assert.ok(Math.abs(state.recentHits[0].amount/base.recentHits[0].amount-1.27)<1e-10);
  const strike=enabled=>{const f=prepare();f.tower.hero.ranks.A292=1;f.tower.autoModes={A292:false};if(enabled)f.tower.ghostWalk={untilUs:10000000,iceRank:1};f.state.enemies=[strikeEnemy(f.tower,950,f.tower)];cast(f.state,'A292',{x:f.tower.x,y:f.tower.y});advance(f.state,f.state.queue.nowUs+700000);return f.state.recentHits[0].amount;};
  assert.equal(strike(true),strike(false));
});

test('Ghost Walk leaves the exact closed500 boundary between movement frames using the shared continuous aura path',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A296=1;tower.autoModes={A296:false};
  const walker=strikeEnemy(tower,950,{x:tower.x+498,y:tower.y});walker.speed=100;walker.path=[{x:tower.x+800,y:tower.y}];state.enemies=[walker];
  cast(state,'A296');const start=state.queue.nowUs;
  state.movementAnchorUs=start+movementStepUs;scheduleEvent(state.queue,movementStepUs,{type:'movement'},movementStepUs);
  advance(state,start+22988);assert.ok(walker.ghostWalkSlow);assert.ok(Math.abs(walker.routeSpan.rate-87)<1e-10);
  const restored=structuredClone(state);advance(restored,start+22989);
  assert.equal(restored.enemies[0].ghostWalkSlow,undefined);assert.equal(restored.enemies[0].routeSpan.rate,100);
});

function coldSnap(state,targetId,towerId=900){issue(state,{type:'cast-hero',towerId,skillId:'A295',targetId});advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);}
function hit(state,tower,targetId,raw=1){const target=state.enemies.find(e=>e.id===targetId);scheduleEvent(state.queue,1,{type:'weapon-impact',travelUs:0,shot:{towerId:tower.id,targetId,sourceTemplate:tower.templateId,weapon:{...weapons[tower.templateId][0],kind:'normal',homing:false},raw,point:{x:tower.x,y:tower.y},destination:{x:target.x,y:target.y}}});advance(state,state.queue.nowUs+1);}

test('Cold Snap marks its closed ice-scaled area, deals the1300+500Q divine packet, and preserves native fast-stun travel across restore',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A295=1;tower.hero.ranks.A285=2;tower.autoModes={A295:false};
  const center={x:tower.x+300,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,center),strikeEnemy(tower,951,{x:center.x+260,y:center.y}),strikeEnemy(tower,952,{x:center.x+260.01,y:center.y}),strikeEnemy(tower,953,center,'m001',['Amim'])];
  coldSnap(state,950);const start=state.queue.nowUs;
  assert.equal(state.recentHits.length,3);for(const entry of state.recentHits)assert.ok(Math.abs(entry.amount-2300*1.05*1.05*1.1)<1e-8);
  assert.equal(state.enemies[2].coldSnap,undefined);assert.equal(state.enemies[0].coldSnap.untilUs,start+5000000);
  assert.equal(state.enemies[0].stunUntilUs,undefined);
  const restored=structuredClone(state);advance(restored,start+3000);
  assert.equal(restored.enemies[0].stunUntilUs,start+503000);assert.equal(restored.enemies[3].stunUntilUs,undefined);
});

test('Cold Snap has an independent exact one-second guard per marked victim, attributes later hits to its owner and reads current ice rank',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A295=1;tower.autoModes={A295:false};
  const other={...tower,id:901,hero:newHero('H068')};state.structures.push(other);
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y}),strikeEnemy(tower,951,{x:tower.x+150,y:tower.y})];for(const enemy of state.enemies)enemy.armor=0;
  coldSnap(state,950);const start=state.queue.nowUs;assert.equal(state.recentHits.length,2);
  advance(state,start+999998);hit(state,other,950);assert.equal(state.recentHits.length,3);
  tower.hero.ranks.A285=3;hit(state,other,950);assert.equal(state.recentHits.length,5);
  const proc=state.recentHits.at(-2);assert.equal(proc.ownerId,900);assert.ok(Math.abs(proc.amount-2800*1.05*1.05*1.1)<1e-8);
  hit(state,other,951);assert.equal(state.recentHits.length,7);assert.equal(state.recentHits.at(-1).ownerId,901);
  const restored=structuredClone(state);advance(restored,start+4000000);
  assert.ok(restored.enemies.every(enemy=>enemy.coldSnap===undefined));
});

test('Cold Snap native spell shield blocks the separate stun without blocking marks or divine damage',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A295=1;tower.autoModes={A295:false};
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y},'m001',['N535'])];
  coldSnap(state,950);const start=state.queue.nowUs;
  assert.ok(state.enemies[0].coldSnap);assert.equal(state.recentHits.length,1);assert.equal(state.enemies[0].spellShieldReadyUs,undefined);
  advance(state,start+1000);assert.equal(state.enemies[0].stunUntilUs,undefined);assert.equal(state.enemies[0].spellShieldReadyUs,start+6001000);
});

test('A second Cold Snap caster cannot steal an active mark, and recasting only replaces its own target group',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A295=1;tower.autoModes={A295:false};
  const other={...tower,id:901,hero:structuredClone(tower.hero)};state.structures.push(other);
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y}),strikeEnemy(tower,951,{x:tower.x+800,y:tower.y})];
  coldSnap(state,950);const original=structuredClone(state.enemies[0].coldSnap);
  advance(state,state.queue.nowUs+100001);coldSnap(state,950,901);
  assert.deepEqual(state.enemies[0].coldSnap,original);assert.equal(state.recentHits.length,1);
  advance(state,state.queue.nowUs+100001);tower.heroSpellReady.A295=state.queue.nowUs;coldSnap(state,951);
  assert.equal(state.enemies[0].coldSnap,undefined);assert.equal(state.enemies[1].coldSnap.towerId,900);
  const restored=structuredClone(state);advance(restored,original.untilUs);
  assert.ok(restored.enemies[1].coldSnap);
});

test('Cold Snap ignores the actual Fatal Bonds q039 forwarding packet and zero weapon damage',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A295=1;tower.autoModes={A295:false};
  const warlock={...tower,id:901,templateId:'H045',hero:newHero('H045')};warlock.hero.ranks.A173=1;state.structures.push(warlock);
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y}),strikeEnemy(tower,951,{x:tower.x+400,y:tower.y})];for(const enemy of state.enemies)enemy.armor=0;
  coldSnap(state,951);const start=state.queue.nowUs;assert.equal(state.enemies[0].coldSnap,undefined);
  advance(state,start+100001);issue(state,{type:'cast-hero',towerId:901,skillId:'A173',targetId:950});advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);
  advance(state,start+1000000);const before=state.recentHits.length;hit(state,tower,950,20);
  assert.deepEqual(state.recentHits.slice(before).map(h=>h.sourceTemplate),['q039','H068']);
  assert.equal(state.enemies[1].coldSnap.readyUs,start+1000000);
  hit(state,tower,951,0);assert.equal(state.enemies[1].coldSnap.readyUs,start+1000000);
});

test('EMP explodes at the dedicated two seconds, burns the closed675 area using current Wex, damages before refund and restores mid-charge',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A300=1;tower.hero.natural.INT=400;tower.autoModes={A300:false};
  const point={x:tower.x+300,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,point),strikeEnemy(tower,951,{x:point.x+675,y:point.y}),strikeEnemy(tower,952,{x:point.x+675.01,y:point.y}),strikeEnemy(tower,953,point,'m001',['Amim'])];
  [2500,300,1000,700].forEach((mana,index)=>state.enemies[index].mana=mana);
  cast(state,'A300',point);const start=state.queue.nowUs;tower.mana=200;tower.manaLastUs=start;const regen=tower.manaRegen;
  assert.equal(tower.heroSpellReady.A300,start+13000000);
  advance(state,start+1999999);assert.equal(state.recentHits,undefined);assert.equal(tower.emp.step,19);
  tower.hero.ranks.A286=7;const restored=structuredClone(state);advance(restored,start+2000000);
  assert.equal(restored.structures[0].emp,undefined);assert.equal(restored.recentHits.length,3);
  assert.deepEqual(restored.enemies.map(e=>e.mana),[600,0,1000,0]);
  const beforeRefund=200+2*regen;
  for(const hit of restored.recentHits)assert.ok(Math.abs(hit.amount-beforeRefund*2.25*1.05*1.05*1.1)<1e-7);
  assert.ok(Math.abs(restored.structures[0].mana-beforeRefund-1450)<1e-7);
});

test('Recasting EMP detonates the previous charge immediately and leaves exactly one new timer at its new point',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A300=1;tower.autoModes={A300:false};
  const oldPoint={x:tower.x+50,y:tower.y},newPoint={x:tower.x+1000,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,oldPoint)];state.enemies[0].mana=1000;
  cast(state,'A300',oldPoint);const oldTimer=tower.emp.timerId;
  advance(state,state.queue.nowUs+500000);tower.heroSpellReady.A300=state.queue.nowUs;cast(state,'A300',newPoint);
  assert.equal(state.enemies[0].mana,300);assert.equal(state.recentHits.length,1);
  assert.equal(tower.emp.x,newPoint.x);assert.notEqual(tower.emp.timerId,oldTimer);assert.equal(tower.emp.step,0);
  assert.ok(state.queue.pending.every(e=>e.timerId!==oldTimer));assert.equal(state.queue.pending.filter(e=>e.payload.type==='emp-charge').length,1);
  advance(state,state.queue.nowUs+2000000);assert.equal(state.recentHits.length,1);assert.equal(tower.emp,undefined);
});

test('Recycling an EMP caster cancels its own charge and does not create damage or enemy mana changes afterward',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A300=1;tower.autoModes={A300:false};
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y})];state.enemies[0].mana=1000;
  cast(state,'A300',{x:tower.x,y:tower.y});issue(state,{type:'recycle-tower',towerId:900});
  assert.ok(state.queue.pending.every(e=>e.payload.type!=='emp-charge'));
  advance(state,state.queue.nowUs+3000000);assert.equal(state.recentHits,undefined);assert.equal(state.enemies[0].mana,1000);
});

test('Invoker normal automatic casting follows the two current slot positions rather than the global hero priority list',()=>{
  for(const slots of [['A300','A295'],['A295','A300']]){
    const {state,tower}=prepare();tower.hero.ranks.A300=1;tower.hero.ranks.A295=1;tower.invoker={balls:['A285','A286','A287'],nextBall:0,slots,nextSlot:0};
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];
    scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs);
    const cast=state.queue.pending.find(e=>e.payload.type==='hero-spell');assert.ok(cast);assert.equal(cast.payload.skillId,slots[0]);
  }
});

test('Meteor snapshots fire/Wex at cast, intelligence at its1.5s landing, then rolls75 per.1s with a burn every second tick',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A293=1;tower.autoModes={A293:false};
  const point={x:tower.x+300,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,point),strikeEnemy(tower,951,{x:point.x+300,y:point.y}),strikeEnemy(tower,952,{x:point.x+300.01,y:point.y}),strikeEnemy(tower,953,point,'m001',['Amim'])];
  cast(state,'A293',point);const start=state.queue.nowUs;
  tower.hero.ranks.A286=7;tower.hero.ranks.A287=7;tower.hero.natural.INT=200;
  advance(state,start+1499999);assert.equal(state.recentHits,undefined);
  advance(state,start+1500000);assert.equal(tower.meteor.damage,3400);assert.equal(tower.meteor.remaining,6);
  assert.equal(state.recentHits.length,2);for(const hit of state.recentHits)assert.ok(Math.abs(hit.amount-6800*.8*1.2*1.05*1.1)<1e-7);
  tower.hero.natural.INT=1000;
  advance(state,start+1600000);assert.equal(tower.meteor.x,point.x+75);assert.equal(state.recentHits.length,2);
  const restored=structuredClone(state);advance(restored,start+1700000);
  assert.equal(restored.recentHits.length,5);for(const hit of restored.recentHits.slice(2))assert.ok(Math.abs(hit.amount-3400*.8*2*1.05*1.1)<1e-7);
  advance(restored,start+2100000);assert.equal(restored.structures[0].meteor,undefined);assert.equal(restored.recentHits.length,10);
  const last=restored.battleAnimations.filter(e=>e.unitId==='meteor-boom').at(-1);assert.equal(last.x,point.x+450);
});

test('Meteor Scepter invokes real spell equipment on impact and each burn, even though the normal cast already triggered it',()=>{
  for(const scepter of [false,true]){
    const {state,tower}=prepare();tower.hero.ranks.A293=1;tower.autoModes={A293:false};
    state.inventory=[{id:901,itemId:'i279',slot:0,towerId:900,charges:0},...(scepter?[{id:902,itemId:'i310',slot:1,towerId:900,charges:0}]:[])];
    const point={x:tower.x+300,y:tower.y};state.enemies=[strikeEnemy(tower,950,point)];
    cast(state,'A293',point);const start=state.queue.nowUs;assert.equal(tower.glowCharge,1);
    advance(state,start+1500000);assert.equal(tower.glowCharge,scepter?0:1);
    advance(state,start+1700000);assert.equal(tower.glowCharge,1);
  }
});

test('A new falling Meteor leaves the old roll alive until the new landing replaces its timer and origin',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A293=1;tower.autoModes={A293:false};
  const first={x:tower.x+100,y:tower.y},second={x:tower.x+900,y:tower.y};
  cast(state,'A293',first);const firstLanding=state.queue.pending.find(e=>e.payload.type==='meteor-land').dueUs;
  advance(state,state.queue.nowUs+100001);tower.heroSpellReady.A293=state.queue.nowUs;cast(state,'A293',second);
  const secondLanding=Math.max(...state.queue.pending.filter(e=>e.payload.type==='meteor-land').map(e=>e.dueUs));
  advance(state,firstLanding);const old=tower.meteor.timerId;
  advance(state,secondLanding-1);assert.equal(tower.meteor.timerId,old);
  const restored=structuredClone(state);advance(restored,secondLanding);
  assert.equal(restored.structures[0].meteor.x,second.x);assert.notEqual(restored.structures[0].meteor.timerId,old);
  assert.ok(restored.queue.pending.every(e=>e.timerId!==old));assert.equal(restored.queue.pending.filter(e=>e.payload.type==='meteor-roll').length,1);
});

test('Recycling cancels an active Meteor roll and a pending landing cannot create new owner damage',()=>{
  for(const landed of [false,true]){
    const {state,tower}=prepare();tower.hero.ranks.A293=1;tower.autoModes={A293:false};state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y})];
    cast(state,'A293',{x:tower.x+100,y:tower.y});if(landed)advance(state,state.queue.nowUs+1500000);
    const hits=state.recentHits?.length??0;issue(state,{type:'recycle-tower',towerId:900});
    advance(state,state.queue.nowUs+3000000);assert.equal(state.recentHits?.length??0,hits);assert.ok(state.queue.pending.every(e=>e.payload.type!=='meteor-roll'));
  }
});

test('Tornado keeps its cast-time Wex distance, reads current ice at contact and preserves the separate native10 packet',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A299=1;tower.autoModes={A299:false};
  const point={x:tower.x+600,y:tower.y};state.enemies=[strikeEnemy(tower,950,point),strikeEnemy(tower,951,point,'m001',['Amim'])];
  cast(state,'A299',point);const start=state.queue.nowUs;
  const sweep=state.queue.pending.find(e=>e.payload.type==='spell-sweep').payload.sweep;
  assert.equal(sweep.range,720);assert.equal(sweep.speed,1200);assert.equal(sweep.visual,'T513');assert.equal(sweep.radiusStart,425);
  assert.equal(tower.heroSpellReady.A299,start+14000000);
  tower.hero.ranks.A285=7;tower.hero.ranks.A286=7;
  const restored=structuredClone(state);advance(restored,start+200000);
  assert.equal(restored.recentHits.length,2);assert.equal(restored.recentHits[0].sourceTemplate,'H068');assert.equal(restored.recentHits[1].sourceTemplate,'q082');
  assert.ok(Math.abs(restored.recentHits[0].amount-8300*.8*1.1*1.05*1.1)<1e-8,JSON.stringify(restored.recentHits));assert.ok(Math.abs(restored.recentHits[1].amount-10*.8*1.1*1.05*1.1)<1e-8);
  assert.ok(restored.enemies[0].tornadoLift);assert.equal(restored.enemies[1].tornadoLift,undefined);
});

test('Tornado has80 independent20ms lift steps, restores at800 height and executes strictly below the current dedicated threshold',()=>{
  for(const below of [false,true]){
    const {state,tower}=prepare();tower.hero.ranks.A299=1;tower.autoModes={A299:false};
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y},'m010',['N534'])];
    cast(state,'A299',{x:tower.x+300,y:tower.y});const start=state.queue.nowUs;
    advance(state,start+800000);assert.equal(state.enemies[0].tornadoLift.height,800);state.enemies[0].speed=100;assert.equal(movementRate(state.enemies[0]),0);
    const restored=structuredClone(state);const target=restored.enemies[0];restored.structures[0].hero.ranks.A286=7;
    target.maxHp=10000000;target.hp=target.maxHp*(.04+.012*7)-(below?1:0);
    advance(restored,start+1599999);assert.equal(target.tornadoLift.height,20);assert.ok(restored.enemies.includes(target));
    advance(restored,start+1600000);assert.equal(target.tornadoLift,undefined);assert.equal(restored.enemies.includes(target),!below);
    if(below)assert.equal(restored.recentHits.at(-1).sourceTemplate,'q025');
  }
});

test('A second Tornado damages an already lifted victim without resetting its timer; recycling the owner still releases control',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A299=1;tower.autoModes={A299:false};
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+100,y:tower.y})];
  cast(state,'A299',{x:tower.x+300,y:tower.y});const start=state.queue.nowUs;
  const token=state.enemies[0].tornadoLift.token;
  advance(state,start+300000);tower.heroSpellReady.A299=state.queue.nowUs;cast(state,'A299',{x:tower.x+300,y:tower.y});
  assert.equal(state.enemies[0].tornadoLift.token,token);assert.equal(state.recentHits.length,4);
  state.enemies[0].walrusLift={tokens:[999],height:400};
  issue(state,{type:'recycle-tower',towerId:900});
  advance(state,start+1600000);assert.equal(state.enemies[0].tornadoLift,undefined);assert.equal(state.enemies[0].walrusLift.height,400);
  assert.equal(state.recentHits.length,4);
});

test('Blast reads current fire/intelligence and elemental control ranks at contact, with native shield and hero durations',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A301=1;tower.autoModes={A301:false};tower.hero.natural.INT=400;
  const point={x:tower.x+700,y:tower.y};
  state.enemies=[strikeEnemy(tower,950,point),strikeEnemy(tower,951,point,'m001',['N535']),strikeEnemy(tower,952,point,'H001'),strikeEnemy(tower,953,point,'m001',['Amim'])];
  cast(state,'A301',point);const start=state.queue.nowUs;
  assert.equal(tower.heroSpellReady.A301,start+16000000);
  tower.hero.ranks.A285=7;tower.hero.ranks.A286=7;tower.hero.ranks.A287=7;tower.hero.natural.INT=600;
  const restored=structuredClone(state);advance(restored,start+600000);
  assert.equal(restored.recentHits.length,6);
  const impact=restored.recentHits.find(h=>h.targetId===950).atUs;
  assert.ok(Math.abs(restored.recentHits[0].amount-16*600*.8*1.6*1.05*1.1)<1e-7,JSON.stringify(restored.recentHits));
  assert.equal(restored.enemies[0].stunUntilUs,impact+3800000);assert.equal(restored.enemies[1].stunUntilUs,undefined);
  assert.equal(restored.enemies[2].stunUntilUs,impact+2800000);assert.equal(restored.enemies[3].blastSlow,undefined);
  assert.ok(Math.abs(restored.enemies[0].blastSlow.factor-.45)<1e-10);assert.ok(restored.enemies[1].blastSlow);
  advance(restored,impact+6000000);assert.equal(restored.enemies[0].blastSlow,undefined);
});

test('Scepter Blast emits nine independently saved40-degree waves and recycled owners leave only the existing carrier packet',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A301=1;tower.autoModes={A301:false};tower.hero.natural.INT=400;
  state.inventory=[{id:2001,itemId:'i310',slot:0,towerId:900,charges:0}];
  cast(state,'A301',{x:tower.x+600,y:tower.y});const start=state.queue.nowUs;
  const sweeps=state.queue.pending.filter(e=>e.payload.type==='spell-sweep');assert.equal(sweeps.length,9);
  assert.equal(new Set(sweeps.map(e=>e.payload.sweep.sourceId)).size,9);
  for(let i=0;i<9;i++){const s=sweeps[i].payload.sweep;assert.ok(Math.abs(s.dx-Math.cos((i+1)*40*Math.PI/180))<1e-10);assert.equal(s.range,1000);assert.equal(s.radiusStart,300);assert.equal(s.radiusEnd,500);}
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+700,y:tower.y})];
  issue(state,{type:'recycle-tower',towerId:900});
  const restored=structuredClone(state);advance(restored,start+1500000);
  assert.ok(restored.recentHits.length>0);assert.ok(restored.recentHits.every(h=>h.sourceTemplate==='q084'));
  assert.equal(restored.enemies[0].blastSlow,undefined);assert.equal(restored.enemies[0].stunUntilUs,undefined);
});

test('Blast excludes native mechanical targets, while Tornado accepts them; Ghost Walk boosts only the hero-added packet',()=>{
  for(const skill of ['A299','A301']){
    const sample=ghost=>{
      const {state,tower}=prepare();tower.hero.ranks[skill]=1;tower.hero.natural.INT=400;tower.autoModes={[skill]:false};
      if(ghost)tower.ghostWalk={untilUs:10000000,iceRank:1};
      const point={x:tower.x+100,y:tower.y};state.enemies=[strikeEnemy(tower,950,point),strikeEnemy(tower,951,point,'m001',['Amim']),strikeEnemy(tower,952,point,'m001',['Amec'])];
      cast(state,skill,{x:tower.x+300,y:tower.y});return state;
    };
    const base=sample(false),ghost=sample(true);
    assert.equal(base.recentHits.length,skill==='A299'?4:2);
    assert.ok(Math.abs(ghost.recentHits[0].amount/base.recentHits[0].amount-1.15)<1e-10);
    assert.equal(ghost.recentHits[1].amount,base.recentHits[1].amount);
  }
});

test('Wolong grants40 unlocked attributes, preserves logical balls/slots/cooldowns and clears their old active bonuses until each position is selected again',()=>{
  const {state,tower}=prepare();for(let i=0;i<3;i++)cast(state,'A285');cast(state,'A288');advance(state,state.queue.nowUs+100001);
  tower.heroSpellReady.A292=90000000;const before=structuredClone(tower.invoker),cooldowns=structuredClone(tower.heroSpellReady);
  issue(state,{type:'choose-skin',towerId:900,choice:'S802'});
  assert.equal(tower.templateId,'G102');assert.deepEqual(tower.hero.natural,{STR:140,AGI:140,INT:140});
  assert.deepEqual(tower.invoker.balls,before.balls);assert.deepEqual(tower.invoker.slots,before.slots);assert.equal(tower.invoker.nextBall,before.nextBall);assert.equal(tower.invoker.nextSlot,before.nextSlot);
  assert.deepEqual(tower.heroSpellReady,cooldowns);assert.deepEqual(tower.invoker.inactiveBalls,[0,1,2]);
  assert.deepEqual(combatAttributes(state,tower),{STR:140,AGI:140,INT:140});
  advance(state,tower.heroSpellReady.A288);cast(state,'A288');assert.equal(tower.hero.ranks.A295,1); // Removed visible balls still form the source combination.
  const restored=structuredClone(state),skin=restored.structures[0];
  for(let i=1;i<=3;i++){
    cast(restored,'A285');assert.equal(combatAttributes(restored,skin).INT,140+15*i);
    assert.equal(skin.invoker.inactiveBalls?.length??0,3-i);
  }
  const cursor=skin.invoker.nextBall;cast(restored,'A285');assert.equal(skin.invoker.nextBall,cursor);
});

test('Ice Wall creates seven source segments250 ahead at140 spacing and freezes ice/fire ranks for its lifetime',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A297=1;tower.autoModes={A297:false};tower.lastAttackTarget={x:tower.x+100,y:tower.y};
  const center={x:tower.x+250,y:tower.y};state.enemies=[strikeEnemy(tower,950,center),strikeEnemy(tower,951,{x:center.x+200,y:center.y}),strikeEnemy(tower,952,{x:center.x+200.01,y:center.y}),strikeEnemy(tower,953,center,'m001',['Amim'])];
  cast(state,'A297');const start=state.queue.nowUs,wall=Object.values(state.iceWalls)[0];
  assert.equal(wall.segments.length,7);assert.equal(wall.visual,'q081');assert.equal(wall.untilUs,start+6000000);
  assert.deepEqual(wall.segments.map(p=>({x:p.x,y:p.y})),Array.from({length:7},(_,i)=>({x:center.x,y:center.y+(i-3)*140})));
  assert.equal(tower.heroSpellReady.A297,start+18000000);assert.equal(state.recentHits,undefined);
  assert.ok(Math.abs(state.enemies[0].iceWallSlow-.6)<1e-10);assert.ok(state.enemies[1].iceWallSlow);assert.equal(state.enemies[2].iceWallSlow,undefined);assert.equal(state.enemies[3].iceWallSlow,undefined);
  tower.hero.ranks.A285=7;tower.hero.ranks.A287=7;tower.ghostWalk={untilUs:start+10000000,iceRank:1};
  const restored=structuredClone(state);advance(restored,start+1000000);
  assert.equal(restored.recentHits.filter(h=>h.targetId===950).length,3);assert.equal(restored.recentHits.filter(h=>h.targetId===951).length,1);
  assert.equal(restored.recentHits.filter(h=>h.targetId===952||h.targetId===953).length,0);
  for(const h of restored.recentHits)assert.ok(Math.abs(h.amount-2500*.8*1.1*1.05*1.1)<1e-7);
  assert.ok(restored.recentHits.every(h=>h.sourceTemplate==='q081'));
  advance(restored,start+6000000);assert.equal(restored.iceWalls,undefined);assert.equal(restored.enemies[0].iceWallSlow,undefined);
  assert.equal(restored.recentHits.filter(h=>h.targetId===950).length,18);
});

test('Scepter Ice Wall has eleven independent segments and survives source recycling with saved appearance and expiry',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A297=1;tower.autoModes={A297:false};
  state.inventory=[{id:2001,itemId:'i310',slot:0,towerId:900,charges:0}];
  issue(state,{type:'choose-skin',towerId:900,choice:'S802'});cast(state,'A297');const start=state.queue.nowUs;
  const wall=Object.values(state.iceWalls)[0];assert.equal(wall.segments.length,11);assert.equal(wall.visual,'q090');
  const edge=wall.segments[10];assert.equal(Math.abs(edge.y-tower.y),700);
  state.enemies=[strikeEnemy(tower,950,{x:edge.x,y:edge.y+190})];
  issue(state,{type:'recycle-tower',towerId:900});const restored=structuredClone(state);advance(restored,start+1000000);
  assert.equal(restored.recentHits.length,1);assert.equal(restored.recentHits[0].sourceTemplate,'q090');assert.equal(restored.recentHits[0].amount,2000);
  advance(restored,start+6000000);assert.equal(restored.iceWalls,undefined);assert.equal(restored.enemies[0].iceWallSlow,undefined);
});

test('Ice Wall releases the closed200 slow boundary between movement frames and restores that scheduled crossing',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A297=1;tower.autoModes={A297:false};tower.lastAttackTarget={x:tower.x+100,y:tower.y};
  const walker=strikeEnemy(tower,950,{x:tower.x+250+198,y:tower.y+420});walker.speed=100;walker.path=[{x:walker.x+300,y:walker.y}];state.enemies=[walker];
  cast(state,'A297');const start=state.queue.nowUs;
  state.movementAnchorUs=start+movementStepUs;scheduleEvent(state.queue,movementStepUs,{type:'movement'},movementStepUs);
  advance(state,start+33333);assert.ok(walker.iceWallSlow);assert.ok(Math.abs(walker.routeSpan.rate-60)<1e-10);
  const restored=structuredClone(state);advance(restored,start+33334);
  assert.equal(restored.enemies[0].iceWallSlow,undefined);assert.equal(restored.enemies[0].routeSpan.rate,100);
});

test('Forge Spirits snapshot two source offsets, ice-scaled lifetime/range, fire-scaled attack/haste and current50 percent inheritance',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A294=1;tower.autoModes={A294:false};
  cast(state,'A294');const start=state.queue.nowUs;
  assert.equal(tower.heroSpellReady.A294,start+18000000);assert.equal(state.summons.length,2);
  assert.deepEqual(state.summons.map(u=>({x:u.x,y:u.y})),[{x:tower.x+100,y:tower.y+100},{x:tower.x+100,y:tower.y-100}]);
  for(const unit of state.summons){assert.equal(unit.templateId,'b221');assert.equal(unit.summon.attack,250);assert.equal(unit.summon.speed,.25);assert.equal(unit.summon.range,600);assert.equal(unit.summon.mobile,true);}
  assert.ok(state.queue.pending.filter(e=>e.payload.type==='summon-expire').every(e=>e.dueUs===start+9000000));
  tower.hero.ranks.A285=7;tower.hero.ranks.A287=7;tower.hero.natural.INT=1000;
  const restored=structuredClone(state);advance(restored,start+8999999);assert.equal(restored.summons.length,2);assert.equal(restored.summons[0].summon.range,600);
  advance(restored,start+9000000);assert.equal(restored.summons.length,0);
});

test('Forge Spirit uses dedicated Týr bonuses and Scepter third summon; Wolong changes new summons while retaining existing ones',()=>{
  for(const [item,coefficient,haste] of [['i240',.6,.3],['i243',.7,.5],['i337',.9,1.5]]){
    const {state,tower}=prepare();tower.hero.ranks.A294=1;tower.autoModes={A294:false};
    state.inventory=[{id:2001,itemId:item,slot:0,towerId:900,charges:0},{id:2002,itemId:'i310',slot:1,towerId:900,charges:0}];
    const stats=combatAttributes(state,tower);cast(state,'A294');
    assert.equal(state.summons.length,3);assert.equal(state.summons[0].summon.attack,Math.trunc(200+coefficient*(stats.STR+stats.AGI+stats.INT))-100);
    assert.equal(state.summons[0].summon.speed,haste+.25);
    if(item==='i337'){assert.equal(state.summons[0].summon.red,3);assert.equal(state.summons[0].summon.green,1);assert.equal(state.summons[0].summon.blue,10);}
    advance(state,state.queue.nowUs+100001);issue(state,{type:'choose-skin',towerId:900,choice:'S802'});
    assert.ok(state.summons.every(u=>u.templateId==='b221'));
    tower.heroSpellReady.A294=state.queue.nowUs;cast(state,'A294');assert.equal(state.summons.length,6);assert.ok(state.summons.slice(3).every(u=>u.templateId==='b222'));
  }
});

test('Forge Spirits move through their source flying path, accept player orders and pursue only within their acquisition radius',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A294=1;tower.autoModes={A294:false};cast(state,'A294');
  const summon=state.summons[0],from={x:summon.x,y:summon.y};
  issue(state,{type:'move-wolf',unitId:summon.id,point:{x:from.x+100,y:from.y}});
  scheduleEvent(state.queue,movementStepUs,{type:'movement'},movementStepUs);advance(state,state.queue.nowUs+movementStepUs);
  assert.equal(summon.x,from.x+10);assert.equal(summon.y,from.y);
  issue(state,{type:'unit-order',unitId:summon.id,order:'hold'});const stopped=summon.x;
  advance(state,state.queue.nowUs+movementStepUs);assert.equal(summon.x,stopped);
  issue(state,{type:'unit-order',unitId:summon.id,order:'attack-move',point:{x:from.x+300,y:from.y}});
  state.enemies=[strikeEnemy(tower,950,{x:summon.x+800,y:summon.y})];advance(state,state.queue.nowUs+movementStepUs);
  assert.equal(summon.wolfOrder.type,'attack');assert.equal(summon.x,stopped+10);
  const restored=structuredClone(state);advance(restored,restored.queue.nowUs+movementStepUs);assert.equal(restored.summons[0].x,stopped+20);
});

test('Forge Spirit actual weapon includes fire/attribute inheritance and applies its distinct60 armor debuff for five seconds',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A294=1;tower.autoModes={A294:false};cast(state,'A294');
  const summon=state.summons[0];const enemy=strikeEnemy(tower,950,{x:summon.x+200,y:summon.y});enemy.armor=0;state.enemies=[enemy];
  scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:summon.id});advance(state,state.queue.nowUs);
  assert.equal(summon.attack.timing.rawRate,1.35);
  advance(state,state.queue.pending.find(e=>e.payload.type==='weapon-fire').dueUs);
  assert.equal(weapons.b221[0].speed,0);assert.equal(state.queue.pending.some(e=>e.payload.type==='weapon-impact'),false);
  assert.ok(Math.abs(state.recentHits[0].amount-physicalDamage(367,'chaos',-60)*1.06)<1e-7,JSON.stringify(state.recentHits));
  const until=enemy.forgeCorrosionUntilUs;assert.equal(state.recentHits[0].ownerId,900);
  issue(state,{type:'recycle-tower',towerId:900});assert.ok(state.summons.length); // Existing spirits have their own timed life.
  state.queue.pending=state.queue.pending.filter(e=>!['weapon-ready','weapon-fire','weapon-impact','weapon-backswing-end'].includes(e.payload.type));
  const restored=structuredClone(state);advance(restored,until);assert.equal(restored.enemies[0].forgeCorrosionUntilUs,undefined);
});

test('Forge seven-ice attack range1200 retains the source900 acquisition limit and Týr idol supplies80 all attributes',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A294=1;tower.hero.ranks.A285=7;tower.autoModes={A294:false};
  state.inventory=[{id:2001,itemId:'i337',slot:0,towerId:900,charges:0}];
  assert.deepEqual(combatAttributes(state,tower),{STR:180,AGI:180,INT:180});cast(state,'A294');const spirit=state.summons[0];
  assert.equal(spirit.summon.range,1200);assert.equal(attackRange(state,spirit),900);
  state.enemies=[strikeEnemy(tower,950,{x:spirit.x+950,y:spirit.y})];
  scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:spirit.id});advance(state,state.queue.nowUs);assert.equal(spirit.attack,undefined);
});

test('Alacrity automatic use follows H068.lua: keep a living saved ally, otherwise fall back to the caster',()=>{
  for(const target of ['none','removed','dead','living']){
    const {state,tower}=prepare();tower.hero.ranks.A298=1;
    if(target!=='none')tower.invoker={balls:[],nextBall:0,slots:['A298'],nextSlot:1,alacrityTargetId:901};
    if(target==='dead'||target==='living')state.structures.push({...tower,id:901,x:tower.x+100,hero:structuredClone(tower.hero),life:{hp:target==='dead'?0:100,maximum:100,staticMaximum:100,regen:0,lastUs:0}});
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];
    scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs);
    const cast=state.queue.pending.find(e=>e.payload.type==='hero-spell');assert.equal(cast.payload.skillId,'A298');assert.equal(cast.payload.targetId,target==='living'?901:900);
    advance(state,cast.dueUs);assert.ok(state.structures.find(u=>u.id===(target==='living'?901:900)).alacrity);
  }
});

test('Element selectors and Invoke preserve the prior non-self facing, and self-cast Ice Wall/Forge keep that direction',()=>{
  const {state,tower}=prepare();const north={x:tower.x,y:tower.y+500};tower.lastCastTarget=north;tower.lastCastUs=0;
  for(const skill of ['A285','A285','A287'])cast(state,skill);
  assert.deepEqual(tower.lastCastTarget,north);assert.equal(tower.lastCastUs,0);
  cast(state,'A288');assert.deepEqual(tower.lastCastTarget,north);advance(state,state.queue.nowUs+100001);
  cast(state,'A297');assert.deepEqual(tower.lastCastTarget,north);
  const wall=Object.values(state.iceWalls)[0];assert.ok(wall.segments.every(p=>p.y===tower.y+250));
  tower.hero.ranks.A294=1;tower.autoModes={A294:false};advance(state,state.queue.nowUs+100001);cast(state,'A294');
  assert.deepEqual(tower.lastCastTarget,north);
  for(const unit of state.summons)assert.deepEqual(unit.lastAttackTarget,{x:unit.x,y:unit.y+1});
});

function setSequence(state,sequence){issue(state,{type:'set-invoker-sequence',towerId:900,sequence});}
function wake(state,tower){scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:tower.id});advance(state,state.queue.nowUs);}

test('Every source sequence digit prepares its exact three elements and invokes its skill through the actual spell pipeline',()=>{
  const expected=['A301','A292','A293','A294','A295','A296','A297','A298','A299','A300'];
  for(let digit=0;digit<10;digit++){
    const {state,tower}=prepare();setSequence(state,String(digit));
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];wake(state,tower);
    assert.deepEqual(tower.invoker.slots,[expected[digit]]);assert.equal(tower.invoker.preparing,undefined);
    assert.equal(tower.hero.ranks[expected[digit]],1);assert.equal(tower.invoker.sequenceIndex,0);
    assert.equal(state.queue.pending.some(e=>e.payload.type==='invoker-prepare'),false);
  }
});

test('A sequence waits at its current cooldown/mana entry instead of casting a different slot, then cycles on accepted orders',()=>{
  const {state,tower}=prepare();tower.hero.natural.INT=400;setSequence(state,'93');
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];wake(state,tower);
  const invokedAt=state.queue.nowUs;advance(state,invokedAt+100001);
  wake(state,tower);assert.equal(tower.invoker.sequenceIndex,1);
  advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);assert.ok(tower.emp);
  const firstEmpReady=tower.heroSpellReady.A300;
  wake(state,tower);assert.deepEqual(tower.invoker.slots,['A300']); // Invoke still cooling down.
  advance(state,tower.heroSpellReady.A288);wake(state,tower);assert.deepEqual(tower.invoker.slots,['A300','A294']);
  advance(state,state.queue.nowUs+100001);wake(state,tower);assert.equal(tower.invoker.sequenceIndex,0);
  advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);assert.equal(state.summons.length,2);
  advance(state,state.queue.nowUs+100001);wake(state,tower);
  assert.equal(tower.invoker.sequenceIndex,0);assert.equal(state.queue.pending.some(e=>e.payload.type==='hero-spell'),false);
  advance(state,firstEmpReady);tower.mana=0;tower.manaLastUs=state.queue.nowUs;wake(state,tower);
  assert.equal(tower.invoker.sequenceIndex,0);assert.equal(state.queue.pending.some(e=>e.payload.type==='hero-spell'),false);
  tower.mana=100;advance(state,state.queue.nowUs+2000000);wake(state,tower);assert.equal(tower.invoker.sequenceIndex,1);
});

test('Sequence setup validates digits, keeps the cooldown history, and stopping restores ordinary slot priority',()=>{
  const {state,tower}=prepare();tower.hero.ranks.A300=1;tower.hero.ranks.A296=1;
  tower.invoker={balls:['A286','A286','A286'],nextBall:0,slots:['A300','A296'],nextSlot:0};tower.heroSpellReady={A300:5000000};
  setSequence(state,'5');assert.equal(tower.heroSpellReady.A300,5000000);
  const before=structuredClone(tower.invoker);
  const id='invalid-sequence';enqueue(state,{id,matchId:state.matchId,action:{type:'set-invoker-sequence',towerId:900,sequence:'1x'}});advance(state,state.queue.nowUs+1);
  assert.equal(state.commandResults[id].ok,false);assert.deepEqual(tower.invoker,before);
  setSequence(state,'');assert.equal(tower.invoker.sequence,undefined);assert.equal(tower.invoker.sequenceIndex,undefined);
  state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];wake(state,tower);
  assert.equal(state.queue.pending.find(e=>e.payload.type==='hero-spell').payload.skillId,'A296');
});

test('A partially prepared sequence restores its pending element/invoke events without duplicating the slot or losing its token',()=>{
  const {state,tower}=prepare();setSequence(state,'9');state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];
  scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});state.clock.targetUs=state.queue.nowUs;
  let checkpoint=false;
  for(let step=0;step<1000;step++){
    drain(state,1);
    if(!eventInProgress(state)&&state.queue.pending.some(e=>e.payload.type==='invoker-prepare'&&e.payload.step===2)){checkpoint=true;break;}
  }
  assert.ok(checkpoint);assert.ok(tower.invoker.preparing);assert.ok(tower.invoker.balls.length>0&&tower.invoker.balls.length<3);
  const restored=structuredClone(state);advance(restored,restored.queue.nowUs);advance(state,state.queue.nowUs);
  assert.deepEqual(restored.structures[0].invoker,tower.invoker);assert.deepEqual(tower.invoker.slots,['A300']);assert.equal(tower.invoker.preparing,undefined);
  assert.equal(restored.queue.pending.some(e=>e.payload.type==='invoker-prepare'),false);
});

test('A disabled sequence entry or missing required element blocks preparation without blocking the ordinary weapon',()=>{
  for(const mode of ['disabled','unlearned']){
    const {state,tower}=prepare();setSequence(state,'9');if(mode==='disabled')tower.autoModes={A300:false};else delete tower.hero.ranks.A286;
    state.enemies=[strikeEnemy(tower,950,{x:tower.x+200,y:tower.y})];wake(state,tower);
    assert.deepEqual(tower.invoker.slots,[]);assert.equal(tower.invoker.preparing,undefined);assert.equal(tower.invoker.sequenceIndex,0);
    assert.ok(state.queue.pending.some(e=>e.payload.type==='weapon-fire'));
  }
});

test('Ice Wall and Forge follow a newer weapon heading rather than an older targeted spell',()=>{
  for(const skill of ['A297','A294']){
    const {state,tower}=prepare();tower.hero.ranks[skill]=1;tower.autoModes={[skill]:false};
    advance(state,100);
    tower.lastCastUs=10;tower.lastCastTarget={x:tower.x,y:tower.y+500};
    tower.lastAttackUs=20;tower.lastAttackTarget={x:tower.x+500,y:tower.y};
    cast(state,skill);
    assert.deepEqual(tower.lastCastTarget,tower.lastAttackTarget);
    if(skill==='A297')assert.ok(Object.values(state.iceWalls)[0].segments.every(p=>p.x===tower.x+250));
    else for(const spirit of state.summons)assert.deepEqual(spirit.lastAttackTarget,{x:spirit.x+1,y:spirit.y});
  }
});

test('Original battlefield: Invoker is drawn with starter resources, built and learns all four base skills through real combat XP',async t=>{
  // Coordinates are specific to the original 17.2.6 map, rather than the old test battlefield.
  if(map.worker.x!==-2304){t.skip('Uses original battlefield coordinates');return;}
  const {acquireInvoker}=await import('../checks/v17-invoker-acquisition.mjs');
  for(const skin of [false,true]){
    const {proof}=acquireInvoker(skin);
    assert.equal(proof.normalAcquisitionAcceptance,true);
    assert.equal(proof.templateId,skin?'G102':'H068');
    assert.equal(proof.hero.level,4);assert.equal(proof.hero.points,0);
  }
});
