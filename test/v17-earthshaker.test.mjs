import assert from 'node:assert/strict';
import { test } from 'node:test';
import { effectiveAttributes } from '../src/game/m2/combat.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { map } from '../src/game/m2/map.ts';
import { drain, enqueue, newMatch } from '../src/game/m2/match.ts';

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === 'pending') {}
}

function fixture() {
  const state = newMatch('earthshaker', 47);
  state.queue.pending = [];
  const hero = newHero('H062');
  hero.natural = { STR: 100, AGI: 0, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId: 'H062', radius: 72,
    qualification: null, pending: null, hero };
  state.structures = [tower];
  state.enemies = [500, 600, 601].map((distance, index) => ({
    ...map.worker, x: tower.x + distance, id: 950 + index, unitId: 'm001', layer: 'ground',
    hp: 100000, maxHp: 100000, mana: 0, armor: 0, points: 1, speed: 0,
    radius: 2, initialOverlaps: [], abilities: [], wave: 1,
  }));
  return { state, tower };
}

function cast(state, skillId) {
  assert.ok(enqueue(state, { id: skillId, matchId: state.matchId,
    action: { type: 'cast-hero', towerId: 900, skillId } }));
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.commandResults[skillId].ok, true);
  const event = state.queue.pending.find(event => event.payload.type === 'hero-spell');
  advance(state, event.dueUs);
}

test('Enchantment Totem empowers one attack and delayed Aftershock survives a snapshot at the closed 600 boundary', () => {
  const { state, tower } = fixture();
  tower.hero.ranks = { A241: 2, A242: 3 };
  cast(state, 'A241');
  assert.equal(tower.doomTotem.scale, 7);
  assert.equal(tower.doomTotem.untilUs, state.queue.nowUs + 14000000);
  assert.equal(state.recentHits, undefined);
  const restored = structuredClone(state);
  const due = restored.queue.pending.find(event => event.payload.type === 'earthshaker-aftershock').dueUs;
  advance(restored, due);
  assert.equal(restored.structures[0].aftershockTimer, undefined);
  assert.equal(restored.recentHits.length, 2);
  assert.ok(restored.recentHits.every(hit => hit.amount > 0));
  assert.equal(restored.enemies[0].stunUntilUs, due + 1100000);
  assert.equal(restored.enemies[1].stunUntilUs, due + 1100000);
  assert.equal(restored.enemies[2].hp, 100000);
});

for (const scepter of [false, true]) test(`Echo Slam counts bosses as five and applies ${scepter ? 'two scepter impacts' : 'one impact'}`, () => {
  const { state, tower } = fixture();
  tower.hero.ranks = { A243: 2 };
  state.enemies[1].unitId = 'm005';
  state.enemies[1].abilities = ['N534'];
  if (scepter) state.inventory = [{ id: 920, itemId: 'i310', towerId: 900, slot: 0, charges: 0, point: { ...tower } }];
  cast(state, 'A243');
  assert.equal(state.recentHits.length, scepter ? 4 : 2);
  const stats = effectiveAttributes(tower.hero, scepter ? ["i310"] : []);
  // Both free damage entitlements apply to the ordinary target; the boss
  // additionally receives the source's independent 10% boss bonus.
  const damage = stats.STR * 2 * 6 * .8 * (1 + stats.INT * .001) * 1.05 * 1.1 * (scepter ? 2 : 1);
  const expected = 100000 - damage;
  assert.ok(Math.abs(state.enemies[0].hp - expected) < 1e-7);
  assert.ok(Math.abs(state.enemies[1].hp - (100000 - damage * 1.1)) < 1e-7);
  assert.equal(state.enemies[2].hp, 100000);
});

test('Totem and Echo Slam finish cast recovery through shared cooldown reduction', () => {
  for (const skillId of ['A241', 'A243']) {
    const { state, tower } = fixture();
    tower.hero.ranks = { [skillId]: 1 };
    state.inventory = [{ id: 920, itemId: 'i327', towerId: tower.id, slot: 0, charges: 0, point: { ...tower } }];
    cast(state, skillId);
    const end = state.queue.pending.find(event => event.payload.type === 'hero-spell-end');
    assert.ok(end);
    const ready = tower.heroSpellReady[skillId];
    advance(state, end.dueUs);
    assert.equal(tower.heroSpellReady[skillId] - end.dueUs, Math.round((ready - end.dueUs) * .8));
  }
});
