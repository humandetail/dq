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
  const state = newMatch('phoenix', 47);
  state.queue.pending = [];
  state.inventory = [];
  const hero = newHero('H065');
  hero.level = 20; hero.points = 20;
  hero.natural = { STR: 100, AGI: 100, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId: 'H065', radius: 72, population: 20,
    qualification: null, pending: null, hero, autoModes: { A258: false, A259: false, A260: false },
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

test('Phoenix comes from its actual i600 opening offer and keeps its innate bloodline after construction and restore', () => {
  let state;
  for (let seed = 1; seed <= 200; seed++) {
    const next = newMatch('phoenix-opening', seed);
    if (next.openingCandidates.includes('i600')) { state = next; break; }
  }
  assert.ok(state);
  const starter = state.inventory.find(item => item.itemId === 'i004');
  assert.equal(issue(state, 'pack', { type: 'use-item', itemId: starter.id }).ok, true);
  const chosen = issue(state, 'choose', { type: 'choose-opening', card: 'i600' });
  const built = issue(state, 'build', { type: 'build-card', cardId: chosen.createdId, point: { x: -288, y: -160 } });
  assert.equal(built.ok, true);
  advance(state, state.queue.nowUs + 1000000);
  state = structuredClone(state);
  const tower = state.structures.find(unit => unit.id === built.createdId);
  assert.equal(tower.templateId, 'H065');
  assert.equal(issue(state, 'learn', { type: 'learn-skill', towerId: tower.id, skillId: 'A258' }).ok, true);
});

test('Phoenix Blood adds six permanent maximum life for owner and summoned kills without healing the gained maximum', () => {
  const { state, tower, enemy } = fixture();
  state.enemies = [enemy(950, 100), enemy(951, 100)];
  state.enemies[0].hp = 0;
  assert.equal(removeDeadEnemy(state, 950, 900), true);
  assert.equal(tower.lifeOffset, 6);
  assert.equal(tower.life.maximum, 1606);
  assert.equal(tower.life.hp, 1600);
  const restored = structuredClone(state);
  restored.enemies[0].hp = 0;
  assert.equal(removeDeadEnemy(restored, 951, 1500, 900), true);
  assert.equal(restored.structures[0].lifeOffset, 12);
  assert.equal(restored.structures[0].life.maximum, 1612);
});

test('Fire Spirits preserve actual life spent across restore, arrive after twenty travel steps and one completion tick, and heal current maximum', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks.A258 = 6;
  state.enemies = [enemy(950, 800), enemy(951, 800.01)];
  cast(state, 'A258', { x: tower.x + 300, y: tower.y });
  assert.equal(tower.life.hp, 1440);
  assert.equal(tower.fireSpirits.lifeCost, 160);
  const committed = state.queue.nowUs;
  tower.lifeOffset = 1000;
  const restored = structuredClone(state);
  advance(restored, committed + 600000);
  assert.equal(restored.structures[0].fireSpirits.step, 20);
  assert.equal(restored.recentHits, undefined);
  advance(restored, committed + 630000);
  assert.equal(restored.structures[0].fireSpirits, undefined);
  assert.ok(Math.abs(restored.enemies[0].hp - (1e8 - 160 * 6 * .8 * 1.1 * 1.05 * 1.1)) < 1e-6);
  assert.equal(restored.enemies[1].hp, 1e8);
  assert.ok(Math.abs(restored.structures[0].life.hp - (1440 + 10.25 * .63 + 2600 * .2)) < 1e-6);
});

test('manual Fire Spirits with inadequate life commit native mana and cooldown but do not spend life or create spirits', () => {
  const { state, tower } = fixture();
  tower.hero.ranks.A258 = 1;
  tower.life.hp = 160;
  cast(state, 'A258', { x: tower.x + 300, y: tower.y });
  assert.equal(tower.life.hp, 160);
  assert.equal(tower.fireSpirits, undefined);
  // Native birth mana is 100, plus the fixture's INT delta from H065's 17;
  // the 0.3-second windup regenerates mana after paying the 40-point cost.
  assert.ok(Math.abs(tower.mana - (100 + (100 - 17) * 12 - 40 + 3.01 * .3)) < 1e-8);
  assert.equal(tower.heroSpellReady.A258, state.queue.nowUs + 8000000);
});

test('Sun Ray uses eight separate 150-radius samples, preserving overlaps and the dedicated current-life formula', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks.A259 = 2;
  state.enemies = [enemy(950, 180, 150), enemy(951, 180, 150.01), enemy(952, 270), enemy(953, 180, -150, 'm503', ['N534'])];
  cast(state, 'A259', { x: tower.x + 1000, y: tower.y });
  const committed = state.queue.nowUs;
  assert.equal(activeHeroSkill(tower, 'A259'), 'A261');
  assert.equal(attackRange(state, tower), 0);
  for (const enemy of state.enemies) { enemy.hp = 100000; enemy.maxHp = 100000; }
  const restored = structuredClone(state);
  advance(restored, committed + 100000);
  const hit = hp => (hp - ((160 + 400) / 10 + hp * (3 + 1 + .16) / 1000) * 1.05 * 1.05 * 1.1);
  assert.ok(Math.abs(restored.enemies[0].hp - hit(100000)) < 1e-6);
  assert.equal(restored.enemies[1].hp, 100000);
  assert.ok(Math.abs(restored.enemies[2].hp - hit(hit(100000))) < 1e-6);
  const boss = 100000 - (56 + 100000 * .00416 * .1) * 1.05 * 1.05 * 1.1 * 1.1;
  assert.ok(Math.abs(restored.enemies[3].hp - boss) < 1e-6);
  assert.equal(restored.recentHits.length, 4);
  assert.equal(restored.structures[0].life.hp, 1584);
});

