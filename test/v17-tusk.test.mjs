import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { map, buildFootprint } from '../src/game/m2/map.ts';
import { weapons } from '../src/game/m2/combat.ts';
import { movementRate, effectiveMoveSpeed } from '../src/game/m2/movement.ts';
import { staticSweep } from '../src/game/m2/pathfinding.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { activeHeroSkill, attackRange, inspectBuildPlacement, drain, enqueue, newMatch, removeDeadEnemy } from '../src/game/m2/match.ts';

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === 'pending') {}
}
function issue(state, id, action) {
  enqueue(state, { id, matchId: state.matchId, action });
  advance(state, state.queue.nowUs + 1);
  return state.commandResults[id];
}
function fixture() {
  const state = newMatch('tusk', 47);
  state.queue.pending = [];
  state.inventory = [];
  const hero = newHero('H067');
  hero.level = 20; hero.points = 20;
  hero.natural = { STR: 100, AGI: 100, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId: 'H067', radius: 72, population: 20,
    qualification: null, pending: null, hero, autoModes: { A268: false, A269: false, A270: false },
    life: { hp: 1600, maximum: 1600, staticMaximum: 1600, lastUs: 0, regen: 0 } };
  state.structures = [tower]; state.nextId = 2000;
  const enemy = (id, x, y = 0, unitId = 'm001', abilities = []) => ({ ...map.worker,
    x: tower.x + x, y: tower.y + y, id, unitId, layer: 'ground',
    hp: 1e8, maxHp: 1e8, mana: 0, armor: 0, points: 1, speed: 0, radius: 2,
    initialOverlaps: [], abilities, wave: 1, previousWaypoint: null, waypoint: map.entryWaypoint });
  return { state, tower, enemy };
}
function cast(state, skillId, point) {
  const outcome = issue(state, skillId + state.queue.nowUs, { type: 'cast-hero', towerId: 900, skillId, point });
  assert.equal(outcome.ok, true, JSON.stringify(outcome));
  const windup = state.queue.pending.find(event => event.payload.type === 'hero-spell');
  assert.ok(windup);
  advance(state, windup.dueUs);
}

test('Frozen Sigil has no immediate packet, deals ten physical pulses at the closed 500 radius and expires after the final amplified pulse',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A269=1;
  state.enemies=[enemy(950,500),enemy(951,500.01),enemy(952,499,0,'m001',['Amim'])];
  cast(state,'A269');const start=state.queue.nowUs;
  assert.equal(state.recentHits,undefined);
  advance(state,start+1000000);
  assert.equal(state.recentHits.length,2);
  assert.ok(Math.abs(state.recentHits[0].amount-600*1.4*1.05*1.06*1.05*1.1)<1e-6);
  const restored=structuredClone(state);
  advance(restored,start+9000000);assert.ok(restored.structures[0].frozenSigil);
  advance(restored,start+10000000);
  assert.equal(restored.recentHits.length,20);
  assert.equal(restored.structures[0].frozenSigil,undefined);
  assert.equal(restored.enemies[1].hp,1e8);
  assert.ok(Math.abs(restored.recentHits.at(-1).amount-600*1.4*1.05*1.06*1.05*1.1)<1e-6);
});
test('Frozen Sigil reads current rank and survives skin remapping, then recycling cancels all pending pulses',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A269=1;
  cast(state,'A269');advance(state,state.queue.nowUs+100001);
  const timer=tower.frozenSigil.timerId;
  const sigil=structuredClone(tower.frozenSigil);
  assert.equal(sigil.visual,'b196');assert.equal(sigil.x,tower.x);assert.equal(sigil.y,tower.y);
  assert.equal(issue(state,'skin',{type:'choose-skin',towerId:900,choice:'S502'}).ok,true);
  assert.equal(tower.templateId,'G094');assert.equal(tower.hero.ranks.A276,1);assert.equal(tower.hero.ranks.A269,undefined);
  assert.equal(tower.frozenSigil.timerId,timer);
  assert.deepEqual(tower.frozenSigil,sigil); // Existing summoned appearance stays at its cast-time form.
  assert.equal(issue(state,'learn',{type:'learn-skill',towerId:900,skillId:'A276'}).ok,true);
  state.enemies=[enemy(950,500)];
  advance(state,state.queue.pending.find(e=>e.payload.type==='frozen-sigil').dueUs);
  assert.ok(Math.abs(state.recentHits.at(-1).amount-1000*1.4*1.1*1.084*1.05*1.1)<1e-6);
  assert.equal(issue(state,'recycle',{type:'recycle-tower',towerId:900}).ok,true);
  assert.ok(state.queue.pending.every(e=>e.payload.type!=='frozen-sigil'));
});
test('Replacing a cooled-down Sigil keeps one timer and restarts a full ten-second duration',()=>{
  const {state,tower}=fixture();tower.hero.ranks.A269=1;
  cast(state,'A269');const first=tower.frozenSigil.timerId;
  advance(state,state.queue.nowUs+1000000);tower.heroSpellReady.A269=state.queue.nowUs;
  cast(state,'A269');
  assert.notEqual(tower.frozenSigil.timerId,first);
  assert.equal(tower.frozenSigil.untilUs,state.queue.nowUs+10000000);
  assert.equal(state.queue.pending.filter(e=>e.payload.type==='frozen-sigil').length,1);
});

