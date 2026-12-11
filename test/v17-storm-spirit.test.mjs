import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { weapons } from '../src/game/m2/combat.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { newMatch, enqueue, drain, spendableScore } from '../src/game/m2/match.ts';
import { map } from '../src/game/m2/map.ts';
import { effectiveMoveSpeed } from '../src/game/m2/movement.ts';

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
  const state = newMatch('storm', 47);
  state.queue.pending = [];
  const hero = newHero('H064');
  hero.level = 20; hero.points = 20;
  hero.natural = { STR: 100, AGI: 100, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId: 'H064', radius: 72, population: 20,
    qualification: null, pending: null, hero, autoModes: { A247: false } };
  state.structures = [tower]; state.nextId = 2000;
  const enemy = (id, x, abilities = []) => ({ ...map.worker, x: tower.x + x, id, unitId: 'm001', layer: 'ground',
    hp: 1e8, maxHp: 1e8, mana: 0, armor: 0, points: 1, speed: 100, radius: 2,
    initialOverlaps: [], abilities, wave: 1 });
  return { state, tower, enemy };
}
function cast(state, skillId, point) {
  const result = issue(state, skillId + state.queue.nowUs, { type: 'cast-hero', towerId: 900, skillId, point });
  assert.equal(result.ok, true, JSON.stringify(result));
  const event = state.queue.pending.find(event => event.payload.type === 'hero-spell');
  assert.ok(event);
  advance(state, event.dueUs);
}

test('Storm is exchanged for exactly 100 score and an actual SR card, built and restored with its new identity', () => {
  let state = newMatch('storm-exchange', 47);
  const starter = state.inventory.find(item => item.itemId === 'i004');
  assert.equal(issue(state, 'pack', { type: 'use-item', itemId: starter.id }).ok, true);
  assert.equal(issue(state, 'opening', { type: 'choose-opening', card: state.openingCandidates[0] }).ok, true);
  const materialId = state.cards[0].id;
  state.startingScore = 99;
  assert.equal(issue(state, 'poor', { type: 'exchange-hero', offer: 'i544' }).reason, 'resources');
  assert.equal(state.cards[0].id, materialId);
  state.startingScore = 100;
  const offer = issue(state, 'exchange', { type: 'exchange-hero', offer: 'i544' });
  assert.equal(offer.ok, true);
  assert.equal(spendableScore(state), 0);
  assert.equal(state.cards.find(card => card.id === offer.createdId).card, 'i544');
  assert.equal(state.cards.some(card => card.id === materialId), false);
  const built = issue(state, 'build', { type: 'build-card', cardId: offer.createdId, point: { x: -288, y: -160 } });
  assert.equal(built.ok, true);
  advance(state, state.queue.nowUs + 1000000);
  state = structuredClone(state);
  const tower = state.structures.find(unit => unit.id === built.createdId);
  assert.equal(tower.templateId, 'H064');
  assert.equal(issue(state, 'learn', { type: 'learn-skill', towerId: tower.id, skillId: 'A247' }).ok, true);
  assert.equal(issue(state, 'repeat', { type: 'exchange-hero', offer: 'i544' }).reason, 'stock');
});

test('Static Remnant checks after 0.2 seconds, uses current rank, intellect and maximum mana and the closed 500 radius', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks = { A247: 1 };
  state.enemies = [enemy(950, 500), enemy(951, 500.01)];
  cast(state, 'A247');
  const committed = state.queue.nowUs;
  assert.equal(state.recentHits, undefined);
  const restored = structuredClone(state);
  restored.structures[0].hero.ranks.A247 = 6;
  advance(restored, committed + 199999);
  assert.equal(restored.recentHits, undefined);
  advance(restored, committed + 200000);
  const maxMana = restored.structures[0].manaMaximum;
  const raw = Math.trunc(9 * 100 + 600 + maxMana * .1);
  assert.ok(Math.abs(restored.enemies[0].hp - (1e8 - raw * .8 * 1.1 * 1.05 * 1.1)) < 1e-6);
  assert.equal(restored.enemies[1].hp, 1e8);
  assert.equal(restored.structures[0].stormRemnants.length, 0);
  assert.equal(restored.queue.pending.some(event => event.payload.type === 'storm-remnant'), false);
});

test('independent Static Remnants expire after 60 checks and proximity consumes one even if magic immunity blocks damage', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks.A247 = 1;
  cast(state, 'A247');
  const first = state.queue.nowUs;
  advance(state, first + 4000000);
  cast(state, 'A247');
  assert.equal(tower.stormRemnants.length, 2);
  advance(state, first + 12000000);
  assert.equal(tower.stormRemnants.length, 1);
  state.enemies = [enemy(950, 0, ['Amim'])];
  const event = state.queue.pending.find(event => event.payload.type === 'storm-remnant');
  advance(state, event.dueUs);
  assert.equal(tower.stormRemnants.length, 0);
  assert.equal(state.enemies[0].hp, 1e8);
});

