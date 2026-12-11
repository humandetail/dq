import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import { weapons } from '../src/game/m2/combat.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { attackRange, drain, enqueue, newMatch } from '../src/game/m2/match.ts';
import { map } from '../src/game/m2/map.ts';
import descriptions from '../src/game/v17/skill-descriptions.json' with { type: 'json' };
import hotkeys from '../src/game/v17/hotkeys.json' with { type: 'json' };

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === 'pending') {}
}
function issue(state, id, action) {
  enqueue(state, { id, matchId: state.matchId, action });
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.commandResults[id].ok, true, JSON.stringify(state.commandResults[id]));
}
function fixture(templateId = 'H063') {
  const state = newMatch('sniper', 47);
  state.queue.pending = [];
  const hero = newHero(templateId);
  hero.level = 20; hero.points = 20;
  hero.natural = { STR: 100, AGI: 100, INT: 100 };
  const tower = { ...map.worker, id: 900, templateId, radius: 72, population: 20,
    qualification: null, pending: null, hero, autoModes: { A246: false } };
  state.structures = [tower];
  state.nextId = 2000;
  state.enemies = [1000, 1500, 1500.01].map((distance, index) => ({
    ...map.worker, x: tower.x + distance, id: 950 + index, unitId: 'm001', layer: 'ground',
    hp: 1e8, maxHp: 1e8, mana: 0, armor: 0, points: 1, speed: 0, radius: 2,
    initialOverlaps: [], abilities: [], wave: 1,
  }));
  return { state, tower };
}
function cast(state, rank = 1) {
  const tower = state.structures[0];
  tower.hero.ranks.A246 = rank;
  issue(state, 'snipe', { type: 'cast-hero', towerId: tower.id, skillId: 'A246', targetId: 950 });
  const windup = state.queue.pending.find(event => event.payload.type === 'hero-spell');
  advance(state, windup.dueUs);
}

test('Sniper is obtained from its actual offered opening card, constructed and learned without a template substitution', () => {
  let state;
  for (let seed = 1; seed <= 100; seed++) {
    const candidate = newMatch('sniper-opening', seed);
    if (candidate.openingCandidates.includes('i599')) { state = candidate; break; }
  }
  assert.ok(state);
  const starter = state.inventory.find(item => item.itemId === 'i004');
  issue(state, 'open', { type: 'use-item', itemId: starter.id });
  issue(state, 'choose', { type: 'choose-opening', card: 'i599' });
  const cardId = state.commandResults.choose.createdId;
  issue(state, 'build', { type: 'build-card', cardId, point: { x: -288, y: -160 } });
  const towerId = state.commandResults.build.createdId;
  advance(state, state.queue.nowUs + 1000000);
  const restored = structuredClone(state);
  const tower = restored.structures.find(unit => unit.id === towerId);
  assert.equal(tower.templateId, 'H063');
  assert.equal(tower.pending, null);
  issue(restored, 'learn', { type: 'learn-skill', towerId, skillId: 'A246' });
  assert.equal(tower.hero.ranks.A246, 1);
});

test('Take Aim learns all ranks through the command path, extends acquisition and adds its flat attack', () => {
  const { state, tower } = fixture();
  for (let rank = 1; rank <= 6; rank++) {
    issue(state, 'aim-' + rank, { type: 'learn-skill', towerId: tower.id, skillId: 'A245' });
    assert.equal(attackRange(state, tower), 1200 + 100 * rank);
    const copy = structuredClone(state);
    copy.enemies = [copy.enemies[0]];
    scheduleEvent(copy.queue, 1, { type: 'movement' });
    advance(copy, copy.queue.nowUs + 1);
    const fire = copy.queue.pending.find(event => event.payload.type === 'weapon-fire');
    assert.ok(fire);
    advance(copy, fire.dueUs);
    const shot = copy.queue.pending.find(event => event.payload.type === 'weapon-impact').payload.shot;
    // Base 29 + 1.4*100 agility + native 1d16 + Take Aim 100+50*rank.
    assert.ok(shot.raw >= 270 + 50 * rank && shot.raw <= 285 + 50 * rank, String(shot.raw));
    assert.equal(attackRange(copy, copy.structures[0]), attackRange(state, tower));
  }
});

