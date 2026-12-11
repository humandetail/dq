import assert from 'node:assert/strict';
import {test} from 'node:test';
import {scheduleEvent} from '../src/game/event-queue.ts';
import {newHero} from '../src/game/m2/hero.ts';
import {map} from '../src/game/m2/map.ts';
import {newMatch,enqueue,drain} from '../src/game/m2/match.ts';
import {heroSpells} from '../src/game/m2/hero-spells.ts';

function advance(state,time){state.clock.targetUs=time;while(drain(state,10000)==='pending'){}}
function fixture(rank=1){
 const state=newMatch('priestess',47);state.queue.pending=[];
 const hero=newHero('H069');hero.level=20;hero.points=20;hero.natural={STR:100,AGI:100,INT:100};hero.ranks={A289:rank};
 const tower={...map.worker,id:900,templateId:'H069',radius:72,population:20,qualification:null,pending:null,hero,autoModes:{A289:false}};
 state.structures=[tower];state.nextId=2000;
 return {state,tower};
}
function enemy(tower,id,distance,abilities=[]){return {x:tower.x+distance,y:tower.y,id,unitId:'m001',layer:'ground',hp:1e8,maxHp:1e8,mana:0,armor:10000,points:1,speed:0,radius:2,initialOverlaps:[],abilities,wave:1,previousWaypoint:null,waypoint:map.entryWaypoint};}
function cast(state){const id='cast-'+state.queue.nowUs;enqueue(state,{id,matchId:state.matchId,action:{type:'cast-hero',towerId:900,skillId:'A289'}});advance(state,state.queue.nowUs+1);assert.ok(state.commandResults[id].ok);advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);return state.queue.nowUs;}

test('Starfall snapshots the dedicated six agility/haste multipliers, costs and cooldowns rather than Lua extra flat damage',()=>{
 for(let rank=1;rank<=6;rank++){
  const{state,tower}=fixture(rank);state.enemies=[enemy(tower,950,500)];
  const start=cast(state),packet=state.queue.pending.find(e=>e.payload.type==='priestess-star-hit').payload;
  assert.ok(Math.abs(packet.damage-100*1.2*[.8,1,1.2,1.4,1.6,1.8][rank-1])<1e-10);
  assert.equal(tower.heroSpellReady.A289,start+[12,11,10,9,8,7][rank-1]*1e6);
  assert.equal(heroSpells.A289.mana[rank-1],[30,40,45,50,55,60][rank-1]);
  tower.hero.natural.AGI=500;tower.hero.ranks.A289=6;
  advance(state,start+999999);assert.equal(state.recentHits,undefined);
  const restored=structuredClone(state);advance(restored,start+1000000);
  const hit=restored.recentHits.find(h=>h.sourceTemplate==='A289');
  // Generic current divine amplification is separate from the frozen base packet.
  assert.ok(Math.abs((hit?.amount??restored.recentHits[0].amount)-packet.damage*1.25*1.05*1.1)<1e-8);
 }
});

test('Starfall retains first marked targets after they leave800, selects second500 at1s and impacts it at2s',()=>{
 const{state,tower}=fixture();state.enemies=[enemy(tower,950,800),enemy(tower,951,800.01),enemy(tower,952,500),enemy(tower,953,500.01),enemy(tower,954,0,['Amim'])];
 const start=cast(state);const first=state.queue.pending.find(e=>e.payload.type==='priestess-star-hit');
 assert.deepEqual(first.payload.targets,[950,952,953,954]);
 state.enemies[0].x=tower.x+1500;state.enemies[1].x=tower.x+500;
 advance(state,start+1000000);assert.deepEqual(state.recentHits.map(h=>h.targetId),[950,952,953,954]);
 const second=state.queue.pending.find(e=>e.payload.type==='priestess-star-hit');assert.deepEqual(second.payload.targets,[951,952,954]);
 state.enemies[1].x=tower.x+2000;const restored=structuredClone(state);
 advance(restored,start+1999999);assert.equal(restored.recentHits.length,4);
 advance(restored,start+2000000);assert.deepEqual(restored.recentHits.slice(4).map(h=>h.targetId),[951,952,954]);
});

test('Starfall caps its cast-time speed multiplier at4 even with a true attack-speed buff',()=>{
 const{state,tower}=fixture(6);tower.overpower={remaining:6,untilUs:20000000};state.enemies=[enemy(tower,950,0)];
 cast(state);const hit=state.queue.pending.find(e=>e.payload.type==='priestess-star-hit').payload;
 assert.ok(Math.abs(hit.damage-100*4*1.8)<1e-10);
});

