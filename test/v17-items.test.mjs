import assert from 'node:assert/strict';
import { test } from 'node:test';
import { scheduleEvent } from '../src/game/event-queue.ts';
import choiceRewards from '../src/game/v17/choice-rewards.json' with { type: 'json' };
import { recipes, items, itemChargeInheritance, itemExclusions } from '../src/game/m2/content.ts';
import { mapObjects } from '../src/game/v17/catalog.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { drawMysteryStock } from '../src/game/m2/shops.ts';
import { map } from '../src/game/m2/map.ts';
import { newMatch, enqueue, drain, canMoveItem, isActiveTowerEquipment, combatAttributes, circleId, restoreHeroState } from '../src/game/m2/match.ts';

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === 'pending') {}
}
function submit(state, id, action) {
  enqueue(state, { id, matchId: state.matchId, action });
  advance(state, state.queue.nowUs + 1);
  assert.equal(state.commandResults[id].ok, true, JSON.stringify(state.commandResults[id]));
  return state.commandResults[id];
}
function fixture() {
  const state = newMatch('v17-items', 47);
  state.queue.pending = [];
  state.cards = []; state.books = []; state.inventory = [];
  const hero = newHero('H003');
  hero.natural = { STR: 100, AGI: 50, INT: 10 };
  state.structures = [
    { ...map.worker, id: 900, templateId: 'H003', radius: 72, population: 20, qualification: 'P001', pending: null, hero },
    { ...map.worker, x: map.worker.x - 200, id: 901, templateId: 'n189', radius: 72, population: 5, qualification: null, pending: null },
  ];
  const hp = Number(mapObjects.units.H003.HP) + 1500;
  state.structures[0].life = { hp, maximum: hp, staticMaximum: hp, lastUs: 0, regen: 10 };
  state.nextId = 2000;
  return state;
}
function workerItem(state, itemId, id, slot, charges = 0) {
  const item = { id, itemId, slot, charges, point: { ...map.worker } };
  state.inventory.push(item); return item;
}

for (const [itemId, unlockWave] of [['i299', 19], ['i298', 21]]) {
  test(`${itemId} arrives at wave ${unlockWave} instead of occupying an opening slot, and survives restoration once`, () => {
    let state = newMatch(`deferred-${itemId}`, 47);
    assert.equal(state.inventory.some(item => item.itemId === 'i299' || item.itemId === 'i298'), false);
    state.queue.pending = [];
    scheduleEvent(state.queue, 1, { type: 'start-wave', index: unlockWave - 2 });
    advance(state, 1);
    assert.equal(state.inventory.some(item => item.itemId === itemId), false);
    // Isolate wave delivery from combat, preserving the real start-wave handler.
    state.queue.pending = [];
    state.enemies = [];
    scheduleEvent(state.queue, 1, { type: 'start-wave', index: unlockWave - 1 });
    state = JSON.parse(JSON.stringify(state));
    restoreHeroState(state);
    advance(state, 2);
    const gift = state.inventory.find(item => item.itemId === itemId);
    assert.ok(gift);
    assert.equal(gift.towerId, circleId);
    assert.notEqual(gift.slot, null);
    state = JSON.parse(JSON.stringify(state));
    restoreHeroState(state);
    restoreHeroState(state);
    assert.equal(state.inventory.filter(item => item.itemId === itemId).length, 1);
    const action = { type: 'choose-item-reward', itemId: gift.id, resultId: choiceRewards.items[itemId][0] };
    assert.equal(submit(state, 'open-wave-gift', action).ok, true);
    assert.equal(state.inventory.some(item => item.id === gift.id), false);
    assert.equal(enqueue(state, { id: 'open-wave-gift', matchId: state.matchId, action }), false);
    assert.deepEqual(state.itemRewardClaims, [itemId]);
  });

  test(`${itemId} is not granted again to an existing save that already received or consumed it`, () => {
    for (const consumed of [false, true]) {
      const state = newMatch(`existing-${itemId}`, 47);
      state.queue.pending = [];
      state.inventory = state.inventory.filter(item => item.itemId !== itemId);
      if (consumed) state.itemRewardClaims = [itemId];
      else state.inventory.push({ id: state.nextId++, itemId, charges: 1, slot: 4, towerId: circleId, point: { ...map.worker } });
      scheduleEvent(state.queue, 1, { type: 'start-wave', index: unlockWave - 1 });
      advance(state, 1);
      assert.equal(state.inventory.filter(item => item.itemId === itemId).length, consumed ? 0 : 1);
    }
  });
}

test('all 96 recipes resolve defined materials, retaining repeated components and distinct heart identities', () => {
  assert.equal(recipes.size, 96);
  for (const [id, materials] of recipes) {
    assert.ok(items.has(id));
    for (const material of materials) assert.ok(items.has(material), `${id} -> ${material}`);
  }
  assert.deepEqual(recipes.get('i306'), ['i307', 'i144', 'i112', 'i160']);
  assert.deepEqual(recipes.get('i459'), ['i458', 'i215', 'i215']);
  assert.equal(items.get('i332').name, '永恒之物');
  assert.ok(itemChargeInheritance.has('i330'));
  assert.ok(!itemChargeInheritance.has('i332'));
  assert.ok(!itemExclusions.some(group => group.includes('i330') && group.includes('i332')));
  assert.equal(canMoveItem('i330'), true);
  assert.equal(isActiveTowerEquipment('i330'), false);
  assert.equal(isActiveTowerEquipment('i332'), false);
});

