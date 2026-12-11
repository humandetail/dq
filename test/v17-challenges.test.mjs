import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { newMatch, enqueue, drain, removeDeadEnemy } from '../src/game/m2/match.ts';
import { challengeFamilyCount, challengeTemplates } from '../src/game/m2/shops.ts';
import { items } from '../src/game/m2/content.ts';

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === 'pending') {}
}
function reserve(state, unitId, id = unitId) {
  enqueue(state, { id, matchId: state.matchId, action: { type: 'reserve-challenge', unitId } });
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.commandResults[id].ok, true, JSON.stringify(state.commandResults[id]));
  return state.commandResults[id].createdId;
}
function fixture(stage = 0, family = 0) {
  const state = newMatch('v17-challenges', 47);
  state.queue.pending = [];
  state.challengeShopOpen = true;
  state.challengeStages = Array(challengeFamilyCount).fill(0);
  state.challengeStages[family] = stage;
  return state;
}
function kill(state, enemy) {
  enemy.hp = 0;
  assert.equal(removeDeadEnemy(state, enemy.id), true);
}

test('all ten challenge families have three source templates and a defined final reward', () => {
  assert.equal(challengeFamilyCount, 10);
  assert.equal(challengeTemplates.length, 30);
  for (const template of challengeTemplates) {
    assert.ok(items.has(template.rewardItem), template.rewardItem);
    assert.ok([template.hp, template.mana, template.armor, template.radius, template.speed, template.points].every(Number.isFinite), template.unitId);
    assert.equal(template.layer, 'ground');
    assert.ok(template.interval > 0);
  }
  assert.equal(challengeTemplates[0].name, '树精卫士');
});

for (const template of challengeTemplates) test(`${template.unitId} reserves, survives a snapshot, spawns and rewards only after the full group dies`, () => {
  let state = fixture(template.stage, template.family);
  const before = { gold: state.gold, wood: state.lumber, activity: state.activityScore ?? 0 };
  const challengeId = reserve(state, template.unitId);
  assert.equal(state.challengeStages.length, 10);
  assert.equal(state.challengeStages[template.family], template.stage + 1);
  const reservedAt = state.queue.nowUs;
  assert.equal(state.challengeReadyUs - reservedAt, 168000000, 'both permanently unlocked challenge entitlements reduce 240 seconds by 30%');
  const first = reservedAt + Math.round((10 + template.interval) * 1000000);
  state = structuredClone(state);
  advance(state, first - 1);
  assert.equal(state.enemies.length, 0);
  for (let batch = 0; batch < template.count; batch++) {
    advance(state, first + Math.round(batch * template.interval * 1000000));
    const enemy = state.enemies.find(enemy => enemy.challengeId === challengeId);
    assert.ok(enemy, template.unitId);
    assert.equal(enemy.unitId, template.unitId);
    assert.equal(enemy.hp, template.hp);
    assert.equal(enemy.points, template.points);
    kill(state, enemy);
    if (batch < template.count - 1) {
      assert.equal(state.gold, before.gold);
      assert.equal(state.lumber, before.wood);
      assert.equal(state.challengeStock, undefined);
    }
  }
  assert.equal(state.challenges[challengeId], undefined);
  assert.equal(state.activityScore ?? 0, before.activity);
  if (template.stage === 0) assert.equal(state.gold, before.gold + 3000);
  if (template.stage === 1) assert.equal(state.lumber, before.wood + 300);
  if (template.stage === 2) assert.deepEqual(state.challengeStock, { [template.rewardItem]: 1 });
});

test('normal and fast challenges retain their distinct shared cooldowns after the free entitlements', () => {
  for (const [mode, cooldown] of [['normal', 168000000], ['fast', 84000000]]) {
    const state = fixture();
    state.mode = { mode, level: 1, continuation: 'finish' };
    reserve(state, 'm501');
    assert.equal(state.challengeReadyUs - state.queue.nowUs, cooldown);
    assert.ok(enqueue(state, { id: 'blocked', matchId: state.matchId, action: { type: 'reserve-challenge', unitId: 'm511' } }));
    advance(state, state.queue.nowUs + 1);
    assert.deepEqual(state.commandResults.blocked, { ok: false, reason: 'cooldown' });
  }
});

test('a new third-tier unlock replaces the previous challenge shelf, including the new two families', () => {
  for (const unitId of ['m503', 'm593', 'm603']) {
    const template = challengeTemplates.find(template => template.unitId === unitId);
    const state = fixture(2, template.family);
    state.challengeStock = { i266: 1, i264: 1 };
    reserve(state, unitId);
    advance(state, state.queue.nowUs + 10100000);
    kill(state, state.enemies[0]);
    assert.deepEqual(state.challengeStock, { [template.rewardItem]: 1 });
  }
});

test('wave 54 cancels remaining batches and clears new-family enemies and reward stock across restore', () => {
  const state = fixture(2, 8);
  reserve(state, 'm593');
  state.challengeStock = { i336: 1 };
  advance(state, state.queue.nowUs + 10100000);
  assert.equal(state.enemies[0].unitId, 'm593');
  state.challengeReadyUs = 0;
  state.challengeStages[2] = 0;
  const next = reserve(state, 'm521');
  assert.equal(state.challenges[next].remaining, 12);
  scheduleEvent(state.queue, 1, { type: 'start-wave', index: 53 });
  advance(state, state.queue.nowUs + 1);
  const restored = structuredClone(state);
  advance(restored, state.queue.nowUs + 20000000);
  assert.equal(restored.challengeShopOpen, false);
  assert.deepEqual(restored.challenges, {});
  assert.deepEqual(restored.challengeStock, {});
  assert.ok(restored.enemies.every(enemy => enemy.challengeId === undefined));
  assert.ok(restored.queue.pending.every(event => event.payload.type !== 'challenge-spawn'));
});