test('Starfall retains its frozen base in endless and receives the shared divine reduction at impact', () => {
  const hits = [];
  const packets = [];
  for (const endless of [false, true]) {
    const {state, tower} = fixture(6);
    state.mode = {mode:'hard', level:1, continuation:'endless'};
    if (endless) { state.battleStage = 'endless'; state.endlessWave = 50; }
    const target = enemy(tower, 950, 100);
    target.unitId = 'mw01';
    state.enemies = [target];
    const start = cast(state);
    packets.push(state.queue.pending.find(event => event.payload.type === 'priestess-star-hit').payload.damage);
    advance(state, start + 1000000);
    hits.push(state.recentHits.find(hit => hit.targetId === target.id).amount);
  }
  assert.equal(packets[1], packets[0]);
  // At wave50 the source retains85%; divine damage uses its independent x2 tier.
  assert.ok(Math.abs(hits[1] - hits[0] * .85 * 2) < 1e-8);
});

test('Starfall auto ordering uses its600 gate while manual self cast still selects800 and second keeps original center',()=>{
 const{state,tower}=fixture();tower.autoModes.A289=true;state.enemies=[enemy(tower,950,700)];
 scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});advance(state,0);
 assert.equal(state.queue.pending.some(e=>e.payload.type==='hero-spell'),false);
 const start=cast(state);tower.x+=1000;advance(state,start+1000000);
 assert.equal(state.queue.pending.find(e=>e.payload.type==='priestess-star-hit').payload.targets.length,0);
});

test('Independent Starfall casts do not overwrite marked arrays, and recycling stops later owned strikes',()=>{
 const{state,tower}=fixture();state.enemies=[enemy(tower,950,100)];const start=cast(state);
 advance(state,start+100001);tower.heroSpellReady.A289=state.queue.nowUs;cast(state);
 const pending=state.queue.pending.filter(e=>e.payload.type==='priestess-star-hit');assert.equal(pending.length,2);
 state.structures=[];advance(state,state.queue.nowUs+3000000);assert.equal(state.recentHits,undefined);
 assert.equal(state.queue.pending.some(e=>e.payload.type.startsWith('priestess-star')),false);
});

function auraCast(state,skillId){const id=skillId+'-'+state.queue.nowUs;enqueue(state,{id,matchId:state.matchId,action:{type:'cast-hero',towerId:900,skillId}});advance(state,state.queue.nowUs+1);assert.ok(state.commandResults[id].ok,JSON.stringify(state.commandResults[id]));advance(state,state.queue.pending.find(e=>e.payload.type==='hero-spell').dueUs);return state.queue.nowUs;}
function ally(tower,id,distance,hero=true){return {...tower,id,x:tower.x+distance,hero:hero?newHero('H069'):undefined,autoModes:{A289:false,A290:false,A291:false},...(hero?{}:{templateId:'n101'})};}

test('Leap reaches200 height in20 ticks, lands in40, and its hero-only closed800 aura leaves a13s buff',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A290:3};tower.autoModes={A290:false};
 const friend=ally(tower,901,800),outside=ally(tower,902,800.01),normal=ally(tower,903,100,false);state.structures.push(friend,outside,normal);
 const start=auraCast(state,'A290');assert.equal(friend.priestessBuffs.A290[900].rank,3);assert.equal(outside.priestessBuffs,undefined);assert.equal(normal.priestessBuffs,undefined);
 advance(state,start+200000);assert.equal(tower.priestessLeap.height,200);
 const restored=structuredClone(state);advance(restored,start+400000);assert.equal(restored.structures[0].priestessLeap.height,0);
 advance(restored,start+410000);assert.equal(restored.structures[0].priestessLeap,undefined);
 advance(state,start+10000000);assert.equal(tower.priestessAuras,undefined);assert.equal(friend.priestessBuffs.A290[900].untilUs,start+13000000);
 advance(state,start+12999999);assert.ok(friend.priestessBuffs);advance(state,start+13000000);assert.equal(friend.priestessBuffs,undefined);
});

test('Leap keeps the strongest source, updates actual weapon speed, and retains only3s after leaving range or recycling',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A290:2};tower.autoModes={A290:false};
 const friend=ally(tower,901,100);friend.hero.natural.AGI=0;state.structures.push(friend);state.enemies=[enemy(friend,950,200)];
 const start=auraCast(state,'A290');friend.priestessBuffs.A290[899]={rank:6,untilUs:start+1000000};
 scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:901});advance(state,start);assert.ok(Math.abs(friend.attack.timing.rawRate-1.6)<1e-10);
 advance(state,start+100000);friend.x=tower.x+1000;
 const last=friend.priestessBuffs.A290[900].untilUs;assert.equal(last,start+3100000);
 state.structures=state.structures.filter(t=>t.id!==900);const restored=structuredClone(state);
 advance(restored,last-1);assert.ok(restored.structures[0].priestessBuffs.A290[900]);advance(restored,last);assert.equal(restored.structures[0].priestessBuffs,undefined);
});