test('Headshot adds a separate divine packet using current agility and weapon range; ordinary attacks remain', () => {
  const { state, tower } = fixture();
  tower.hero.ranks = { A244: 6, A245: 6 };
  state.enemies = [state.enemies[0]];
  const weapon = { ...weapons.H063[0], kind: 'normal' };
  for (let index = 0; index < 80; index++) {
    scheduleEvent(state.queue, 1, { type: 'weapon-impact', shot: {
      towerId: tower.id, targetId: 950, sourceTemplate: 'H063', weapon,
      raw: 1, point: { ...tower }, destination: { ...state.enemies[0] },
    } });
    advance(state, state.queue.nowUs + 1);
  }
  const heads = state.recentHits.filter(hit => hit.amount > 100);
  assert.ok(heads.length >= 10 && heads.length <= 55, String(heads.length));
  // The common damage pipeline adds 100*0.05% agility amplification to divine damage.
  assert.ok(heads.every(hit => Math.abs(hit.amount - 1890 * 1.05 * 1.1) < 1e-6), JSON.stringify(heads.map(hit => hit.amount)));
  assert.ok(state.enemies[0].hp < 1e8 - 80);
});

for (const [templateId, missile] of [['H063', 'T414'], ['G084', 'T418'], ['G113', 'T397']]) {
  test(`Assassinate ${templateId} tracks moving targets and restores its source projectile and 500-radius splash`, () => {
    const { state } = fixture(templateId);
    cast(state, 3);
    assert.equal(state.recentHits, undefined);
    assert.equal(state.queue.pending.find(event => event.payload.type === 'assassinate-projectile').payload.missile, missile);
    const committed = state.queue.nowUs;
    const saved = JSON.parse(JSON.stringify(state));
    for (const enemy of saved.enemies) enemy.x += 250;
    advance(saved, committed + 499999);
    assert.equal(saved.recentHits, undefined);
    advance(saved, committed + 500000);
    const damage = (3000 + 900) * .8 * 1.1 * 1.05 * 1.1;
    assert.ok(Math.abs(saved.enemies[0].hp - (1e8 - damage)) < 1e-6);
    assert.ok(Math.abs(saved.enemies[1].hp - (1e8 - 900 * .8 * 1.1 * 1.05 * 1.1)) < 1e-6);
    assert.equal(saved.enemies[2].hp, 1e8);
    assert.equal(saved.enemies[0].stunUntilUs, committed + 2000000);
    assert.equal(saved.queue.pending.some(event => event.payload.type === 'assassinate-projectile'), false);
  });
}

test('Assassinate cancels on a dead target and magic immunity prevents damage and splash', () => {
  for (const reason of ['removed', 'immune', 'shield']) {
    const { state } = fixture();
    cast(state);
    if (reason === 'removed') state.enemies.shift();
    if (reason === 'immune') state.enemies[0].abilities = ['Amim'];
    if (reason === 'shield') state.enemies[0].abilities = ['N535'];
    advance(state, state.queue.nowUs + 1000000);
    assert.equal(state.recentHits, undefined, reason);
  }
});

test('Assassinate automation prioritizes actual heroes and new skill instructions and hotkeys are available', () => {
  const { state, tower } = fixture();
  tower.hero.ranks.A246 = 1;
  tower.autoModes.A246 = true;
  state.enemies[1].unitId = 'H003';
  scheduleEvent(state.queue, 1, { type: 'movement' });
  advance(state, 1);
  const cast = state.queue.pending.find(event => event.payload.type === 'hero-spell');
  assert.equal(cast.payload.targetId, 951);
  assert.equal(hotkeys.A246.cast, 'r');
  assert.ok(descriptions.A244.ranks['6'].includes('敏捷x8x攻击距离/800'));
  assert.ok(descriptions.A245.ranks['6'].includes('800'));
});

test('Assassinate follows shared cooldown reduction after cast recovery', () => {
  const { state, tower } = fixture();
  state.inventory = [{ id: 920, itemId: 'i327', towerId: tower.id, slot: 0, charges: 0, point: { ...tower } }];
  cast(state);
  const end = state.queue.pending.find(event => event.payload.type === 'hero-spell-end');
  assert.ok(end);
  const prior = tower.heroSpellReady.A246;
  advance(state, end.dueUs);
  assert.equal(tower.heroSpellReady.A246 - end.dueUs, Math.round((prior - end.dueUs) * .8));
});
