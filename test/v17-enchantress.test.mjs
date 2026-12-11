import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { map } from '../src/game/m2/map.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { activeHeroSkill, attackRange, drain, enqueue, newMatch, removeDeadEnemy } from '../src/game/m2/match.ts';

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
  const state = newMatch('enchantress', 47);
  state.queue.pending = [];
  state.inventory = [];
  const hero = newHero('H066');
  hero.level = 20; hero.points = 20;
  hero.natural = { STR: 100, AGI: 100, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId: 'H066', radius: 72, population: 20,
    qualification: null, pending: null, hero, autoModes: { A265: false },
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

test('Nature’s Attendants deals ten pulses and retains its amplifier for the complete tooltip ten seconds across restore', () => {
  const {state,tower,enemy}=fixture();
  tower.hero.ranks.A265=1;
  state.enemies=[enemy(950,400),enemy(951,400.01),enemy(952,399,0,'m001',['Amim'])];
  cast(state,'A265');
  const start=state.queue.nowUs;
  const first=state.recentHits.find(h=>h.skillId==='A265') ?? state.recentHits[0];
  assert.ok(Math.abs(first.amount-(150+.1*tower.manaMaximum)*.8*1.15*1.1*1.05*1.1)<1e-6);
  assert.equal(state.recentHits.length,1);
  const restored=structuredClone(state);
  advance(restored,start+9000000);
  assert.equal(restored.structures[0].naturesAid.untilUs,start+10000000);
  assert.equal(restored.recentHits.length,10);
  assert.equal(restored.enemies[1].hp,1e8);
  assert.equal(restored.enemies[2].hp,1e8);
  advance(restored,start+10000000);
  assert.equal(restored.structures[0].naturesAid,undefined);
});
test('Untouchable adds eight maximum mana and level-based current mana per credited owner or summon kill',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A266=6;
  tower.hero.ranks.A265=1;cast(state,'A265');
  tower.mana=100;const maximum=tower.manaMaximum;
  state.enemies=[enemy(950,100),enemy(951,100)];state.enemies[0].hp=0;
  assert.equal(removeDeadEnemy(state,950,900),true);
  assert.equal(tower.manaMaximum,maximum+8);assert.equal(tower.mana,130);
  const restored=structuredClone(state);restored.enemies[0].hp=0;
  assert.equal(removeDeadEnemy(restored,951,1500,900),true);
  assert.equal(restored.structures[0].manaMaximum,maximum+16);
  assert.equal(restored.structures[0].mana,160);
});
test('Impetus uses a real paid projectile, impact-time mana and capped distance, with tooltip rank-six divisor',()=>{
  const {state,tower,enemy}=fixture();tower.hero.ranks.A267=6;
  state.enemies=[enemy(950,500)];
  assert.equal(issue(state,'orb',{type:'cast-flame-arrow',towerId:900,targetId:950}).ok,true);
  scheduleEvent(state.queue,1,{type:'weapon-ready',towerId:900});advance(state,state.queue.nowUs+1);
  advance(state,state.queue.pending.find(e=>e.payload.type==='weapon-fire').dueUs);
  const impact=state.queue.pending.find(e=>e.payload.type==='weapon-impact');
  assert.equal(impact.payload.shot.impetusPaid,true);
  const restored=structuredClone(state);const caster=restored.structures[0];
  caster.mana=800;caster.manaRegen=0;restored.enemies[0].x=caster.x+2100;
  advance(restored,impact.dueUs+2000000);
  const hit=restored.recentHits.find(h=>Math.abs(h.amount-2000*.8*1.1*1.05*1.1)<1e-6);
  assert.ok(hit,JSON.stringify(restored.recentHits));
  assert.ok(Math.abs(hit.amount-2000*.8*1.1*1.05*1.1)<1e-6);
});
test('Skin remaps both skills without losing an active Attendants timer, and recycling cancels it',()=>{
  const {state,tower}=fixture();tower.hero.ranks={A265:2,A266:3,A267:6};
  cast(state,'A265');advance(state,state.queue.nowUs+100001);
  const timer=tower.naturesAid.timerId;
  assert.equal(issue(state,'skin',{type:'choose-skin',towerId:900,choice:'S492'}).ok,true);
  assert.equal(tower.templateId,'G093');assert.equal(tower.hero.ranks.A273,2);assert.equal(tower.hero.ranks.A274,6);
  assert.equal(tower.hero.ranks.A265,undefined);assert.equal(tower.naturesAid.timerId,timer);
  advance(state,state.queue.nowUs+1000000);
  assert.equal(issue(state,'recycle',{type:'recycle-tower',towerId:900}).ok,true);
  assert.ok(state.queue.pending.every(e=>e.payload.type!=='natures-aid'));
});

test('Enchantress comes from its actual i601 opening offer and keeps its learned skill after construction and restore', () => {
  let state;
  for (let seed = 1; seed <= 200; seed++) {
    const next = newMatch('phoenix-opening', seed);
    if (next.openingCandidates.includes('i601')) { state = next; break; }
  }
  assert.ok(state);
  const starter = state.inventory.find(item => item.itemId === 'i004');
  assert.equal(issue(state, 'pack', { type: 'use-item', itemId: starter.id }).ok, true);
  const chosen = issue(state, 'choose', { type: 'choose-opening', card: 'i601' });
  const built = issue(state, 'build', { type: 'build-card', cardId: chosen.createdId, point: { x: -288, y: -160 } });
  assert.equal(built.ok, true);
  advance(state, state.queue.nowUs + 1000000);
  state = structuredClone(state);
  const tower = state.structures.find(unit => unit.id === built.createdId);
  assert.equal(tower.templateId, 'H066');
  assert.equal(issue(state, 'learn', { type: 'learn-skill', towerId: tower.id, skillId: 'A265' }).ok, true);
});

