import assert from 'node:assert/strict';
import {test} from 'node:test';
import {newMatch, enqueue, drain} from '../src/game/m2/match.ts';
import {newHero, bookExperience} from '../src/game/m2/hero.ts';
import {map} from '../src/game/m2/map.ts';

function submit(state, id, action) {
  assert.ok(enqueue(state, {id, matchId: state.matchId, action}));
  state.clock.targetUs++;
  while (drain(state, 10000) === 'pending') {}
  return state.commandResults[id];
}

function fixture(bookId = 'i127') {
  const state = newMatch('book-transfer-' + bookId, 42);
  state.inventory = [];
  state.books = [{id: 901, bookId, charges: 2, slot: 0}];
  state.structures = [{id: 900, templateId: 'H019', hero: newHero('H019'),
    ...map.worker, radius: 72, population: 20, pending: null, qualification: null}];
  state.nextId = 1000;
  return state;
}

for (const bookId of ['i127', 'i128']) test(`${bookId} transfers, restores and returns without use; only use-book grants experience`, () => {
  let state = fixture(bookId);
  assert.equal(submit(state, 'give', {type: 'transfer-item', itemId: 901, towerId: 900}).ok, true);
  assert.equal(state.books.length, 0);
  assert.equal(state.inventory[0].id, 901);
  assert.equal(state.inventory[0].towerId, 900);
  assert.equal(state.inventory[0].charges, 2);
  assert.equal(state.structures[0].hero.xp, 0);
  state = JSON.parse(JSON.stringify(state));
  const expected = bookExperience(bookId, state.structures[0].hero.level);
  assert.equal(submit(state, 'use', {type: 'use-book', itemId: 901, towerId: 900}).ok, true);
  assert.equal(state.structures[0].hero.xp, expected);
  assert.equal(state.inventory[0].charges, 1);
  assert.equal(submit(state, 'return', {type: 'transfer-item', itemId: 901}).ok, true);
  assert.deepEqual(state.books, [{id: 901, bookId, slot: 0, charges: 1}]);
  assert.equal(state.inventory.length, 0);
  assert.equal(state.structures[0].hero.xp, expected);
  assert.equal(submit(state, 'give-again', {type: 'transfer-item', itemId: 901, towerId: 900}).ok, true);
  assert.equal(submit(state, 'use-last', {type: 'use-book', itemId: 901, towerId: 900}).ok, true);
  assert.equal(state.inventory.length, 0);
});

test('a dropped prayer book preserves its identity and charges through pickup and reload', () => {
  let state = fixture();
  const point = {x: map.worker.x + 200, y: map.worker.y};
  assert.equal(submit(state, 'drop', {type: 'drop-item', itemId: 901, point}).ok, true);
  assert.equal(state.books.length, 0);
  assert.equal(state.inventory[0].slot, null);
  assert.equal(state.inventory[0].charges, 2);
  assert.deepEqual(state.inventory[0].point, point);
  state = JSON.parse(JSON.stringify(state));
  assert.equal(submit(state, 'pickup', {type: 'pick-up-item', itemId: 901}).ok, true);
  assert.deepEqual(state.books, [{id: 901, bookId: 'i127', slot: 0, charges: 2}]);
  assert.equal(state.inventory.length, 0);
  assert.equal(state.structures[0].hero.xp, 0);
});

test('rejected prayer-book transfers and drops leave the carried book intact', () => {
  for (const action of [
    {type: 'transfer-item', itemId: 901, towerId: 9999},
    {type: 'transfer-item', itemId: 901},
    {type: 'transfer-item', itemId: 901, towerId: 900},
    {type: 'drop-item', itemId: 901, point: {x: map.bounds.maxX + 1, y: map.worker.y}},
  ]) {
    const state = fixture();
    state.inventory = Array.from({length: 6}, (_, slot) => ({id: 910 + slot, itemId: 'i109',
      slot, towerId: 900, charges: 0, point: {...map.worker}}));
    const before = JSON.stringify({books: state.books, inventory: state.inventory});
    assert.equal(submit(state, 'rejected', action).ok, false);
    assert.equal(JSON.stringify({books: state.books, inventory: state.inventory}), before);
    assert.equal(state.structures[0].hero.xp, 0);
  }
});

test('distant prayer-book handoff and drop approach before converting, including after restore', () => {
  for (const type of ['transfer-item', 'drop-item']) {
    let state = fixture();
    const point = {x: map.worker.x + 1200, y: map.worker.y};
    state.structures[0].x = point.x;
    const action = type === 'transfer-item' ? {type, itemId: 901, towerId: 900} : {type, itemId: 901, point};
    assert.equal(submit(state, 'walk', action), undefined);
    assert.ok(state.approach);
    assert.equal(state.books[0].charges, 2);
    assert.equal(state.inventory.length, 0);
    state = JSON.parse(JSON.stringify(state));
    state.clock.targetUs = 2_000_000;
    while (drain(state, 10000) === 'pending') {}
    assert.equal(state.commandResults.walk.ok, true);
    assert.equal(state.books.length, 0);
    assert.equal(state.inventory[0].charges, 2);
    assert.equal(state.inventory[0].slot, type === 'drop-item' ? null : 0);
    assert.equal(state.structures[0].hero.xp, 0);
  }
});

test('a tower uses its held book without joining the worker movement queue', () => {
  const state = fixture();
  assert.equal(submit(state, 'give', {type: 'transfer-item', itemId: 901, towerId: 900}).ok, true);
  assert.equal(submit(state, 'move', {type: 'move-worker', point: {x: map.worker.x + 500, y: map.worker.y}}), undefined);
  assert.equal(submit(state, 'next-move', {type: 'move-worker', point: {x: map.worker.x + 600, y: map.worker.y}, queued: true}), undefined);
  assert.equal(submit(state, 'use-held', {type: 'use-book', itemId: 901, towerId: 900, queued: true}).ok, true);
  assert.equal(state.approach.command.id, 'move');
  assert.equal(state.playerOrders[-1].waiting[0].id, 'next-move');
  assert.equal(state.inventory[0].charges, 1);
  assert.ok(state.structures[0].hero.xp > 0);
});