test('Ice Shards checks before movement and hits every target in the closed source circle, including magic immune units',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A268=2;
  state.enemies=[enemy(950,200),enemy(951,199,0,'m001',['Amim']),enemy(952,200.01)];
  cast(state,'A268',{x:tower.x+300,y:tower.y});
  advance(state,state.queue.nowUs+50000);
  assert.equal(tower.iceShards,undefined);
  assert.equal(state.recentHits.length,2);
  for(const hit of state.recentHits)assert.ok(Math.abs(hit.amount-200*1.4*1.06*1.05*1.1)<1e-6);
  assert.equal(state.enemies[2].hp,1e8);
  const wall=state.iceBarriers[0];assert.equal(wall.points.length,7);
  assert.equal(wall.x,tower.x);assert.equal(wall.points[0].x,tower.x+250);
});

test('Ice Shards restores its 15-step flight, then the barrier delivers five closed-radius physical ticks and expires',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A268=1;
  cast(state,'A268',{x:tower.x+300,y:tower.y});const start=state.queue.nowUs;
  advance(state,start+300000);assert.equal(tower.iceShards.step,6);
  assert.equal(tower.iceShards.x,tower.x+600);
  const restored=structuredClone(state);advance(restored,start+750000);
  assert.equal(restored.structures[0].iceShards.x,tower.x+1500);
  advance(restored,start+800000);const wall=restored.iceBarriers[0];
  assert.equal(wall.x,tower.x+1500);assert.equal(wall.untilUs,start+5800000);
  restored.enemies=[enemy(950,2000),enemy(951,2000.01)];
  advance(restored,wall.untilUs);
  assert.equal(restored.recentHits.length,5);
  assert.ok(Math.abs(restored.recentHits[0].amount-500*1.4*1.06*1.05*1.1)<1e-6);
  assert.equal(restored.enemies[1].hp,1e8);
  assert.equal(restored.iceBarriers.length,0);
  assert.ok(restored.queue.pending.every(e=>e.payload.type!=='ice-barrier'));
});

test('Seven ice footprints block actual placement and both movement engines, then release placement at expiry',()=>{
 for(const published of [false,true]) {
  const {state,tower,enemy}=fixture();tower.x=0;tower.y=200;tower.hero.ranks.A268=1;
  const action={type:'build-worker-tower',tower:'n001',point:{x:-250,y:200}};
  assert.equal(inspectBuildPlacement(state,action).ok,true);
  state.enemies=[enemy(950,0)];cast(state,'A268',{x:tower.x-300,y:tower.y});advance(state,state.queue.nowUs+50000);
  const wall=state.iceBarriers[0], blocked=wall.points.map(buildFootprint);
  assert.equal(inspectBuildPlacement(state,action).ok,false);
  const mover=enemy(960,-80);mover.speed=200;mover.waypoint=4;state.enemies=[mover];
  const baseline=structuredClone(state);baseline.iceBarriers=[];
  for(const run of [state,baseline]) {
    scheduleEvent(run.queue,31250,{type:'movement'},31250);
    if(published)run.movementAnchorUs=run.queue.nowUs+31250;
  }
  let baselineCrossed=false;
  for(let step=0;step<40;step++)for(const run of [state,baseline]){
    const from={x:run.enemies[0].x,y:run.enemies[0].y};advance(run,run.queue.nowUs+31250);
    const clear=staticSweep(from,run.enemies[0],2,'ground',blocked);
    if(run===state)assert.ok(clear,'active barrier crossed');else if(!clear)baselineCrossed=true;
  }
  assert.ok(baselineCrossed,'control route must cross the future barrier footprint');
  advance(state,wall.untilUs);
  assert.equal(inspectBuildPlacement(state,action).ok,true);
 }
});

