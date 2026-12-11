import assert from 'node:assert/strict';
import test from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { newMatch, drain, towerDps } from '../src/game/m2/match.ts';
import { map } from '../src/game/m2/map.ts';
import { waves } from '../src/game/m2/waves.ts';
import { welfareGold } from '../src/game/m2/combat.ts';

function advance(state, atUs) {
  state.clock.targetUs = atUs;
  while (drain(state, 1000) === 'pending') {}
}
function fixture() {
  const state = newMatch('statistics', 47);
  state.queue.pending = [];
  scheduleEvent(state.queue, 1, { type: 'start-wave', index: 0 });
  advance(state, 1);
  state.queue.pending = [];
  const tower = { ...map.worker, id: 900, templateId: 'n001', radius: 72, pending: null, population: 1 };
  state.structures = [tower];
  state.enemies = [{ ...state.enemies[0], x: tower.x + 100, y: tower.y, speed: 0,
    hp: 10000, maxHp: 10000, armor: 0, abilities: [] }];
  return { state, tower };
}
function hit(state, tower, amount, sourceTemplate = tower.templateId) {
  scheduleEvent(state.queue, 1, { type: 'calldown-damage', source: tower,
    sourceTemplate, point: state.enemies[0], amount });
  advance(state, state.queue.nowUs + 1);
}

test('DPS aggregates same-time packets, counts actual HP loss, expires at one second and survives restore', () => {
  const { state, tower } = fixture();
  hit(state, tower, 100);
  const first = towerDps(state, tower.id);
  assert.ok(first > 0);
  hit(state, tower, 100, 'q045');
  assert.ok(towerDps(state, tower.id) > first);
  const restored = structuredClone(state);
  assert.equal(towerDps(restored, tower.id), towerDps(state, tower.id));
  const total = state.towerDamage[tower.id].total;
  const now = state.queue.nowUs;
  assert.equal(towerDps(state, tower.id), total); // no wall-clock time passes on pause
  advance(state, now + 1000000);
  assert.equal(towerDps(state, tower.id), 0);
  assert.equal(state.towerDamage[tower.id].total, total);
  state.enemies[0].hp = 1;
  hit(state, tower, 10000);
  assert.equal(state.towerDamage[tower.id].total, total + 1);
  assert.equal(newMatch('restart', 47).towerDamage, undefined);
});

test('welfare spawns both gold units, records effective damage and settles exactly once after 20 seconds', () => {
  const { state, tower } = fixture();
  state.enemies = [];
  scheduleEvent(state.queue, 1, { type: 'start-wave', index: 4 });
  advance(state, state.queue.nowUs + 1);
  state.queue.pending = state.queue.pending.filter(entry => ['welfare-spawn', 'welfare-end'].includes(entry.payload.type));
  advance(state, waves[4].welfareUs);
  assert.equal(state.enemies.filter(enemy => enemy.welfare).length, 1);
  advance(state, waves[4].welfareUs + 950000);
  assert.equal(state.enemies.filter(enemy => enemy.welfare).length, 2);
  state.enemies = state.enemies.filter(enemy => enemy.welfare);
  state.enemies[0].x = tower.x + 100;
  state.enemies[0].y = tower.y;
  hit(state, tower, 100);
  assert.ok(state.welfareDamage > 0);
  assert.equal(state.towerDamage[tower.id].total, state.welfareDamage);
  const damage = state.welfareDamage;
  state.overdraftPoints = 2;
  const gold = state.gold;
  const expected = welfareGold(5, damage * 1.16);
  const restored = structuredClone(state);
  advance(restored, waves[4].welfareUs + 20000000);
  advance(state, waves[4].welfareUs + 20000000);
  assert.deepEqual(state.welfareResult, restored.welfareResult);
  assert.deepEqual(state.welfareResult, { wave: 5, atUs: waves[4].welfareUs + 20000000, damage, gold: expected });
  assert.equal(state.gold, gold + expected);
  assert.equal(state.welfareDamage, 0);
  assert.equal(state.enemies.filter(enemy => enemy.welfare).length, 0);
  advance(state, state.queue.nowUs + 1000000);
  assert.equal(state.gold, gold + expected);
});

test('independent summon packets aggregate under their owning tower without depending on floating hit history', () => {
  const { state, tower } = fixture();
  const summon = { ...tower, id: 901, summon: { ownerId: tower.id, independent: true,
    attack: 0, speed: 0, green: 0, blue: 0 } };
  state.summons = [summon];
  for (let i = 0; i < 100; i++) {
    scheduleEvent(state.queue, 1, { type: 'calldown-damage', source: summon,
      sourceTemplate: tower.templateId, point: state.enemies[0], amount: 1 });
  }
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.towerDamage[901], undefined);
  assert.equal(state.towerDamage[900].samples.length, 1);
  assert.ok(Math.abs(towerDps(state, 900) - 100) < 1e-8, String(towerDps(state, 900)));
  assert.equal(state.recentHits.length, 64);
});
