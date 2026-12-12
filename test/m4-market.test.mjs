import assert from 'node:assert/strict';
import test from 'node:test';
import bindings from '../src/assets/m2/bindings.json' with { type: 'json' };
import { shops, shopVisible, shopUnlockWave, scoreShop } from '../src/game/m2/shops.ts';
import { shopGoods } from '../src/game/m2/content.ts';
import { drain, enqueue, newMatch, spendableScore } from '../src/game/m2/match.ts';

function buy(run, action) {
  const id = 'purchase-' + run.queue.nowUs;
  assert.ok(enqueue(run, { id, matchId: run.matchId, action }));
  run.clock.targetUs++;
  while (drain(run, 10000) === 'pending') {}
  return run.commandResults[id];
}

test('17.2.6 shop locations, page boundaries and models', () => {
  assert.equal(new Set(shops.map(shop => shop.id)).size, shops.length);
  for (const shop of shops) assert.ok(bindings[shop.id].asset, shop.id);
  const weapons = shops.find(shop => shop.id === 'w003');
  assert.deepEqual([weapons.x, weapons.y], [-550, -50]);
  assert.equal(weapons.pages[0][0], 'i211');
  const orange = shops.find(shop => shop.id === 'w103');
  assert.deepEqual(orange.pages.map(page => page.length), [10, 10, 7]);
  assert.deepEqual(shops.filter(shop => ['w105','w125'].includes(shop.id)).map(shop => shop.pages[0].length), [11,3]);
  const state = newMatch('shops', 13);
  const challenge = shops.find(shop => shop.id === 'w018');
  assert.equal(shopUnlockWave('w018', state), 11);
  state.wave = 11;
  state.challengeShopOpen = true;
  assert.equal(shopUnlockWave('w018', state), undefined);
  state.wave = 54;
  state.challengeShopOpen = false;
  assert.equal(shopVisible(challenge, state), false);
});

test('every fixed-price equipment page delivers its listed items and charges once', () => {
  for (const shop of shops.filter(entry => /成品商店|武器铺|制作书|饰品店/.test(entry.name))) {
    for (const itemId of shop.pages.flat()) {
      if (itemId === 'i284' || itemId === 'i285') continue;
      const state = newMatch('purchase', 13);
      state.inventory = [];
      state.gold = 100000;
      const action = { type: 'buy-item', itemId };
      const result = buy(state, action);
      assert.ok(result.ok, itemId);
      assert.equal(state.inventory.find(item => item.id === result.createdId).itemId, itemId);
      assert.equal(state.gold, 100000 - shopGoods.get(itemId).gold);
      assert.equal(buy(state, action).reason, 'stock');
    }
  }
});

test('score vendor opens at wave 35 and shares one purchase across its ten scrolls after reload', () => {
  for (const [itemId, offer] of scoreShop) {
    const state = newMatch('score-shop', 47);
    Object.assign(state, { wave: 34, inventory: [], gold: offer.gold, startingScore: 149 });
    const action = { type: 'buy-special', shop: 'score', itemId };
    assert.equal(buy(state, action).reason, 'closed');
    state.wave++;
    assert.equal(buy(state, action).reason, 'resources');
    assert.equal(state.gold, offer.gold);
    state.startingScore++;
    assert.ok(buy(state, action).ok);
    assert.equal(state.inventory[0].itemId, offer.reward);
    assert.equal(state.gold, 0);
    assert.equal(spendableScore(state), 0);
    const resumed = JSON.parse(JSON.stringify(state));
    assert.equal(buy(resumed, { ...action, itemId: 'i431' }).reason, 'stock');
  }
});

test('abyss dagger uses the playable variant and is available only outside combat in abyss', () => {
  const state = newMatch('dagger', 47);
  const action = {type: 'buy-special', shop: 'abyss', itemId: 'i234'};
  Object.assign(state, {gold: 3000, inventory: []});
  assert.equal(buy(state, action).reason, 'closed');
  Object.assign(state, {battleStage: 'abyss', workerHidden: true});
  assert.equal(buy(state, action).reason, 'closed');
  state.workerHidden = false;
  assert.ok(buy(state, action).ok);
  assert.equal(state.gold, 0);
  assert.equal(state.inventory[0].itemId, 'i234');
  assert.equal(state.spentScore ?? 0, 0);
});

test('worker blink cancels approach and circle teleport stays local to the save', () => {
  const state = newMatch('blink', 14);
  const point = { x: state.worker.x + 300, y: state.worker.y };
  buy(state, {type:'move-worker', point});
  assert.ok(state.approach);
  assert.ok(buy(state, {type:'blink-worker', point}).ok);
  assert.equal(state.approach, null);
  assert.deepEqual(state.worker, point);
  assert.deepEqual(state.battleAnimations.map(event => event.unitId), ['worker-blink-caster', 'worker-blink-target']);
  assert.ok(buy(state, {type:'blink-circle', point}).ok);
  const loaded = JSON.parse(JSON.stringify(state));
  assert.deepEqual(loaded.circlePoint, point);
  assert.equal(buy(loaded, {type:'blink-circle', point}).reason, 'cooldown');
  assert.equal(newMatch('other', 14).circlePoint, undefined);
});

test('circle sells only living ground drops in the inclusive 600-unit square', () => {
  const state = newMatch('area', 14);
  const point = { ...state.worker };
  const action = {type:'sell-area', point};
  const ground = { itemId:'i234', charges:1, slot:null, point };
  state.inventory = [
    {...ground, id:101, point:{x:point.x+300, y:point.y-300}},
    {...ground, id:102, point:{x:point.x-301, y:point.y}},
    {...ground, id:103, slot:0}, {...ground, id:104, hp:0},
  ];
  const gold = state.gold;
  assert.ok(buy(state, action).ok);
  assert.equal(state.gold, gold + 1500);
  assert.deepEqual(state.inventory.map(item => item.id), [102,103,104]);
  assert.equal(buy(state, action).reason, 'cooldown');
});

test('welfare merchant s023 pays once across save and reload', () => {
  const state = newMatch('welfare', 14);
  const action = { type: 'claim-welfare-gold' };
  const before = state.gold;
  assert.ok(buy(state, action).ok);
  const saved = JSON.parse(JSON.stringify(state));
  assert.equal(buy(saved, action).reason, 'stock');
  assert.equal(saved.gold, before + 100);
});