test('Sun Ray stops at ten percent life, and its actual stop action restores range and prevents later damage', () => {
  for (const stop of ['life', 'action']) {
    const { state, tower, enemy } = fixture();
    tower.hero.ranks.A259 = 1;
    cast(state, 'A259', { x: tower.x + 1000, y: tower.y });
    if (stop === 'life') { tower.life.hp = 160; tower.life.regen = 0; }
    else assert.equal(issue(state, 'stop', { type: 'cast-hero', towerId: 900, skillId: 'A261' }).ok, true);
    state.enemies = [enemy(950, 180)];
    advance(state, state.queue.nowUs + 1000000);
    assert.equal(tower.sunRay, undefined);
    assert.equal(attackRange(state, tower), 1200);
    assert.equal(state.recentHits, undefined);
    assert.ok(state.queue.pending.every(event => event.payload.type !== 'phoenix-ray'));
  }
});

test('Sun Ray accepts a distant focus target and turns gradually rather than snapping the eight samples', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks.A259 = 1;
  cast(state, 'A259', { x: tower.x + 1000, y: tower.y });
  state.enemies = [enemy(950, 0, 1000)];
  assert.equal(issue(state, 'focus', { type: 'focus-target', towerId: 900, targetId: 950 }).ok, true);
  const due = state.queue.pending.find(event => event.payload.type === 'phoenix-ray').dueUs;
  advance(state, due);
  assert.ok(Math.abs(tower.sunRay.angle - .096) < 1e-12);
  assert.equal(state.recentHits, undefined);
});

test('Supernova interrupts Ray, preserves five source pulses over exactly four seconds, rebirths and resets only the two specified skills', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks = { A258: 1, A259: 1, A260: 3 };
  cast(state, 'A259', { x: tower.x + 1000, y: tower.y });
  advance(state, state.queue.nowUs + 100001);
  state.enemies = [enemy(950, 800), enemy(951, 800.01), enemy(952, 799, 0, 'm001', ['Amim'])];
  cast(state, 'A260');
  const committed = state.queue.nowUs;
  const hpAfterFirstPulse = state.enemies[0].hp;
  assert.equal(tower.sunRay, undefined);
  assert.equal(tower.supernova.visual, 'b186');
  assert.equal(tower.supernova.pulses, 1);
  assert.equal(tower.heroCastUntilUs, committed + 4000000);
  const restored = structuredClone(state);
  advance(restored, committed + 4000000);
  const phoenix = restored.structures[0];
  assert.equal(phoenix.supernova, undefined);
  assert.equal(restored.recentHits.filter(hit => hit.atUs >= committed).length, 10);
  assert.ok(Math.abs(restored.enemies[0].hp - (hpAfterFirstPulse - 1600 * 1.05 * 1.05 * 1.1 * 4)) < 1e-6);
  assert.equal(restored.enemies[0].stunUntilUs, restored.queue.nowUs + 2000000);
  assert.equal(restored.enemies[2].stunUntilUs, undefined);
  assert.equal(phoenix.life.hp, phoenix.life.maximum);
  assert.equal(phoenix.mana, phoenix.manaMaximum);
  assert.equal(phoenix.heroSpellReady.A258, restored.queue.nowUs);
  assert.equal(phoenix.heroSpellReady.A259, restored.queue.nowUs);
  assert.equal(phoenix.heroSpellReady.A260, committed + 18000000);
});

test('Ice Phoenix remaps Supernova and learning, keeps existing timers and removes only the original-unit ray range penalty', () => {
  const { state, tower } = fixture();
  tower.hero.ranks.A259 = 1;
  assert.equal(issue(state, 'learn', { type: 'learn-skill', towerId: 900, skillId: 'A260' }).ok, true);
  cast(state, 'A259', { x: tower.x + 1000, y: tower.y });
  advance(state, state.queue.nowUs + 100001);
  const timer = tower.sunRay.timerId;
  assert.equal(issue(state, 'skin', { type: 'choose-skin', towerId: 900, choice: 'S472' }).ok, true);
  assert.equal(tower.templateId, 'G089');
  assert.equal(tower.hero.ranks.A260, undefined);
  assert.equal(tower.hero.ranks.A263, 1);
  assert.equal(tower.sunRay.timerId, timer);
  assert.equal(attackRange(state, tower), 1200);
  assert.equal(issue(state, 'learn-ice', { type: 'learn-skill', towerId: 900, skillId: 'A263' }).ok, true);
  assert.equal(tower.hero.ranks.A263, 2);
  assert.equal(issue(state, 'stop', { type: 'cast-hero', towerId: 900, skillId: 'A261' }).ok, true);
  cast(state, 'A263');
  assert.equal(tower.supernova.visual, 'b187');
  assert.equal(tower.heroSpellReady.A263, state.queue.nowUs + 20000000);
});

test('recycling cancels each Phoenix timer and does not deliver a late burst, heal or rebirth', () => {
  for (const skillId of ['A258', 'A259', 'A260']) {
    const { state, tower, enemy } = fixture();
    tower.hero.ranks[skillId] = 1;
    cast(state, skillId, skillId === 'A260' ? undefined : { x: tower.x + 300, y: tower.y });
    assert.equal(issue(state, 'recycle', { type: 'recycle-tower', towerId: 900 }).ok, true);
    state.enemies = [enemy(950, 300)];
    advance(state, state.queue.nowUs + 10000000);
    assert.equal(state.structures.length, 0);
    assert.equal(state.recentHits, undefined);
    assert.ok(state.queue.pending.every(event => !event.payload.type.startsWith('phoenix-')));
  }
});