test('crafting Demonflame consumes actual materials, inherits energy and keeps the same item when transferred', () => {
  const state = fixture();
  workerItem(state, 'i145', 1100, 0, 37);
  workerItem(state, 'i138', 1101, 1);
  workerItem(state, 'i331', 1102, null);
  const { createdId } = submit(state, 'craft', { type: 'pick-up-item', itemId: 1102 });
  const heart = state.inventory.find(item => item.itemId === 'i330');
  assert.ok(heart);
  assert.equal(heart.charges, 37);
  assert.equal(state.inventory.length, 1);
  assert.equal(state.inventory.some(item => item.itemId === 'i332'), false);
  submit(state, 'equip', { type: 'transfer-item', itemId: heart.id, towerId: 900 });
  assert.ok(state.structures[0].demonflameTimer);
  const saved = structuredClone(state);
  submit(saved, 'unequip', { type: 'transfer-item', itemId: heart.id });
  assert.equal(saved.structures[0].demonflameTimer, undefined);
  assert.equal(saved.inventory[0].itemId, 'i330');
  assert.equal(saved.inventory[0].id, heart.id);
  assert.equal(saved.inventory[0].charges, 37);
});

test('Demonflame pulses passively at the closed 600 radius without consuming its carrier life', () => {
  const state = fixture();
  const heart = workerItem(state, 'i330', 1100, 0);
  submit(state, 'equip', { type: 'transfer-item', itemId: heart.id, towerId: 900 });
  const tower = state.structures[0];
  const initialLife = structuredClone(tower.life);
  state.enemies = [600, 600.01].map((distance, index) => ({
    ...map.worker, x: tower.x + distance, id: 3000 + index, unitId: 'm001', layer: 'ground',
    hp: 1e9, maxHp: 1e9, mana: 0, armor: 0, points: 1, speed: 0, radius: 1,
    initialOverlaps: [], abilities: [], wave: 1,
  }));
  const restored = structuredClone(state);
  advance(restored, state.queue.nowUs + 1000000);
  assert.ok(restored.enemies[0].hp < 1e9);
  assert.equal(restored.enemies[1].hp, 1e9);
  assert.equal(restored.structures[0].life.hp, initialLife.hp);
  assert.equal(restored.inventory[0].itemId, 'i330');
});

test('Eternal picks its attribute on pickup, preserves it on restore and selects again on a new pickup', () => {
  const state = fixture();
  const eternal = workerItem(state, 'i332', 1100, 0);
  submit(state, 'equip', { type: 'transfer-item', itemId: eternal.id, towerId: 900 });
  assert.equal(eternal.eternalAttribute, 'STR');
  assert.equal(combatAttributes(state, state.structures[0]).STR, 300);
  const maximum = state.structures[0].life?.maximum;
  state.structures[0].hero.natural.AGI = 500;
  const restored = structuredClone(state);
  assert.equal(restored.inventory[0].eternalAttribute, 'STR');
  submit(restored, 'off', { type: 'transfer-item', itemId: eternal.id });
  submit(restored, 'back', { type: 'transfer-item', itemId: eternal.id, towerId: 900 });
  assert.equal(restored.inventory[0].eternalAttribute, 'AGI');
  assert.equal(combatAttributes(restored, restored.structures[0]).AGI, 700);
  assert.equal(restored.structures[0].life.maximum, maximum - 3000);
  assert.equal(restored.structures[0].demonflameTimer, undefined);
});

for (const [unitId, attribute] of [['H009', 'STR'], ['H011', 'AGI'], ['H002', 'AGI'], ['H057', 'STR'], ['G035', 'AGI'], ['H003', null]]) {
  test(`Poseidon trident applies its source hero restriction and primary attribute: ${unitId}`, () => {
    const state = fixture();
    const tower = state.structures[0];
    tower.templateId = unitId;
    tower.hero = newHero(unitId);
    const before = combatAttributes(state, tower);
    const trident = workerItem(state, 'i301', 1100, 0);
    submit(state, 'equip', { type: 'transfer-item', itemId: trident.id, towerId: tower.id });
    const expected = { ...before };
    if (attribute) expected[attribute] += 800;
    assert.deepEqual(combatAttributes(state, tower), expected);
    const restored = structuredClone(state);
    assert.deepEqual(combatAttributes(restored, restored.structures[0]), expected);
    submit(restored, 'off', { type: 'transfer-item', itemId: trident.id });
    assert.deepEqual(combatAttributes(restored, restored.structures[0]), before);
  });
}

test('new mystery books are drawn from the new groups and purchased with their source price and stock', () => {
  const state = fixture();
  const stock = drawMysteryStock(() => .99);
  assert.equal(stock.i333, 4);
  state.mysteryShopOpen = true;
  state.mysteryStock = stock;
  state.gold = 20000;
  const purchase = submit(state, 'buy-eternal-book', { type: 'buy-special', shop: 'mystery', itemId: 'i333' });
  assert.equal(state.gold, 20000 - 8265);
  assert.equal(stock.i333, 3);
  assert.equal(state.inventory.find(item => item.id === purchase.createdId).itemId, 'i333');
  for (const [index, id] of ['i456', 'i458', 'i460'].entries()) {
    let sample = 0;
    const result = drawMysteryStock(() => ++sample % 2 ? .6 : (index + .1) / 3);
    assert.equal(result[id], 4);
  }
});