test('Moonlight affects all friendly units, leaves14s buffs, and multiplies real Starfall divine damage once',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A289:1,A291:6};tower.autoModes={A289:false,A291:false};
 const normal=ally(tower,901,800,false);state.structures.push(normal);state.enemies=[enemy(tower,950,400)];
 const start=auraCast(state,'A291');assert.equal(normal.priestessBuffs.A291[900].rank,6);
 advance(state,start+100001);const strike=cast(state);const packet=state.queue.pending.find(e=>e.payload.type==='priestess-star-hit').payload.damage;
 advance(state,strike+1000000);const hit=state.recentHits.find(h=>h.casterId===900);
 assert.ok(Math.abs(hit.amount-packet*1.05*1.30*1.05*1.1)<1e-8);
 advance(state,start+11000000);assert.equal(tower.priestessAuras,undefined);assert.equal(normal.priestessBuffs.A291[900].untilUs,start+14000000);
 advance(state,start+14000000);assert.equal(normal.priestessBuffs,undefined);
});

test('Aura acquisition uses saved100ms pulses, new entries get3s, and old recast tokens cannot remove the new source',()=>{
 const{state,tower}=fixture();tower.hero.ranks={A291:1};tower.autoModes={A291:false};
 const friend=ally(tower,901,801);state.structures.push(friend);const start=auraCast(state,'A291');
 advance(state,start+99999);friend.x=tower.x+800;assert.equal(friend.priestessBuffs,undefined);
 advance(state,start+100000);assert.equal(friend.priestessBuffs.A291[900].untilUs,start+3100000);
 advance(state,start+100001);tower.heroSpellReady.A291=state.queue.nowUs;tower.hero.ranks.A291=5;
 const second=auraCast(state,'A291');const token=tower.priestessAuras.A291.token;
 advance(state,start+11000000);assert.equal(tower.priestessAuras.A291.token,token);
 const restored=structuredClone(state);advance(restored,second+14000000);assert.equal(restored.structures[0].priestessBuffs,undefined);assert.equal(restored.structures[1].priestessBuffs,undefined);
});

test('Moonlight adds its dedicated40% Stars Fury bonus before the normal divine multiplier, at closed450 radius',()=>{
 const{state,tower}=fixture();tower.hero.ranks={};state.inventory=[{id:901,itemId:'i302',towerId:900,slot:0,charges:1}];
 state.enemies=[enemy(tower,950,200),enemy(tower,951,650),enemy(tower,952,650.01)];
 scheduleEvent(state.queue,0,{type:'weapon-ready',towerId:900});
 const shoot=(next,seed)=>{
  next.randomState=seed;advance(next,0);
  const fire=next.queue.pending.find(e=>e.payload.type==='weapon-fire');advance(next,fire.dueUs);
  const impact=next.queue.pending.find(e=>e.payload.type==='weapon-impact');advance(next,impact.dueUs);
  return next;
 };
 let seed;
 for(let candidate=1;candidate<=10000;candidate++){
  const next=shoot(structuredClone(state),candidate);
  if(next.structures[0].starfallReadyUs!==undefined){seed=candidate;break;}
 }
 assert.ok(seed);
 const base=structuredClone(state),buffed=structuredClone(state);
 buffed.structures[0].priestessBuffs={A291:{800:{rank:6,untilUs:1000000}}};
 shoot(base,seed);shoot(buffed,seed);
 const unbuffedHit=base.recentHits.find(hit=>hit.targetId===951),buffedHit=buffed.recentHits.find(hit=>hit.targetId===951);
 assert.ok(unbuffedHit);assert.ok(buffedHit);assert.ok(Math.abs(buffedHit.amount/unbuffedHit.amount-1.82)<1e-10);
 assert.equal(base.recentHits.some(hit=>hit.targetId===952),false);
});

test('S494 swaps to the native Dark Goddess with40 unlocked attributes and distinct first/second star art',()=>{
 const{state,tower}=fixture();const before={...tower.hero.natural};
 enqueue(state,{id:'skin',matchId:state.matchId,action:{type:'choose-skin',towerId:900,choice:'S494'}});advance(state,1);
 assert.ok(state.commandResults.skin.ok);assert.equal(tower.templateId,'G108');
 assert.deepEqual(tower.hero.natural,{STR:before.STR+40,AGI:before.AGI+40,INT:before.INT+40});
 state.enemies=[enemy(tower,950,100)];const start=cast(state);
 assert.ok(state.battleAnimations.some(fx=>fx.unitId==='priestess-star-caster-skin'));
 assert.equal(state.battleAnimations.filter(fx=>fx.unitId==='priestess-star-target-skin').length,1);
 advance(state,start+1000000);assert.equal(state.battleAnimations.filter(fx=>fx.unitId==='priestess-star-target-skin').length,2);
});