test('Recycling cancels an in-flight shard but an already created independent barrier continues and cleans itself up',()=>{
  for(const exploded of [false,true]){
    const {state,tower,enemy}=fixture();tower.hero.ranks.A268=1;
    if(exploded)state.enemies=[enemy(950,0)];
    cast(state,'A268',{x:tower.x+300,y:tower.y});
    if(exploded)advance(state,state.queue.nowUs+50000);
    assert.equal(issue(state,'recycle',{type:'recycle-tower',towerId:900}).ok,true);
    assert.ok(state.queue.pending.every(e=>e.payload.type!=='ice-shards'));
    if(exploded){
      const barrier=state.iceBarriers[0];state.enemies=[enemy(951,400)];
      const start=state.queue.nowUs;advance(state,start+1000000);
      assert.ok(state.enemies[0].hp<1e8);
      advance(state,barrier.untilUs);
      assert.equal(state.iceBarriers.length,0);
    }else{
      advance(state,state.queue.nowUs+1000000);
      assert.equal(state.iceBarriers,undefined);
    }
  }
});

test('Tusk comes from its actual i602 opening offer and keeps its learned skill after construction and restore', () => {
  let state;
  for (let seed = 1; seed <= 200; seed++) {
    const next = newMatch('phoenix-opening', seed);
    if (next.openingCandidates.includes('i602')) { state = next; break; }
  }
  assert.ok(state);
  const starter = state.inventory.find(item => item.itemId === 'i004');
  assert.equal(issue(state, 'pack', { type: 'use-item', itemId: starter.id }).ok, true);
  const chosen = issue(state, 'choose', { type: 'choose-opening', card: 'i602' });
  const built = issue(state, 'build', { type: 'build-card', cardId: chosen.createdId, point: { x: -288, y: -160 } });
  assert.equal(built.ok, true);
  advance(state, state.queue.nowUs + 1000000);
  state = structuredClone(state);
  const tower = state.structures.find(unit => unit.id === built.createdId);
  assert.equal(tower.templateId, 'H067');
  assert.equal(issue(state, 'learn', { type: 'learn-skill', towerId: tower.id, skillId: 'A268' }).ok, true);
});


function weaponHit(state,tower,targetId,raw=100){
  const target=state.enemies.find(e=>e.id===targetId);
  scheduleEvent(state.queue,1,{type:'weapon-impact',travelUs:0,shot:{
    towerId:tower.id,targetId,sourceTemplate:tower.templateId,weapon:{...weapons[tower.templateId][0],kind:'normal',homing:false},
    raw,point:{x:tower.x,y:tower.y},destination:{x:target.x,y:target.y}
  }});
  advance(state,state.queue.nowUs+1);
}

test('Walrus Punch arms a saved guaranteed-hit critical, consumes once, lifts for 80 ticks, then slows for two seconds',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;
  cast(state,'A270');const castAt=state.queue.nowUs;
  assert.equal(tower.heroSpellReady.A270,castAt+10000000);
  const restored=structuredClone(state),caster=restored.structures[0];
  restored.enemies=[enemy(950,100)];restored.enemies[0].speed=100;restored.enemies[0].evasionUntilUs=castAt+10000000;
  weaponHit(restored,caster,950);
  const hitAt=restored.queue.nowUs;
  assert.ok(Math.abs(restored.recentHits[0].amount-100*20*1.4*1.06*1.05*1.1)<1e-6);
  assert.equal(caster.walrusPunchRank,undefined);assert.ok(restored.enemies[0].walrusLift);
  assert.equal(movementRate(restored.enemies[0]),0);
  assert.ok(restored.battleAnimations.some(e=>e.kind==='walrus-caption'));
  advance(restored,hitAt+800000);assert.equal(restored.enemies[0].walrusLift.height,800);
  advance(restored,hitAt+1600000);
  assert.equal(restored.enemies[0].walrusLift,undefined);assert.equal(movementRate(restored.enemies[0]),60);
  assert.equal(restored.enemies[0].walrusSlowUntilUs,hitAt+3600000);
  advance(restored,hitAt+3600000);assert.equal(effectiveMoveSpeed(restored.enemies[0]),100);
  assert.equal(Object.keys(restored.walrusFlights).length,0);
});

test('Walrus landing snapshots attack fields but reads current skill and current generic strength at its closed300 area',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;
  state.enemies=[enemy(950,100),enemy(951,400),enemy(952,400.01),enemy(953,399,0,'m001',['Amim'])];
  cast(state,'A270');weaponHit(state,tower,950);
  const hitAt=state.queue.nowUs;const flight=Object.values(state.walrusFlights)[0];
  assert.equal(flight.attack,170); // 30 base + 100 STR * the established 1.4 primary-attribute conversion.
  const restored=structuredClone(state);const caster=restored.structures[0];
  caster.hero.natural.STR=200;caster.hero.ranks.A270=3;
  advance(restored,hitAt+1600000);
  const landing=restored.recentHits.filter(h=>h.atUs===hitAt+1600000);
  assert.equal(landing.length,3);
  assert.ok(landing.every(h=>Math.abs(h.amount-170*28*.5*1.4*1.12*1.05*1.1)<1e-6));
  assert.equal(restored.enemies[2].hp,1e8);assert.equal(restored.enemies[1].walrusSlowUntilUs,undefined);
});