test('Overload arms without stacking, releases once with current mana and adds a 1.5 second 80% slow at the closed 350 radius', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks = { A247: 1, A248: 3 };
  cast(state, 'A247');
  advance(state, state.queue.nowUs + 4000000);
  cast(state, 'A247');
  assert.equal(tower.overload, true);
  state.enemies = [enemy(950, 800), enemy(951, 1150), enemy(952, 1150.01)];
  tower.manaRegen = 0;
  const expected = Math.trunc(3 * (300 + .05 * tower.mana)) * .8 * 1.1 * 1.05 * 1.1;
  const shot = { towerId: tower.id, targetId: 950, sourceTemplate: tower.templateId,
    weapon: { ...weapons.H064[0], kind: 'normal' }, raw: 1, point: { ...tower }, destination: { ...state.enemies[0] } };
  scheduleEvent(state.queue, 1, { type: 'weapon-impact', shot });
  advance(state, state.queue.nowUs + 1);
  assert.equal(tower.overload, undefined);
  assert.ok(Math.abs(state.enemies[1].hp - (1e8 - expected)) < 1e-6);
  assert.equal(state.enemies[2].hp, 1e8);
  assert.ok(Math.abs(effectiveMoveSpeed(state.enemies[0]) - 20) < 1e-6);
  const until = state.enemies[0].overloadSlowUntilUs;
  const hp = state.enemies[1].hp;
  scheduleEvent(state.queue, 1, { type: 'weapon-impact', shot });
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.enemies[1].hp, hp);
  const restored = structuredClone(state);
  advance(restored, until);
  assert.equal(restored.enemies[0].overloadSlowUntilUs, undefined);
  assert.equal(effectiveMoveSpeed(restored.enemies[0]), 100);
});

test('Ball Lightning pays startup and per-step mana, hits once, respects the closed 200 radius and truncates its path to 100-unit blocks', () => {
  const { state, tower, enemy } = fixture();
  tower.hero.ranks = { A249: 1, A248: 1 };
  state.enemies = [enemy(950, 0), enemy(951, 200), enemy(952, 200.01), enemy(953, 300), enemy(954, 400)];
  const origin = { x: tower.x, y: tower.y };
  cast(state, 'A249', { x: tower.x + 249, y: tower.y });
  const birthMana = 100 + (100 - 38) * 12;
  assert.ok(Math.abs(tower.mana - (birthMana - 40 - .05 * tower.manaMaximum + 3.01 * .3)) < 1e-8);
  assert.equal(tower.ballLightning.total, 4);
  assert.equal(tower.overload, true);
  const event = state.queue.pending.find(event => event.payload.type === 'ball-lightning');
  tower.manaRegen = 0;
  const before = tower.mana;
  advance(state, event.dueUs);
  assert.equal(tower.mana, before - 13 - .005 * tower.manaMaximum);
  assert.equal(tower.x, origin.x + 50);
  assert.deepEqual(tower.ballLightning.hit, [950, 951]);
  assert.equal(state.enemies[2].hp, 1e8);
  const restored = structuredClone(state);
  advance(restored, event.dueUs + event.periodUs * 4);
  assert.equal(restored.structures[0].ballLightning, undefined);
  assert.equal(restored.structures[0].x, origin.x + 200);
  assert.equal(restored.enemies[0].hp, 1e8 - 750 * .8 * 1.1 * 1.05 * 1.1);
  assert.equal(restored.enemies[3].hp, 1e8 - 1500 * .8 * 1.1 * 1.05 * 1.1);
  assert.equal(restored.enemies[4].hp, 1e8);
});

test('Ball Lightning rejects insufficient startup mana and stops at its actual position when flight mana runs out', () => {
  const { state, tower } = fixture();
  tower.hero.ranks.A249 = 1;
  tower.mana = 99; tower.manaMaximum = 1200; tower.manaStaticMaximum = 1200; tower.manaLastUs = 0; tower.manaRegen = 0;
  const target = { x: tower.x + 600, y: tower.y };
  assert.equal(issue(state, 'poor', { type: 'cast-hero', towerId: 900, skillId: 'A249', point: target }).reason, 'resources');
  tower.mana = 1200;
  cast(state, 'A249', target);
  const event = state.queue.pending.find(event => event.payload.type === 'ball-lightning');
  tower.mana = 20; tower.manaRegen = 0;
  const x = tower.x;
  advance(state, event.dueUs + event.periodUs);
  assert.equal(tower.ballLightning, undefined);
  assert.equal(tower.x, x + 50);
  assert.ok(tower.mana >= 0 && tower.mana < 19);
});

test('Scepter creates a remnant each ten flight steps, and recycling cancels both flight and remnant timers', () => {
  const { state, tower } = fixture();
  tower.hero.ranks = { A249: 6, A247: 1 };
  state.inventory = [{ id: 920, itemId: 'i310', towerId: 900, slot: 0, charges: 0, point: { ...tower } }];
  const start = tower.x;
  cast(state, 'A249', { x: start + 1000, y: tower.y });
  const event = state.queue.pending.find(event => event.payload.type === 'ball-lightning');
  advance(state, event.dueUs + event.periodUs * 9);
  assert.equal(tower.stormRemnants.length, 1);
  assert.equal(tower.stormRemnants[0].x, start + 450);
  const saved = structuredClone(state);
  advance(saved, event.dueUs + event.periodUs * 19);
  assert.equal(saved.structures[0].stormRemnants.length, 2);
  assert.equal(issue(saved, 'recycle', { type: 'recycle-tower', towerId: 900 }).ok, true);
  assert.equal(saved.structures.length, 0);
  assert.ok(saved.queue.pending.every(event => !['ball-lightning', 'storm-remnant'].includes(event.payload.type)));
});

test('Storm skin preserves skills, grants forty unlocked attributes and uses the native skin flight and remnant', () => {
  const { state, tower } = fixture();
  tower.hero.ranks = { A247: 1, A248: 1, A249: 1 };
  assert.equal(issue(state, 'skin', { type: 'choose-skin', towerId: 900, choice: 'S462' }).ok, true);
  assert.equal(tower.templateId, 'G088');
  assert.deepEqual(tower.hero.natural, { STR: 140, AGI: 140, INT: 140 });
  cast(state, 'A247');
  assert.equal(tower.stormRemnants[0].visual, 'q073');
  advance(state, state.queue.nowUs + 100001);
  cast(state, 'A249', { x: tower.x + 200, y: tower.y });
  assert.equal(tower.ballLightning.visual, 'q072');
});