test('Walrus landing still uses the dead victim location; recycling the caster releases control without fabricating landing damage',()=>{
  for(const recycle of [false,true]){
    const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;
    state.enemies=[enemy(950,100),enemy(951,550)];cast(state,'A270');weaponHit(state,tower,950);
    const hitAt=state.queue.nowUs;advance(state,hitAt+800000);
    if(recycle){
      const hp=state.enemies[0].hp;
      assert.equal(issue(state,'recycle',{type:'recycle-tower',towerId:900}).ok,true);
      advance(state,hitAt+1600000);assert.equal(state.enemies[0].walrusLift,undefined);
      assert.equal(state.enemies[0].hp,hp);
    }else{
      state.enemies[0].x=tower.x+250;state.enemies[0].hp=0;
      assert.equal(removeDeadEnemy(state,950),true);
      advance(state,hitAt+1600000);assert.ok(state.enemies[0].hp<1e8);
    }
    assert.equal(Object.keys(state.walrusFlights).length,0);
  }
});

function seedForFourthRoll(expected){
  for(let seed=1;seed<100000;seed++){
    // Free physical critical, Fire Fist and Fire Soul precede the passive roll.
    let current=seed;for(let draw=0;draw<4;draw++)current=(Math.imul(current,1664525)+1013904223)>>>0;
    if(1+Math.floor(current/2**32*100)===expected)return seed;
  }
  throw Error('No seed for roll '+expected);
}

test('Walrus passive uses strict 7/8 and Scepter15/16 roll boundaries and the shared .6 second arming guard',()=>{
  for(const [scepter,roll,armed]of [[false,7,true],[false,8,false],[true,15,true],[true,16,false]]){
    const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;
    if(scepter)state.inventory=[{id:2001,itemId:'i310',slot:0,towerId:900,charges:0,point:{...tower}}];
    state.enemies=[enemy(950,100)];state.randomState=seedForFourthRoll(roll);
    weaponHit(state,tower,950,1);assert.equal(Boolean(tower.walrusPunchRank),armed,JSON.stringify({scepter,roll}));
    if(armed){
      weaponHit(state,tower,950,1);assert.equal(tower.walrusPunchRank,undefined);
      state.randomState=seedForFourthRoll(7);weaponHit(state,tower,950,1);assert.equal(tower.walrusPunchRank,undefined);
    }
  }
});

test('Concurrent Walrus flights keep independent control and cleanup across a snapshot',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;state.enemies=[enemy(950,100)];
  cast(state,'A270');weaponHit(state,tower,950);const firstAt=state.queue.nowUs;
  advance(state,firstAt+700000);tower.heroSpellReady.A270=state.queue.nowUs;
  cast(state,'A270');weaponHit(state,tower,950);const secondAt=state.queue.nowUs;
  assert.equal(state.enemies[0].walrusLift.tokens.length,2);
  const restored=structuredClone(state);advance(restored,firstAt+1600000);
  assert.equal(restored.enemies[0].walrusLift.tokens.length,1);assert.equal(movementRate(restored.enemies[0]),0);
  advance(restored,secondAt+1600000);assert.equal(restored.enemies[0].walrusLift,undefined);
  assert.equal(Object.keys(restored.walrusFlights).length,0);
});

test('Walrus Punch lifts magic-immune targets without applying the landing spell slow, and preserves its charge against ethereal targets',()=>{
  for(const ability of ['Amim','Aeth']){
    const {state,tower,enemy}=fixture();tower.hero.ranks.A270=1;
    state.enemies=[enemy(950,100,0,'m001',[ability])];cast(state,'A270');weaponHit(state,tower,950);
    if(ability==='Aeth'){
      assert.equal(tower.walrusPunchRank,1);assert.equal(state.recentHits,undefined);assert.equal(state.walrusFlights,undefined);
    }else{
      assert.ok(state.enemies[0].walrusLift);const start=state.queue.nowUs;
      advance(state,start+1600000);assert.equal(state.enemies[0].walrusLift,undefined);
      assert.equal(state.enemies[0].walrusSlowUntilUs,undefined);assert.equal(state.recentHits.length,2);
    }
  }
});
