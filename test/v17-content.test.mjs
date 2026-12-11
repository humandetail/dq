import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cards, openingChoices, qualificationChains, towerLevels } from '../src/game/m2/content.ts';
import { newHero } from '../src/game/m2/hero.ts';
import { heroSpells } from '../src/game/m2/hero-spells.ts';
import { mapObjects, legacyCardIds } from '../src/game/v17/catalog.ts';
import { waves } from '../src/game/m2/waves.ts';
import { withM2Archive } from '../src/game/m2/save.ts';
import { m3Persistence, previousM3 } from '../src/game/m2/m3-version.ts';

test('17.2.6 uses actual summon identities, preserving all thirteen qualification providers', () => {
  assert.equal(cards.size, 110);
  assert.equal(qualificationChains.size, 13);
  assert.equal(openingChoices.length, 67);
  assert.deepEqual([cards.get('i501').root, cards.get('i615').root], ['H084', 'H001']);
  assert.deepEqual([cards.get('i505').root, cards.get('i612').root], ['H079', 'H023']);
  for (let index = 1; index <= 9; index++) {
    assert.equal(legacyCardIds[`i60${index}`], `i65${index}`);
    assert.equal(cards.get(`i60${index}`).rarity, 'SR');
    assert.equal(cards.get(`i65${index}`).rarity, 'R');
  }
  for (const card of cards.values()) {
    assert.ok(card.levels.length);
    for (const level of card.levels) {
      assert.ok(towerLevels.has(level.id), level.id);
      const hero = newHero(level.id);
      if (hero) assert.ok(Object.values(hero.natural).every(Number.isFinite), level.id);
    }
  }
});

test('new skill parameters use level-specific instructions and binary high-level overrides', () => {
  assert.deepEqual(heroSpells.A008.mana, [0, 0, 0, 0, 0, 0]);
  assert.deepEqual(heroSpells.A008.cooldown, [8, 8, 8, 8, 8, 8]);
  assert.deepEqual(heroSpells.A074.mana, [60, 70, 80, 90, 100, 110]);
  assert.deepEqual(heroSpells.A028.cooldown, [10, 9, 8, 7, 6, 5]);
  assert.equal(mapObjects.abilities.W012.Cool5, 45);
  assert.equal(newHero('H001').natural.AGI, 21);
  assert.equal(mapObjects.units.H001.AGIplus, 8);
  assert.equal(mapObjects.units.H023.INTplus, 7);
  assert.deepEqual(newHero('H021').natural, { STR: 28, AGI: 0, INT: 15 });
  for (const wave of waves) {
    assert.ok([wave.hp, wave.armor, wave.mana, wave.speed, wave.radius, wave.points].every(Number.isFinite), wave.number);
    assert.ok(wave.hp > 0, wave.number);
  }
});

test('17.2.6 inherits the newest old profile read-only and never imports old battle objects', async t => {
  const oldIndexedDB = Object.getOwnPropertyDescriptor(globalThis, 'indexedDB');
  const oldNavigator = Object.getOwnPropertyDescriptor(globalThis, 'navigator');
  t.after(() => {
    if (oldIndexedDB) Object.defineProperty(globalThis, 'indexedDB', oldIndexedDB);
    else delete globalThis.indexedDB;
    if (oldNavigator) Object.defineProperty(globalThis, 'navigator', oldNavigator);
    else delete globalThis.navigator;
  });
  const archived = { formatVersion: 3, contentVersion: 'm3-dev-1', configVersion: 'm3-config-1',
    revision: 19, activeMatchId: 'old-live-match', profile: { score: 314, claims: ['claimed'] },
    run: { cards: [{ card: 'i501' }], inventory: [{ itemId: 'i332' }] } };
  const before = JSON.stringify(archived);
  const opened = [], locks = [], transactions = [];
  Object.defineProperty(globalThis, 'indexedDB', { configurable: true, value: {
    databases: async () => [{ name: 'td3-m3' }, { name: 'td3-m2' }],
    open(name) {
      opened.push(name);
      const request = { result: { close() {}, transaction(store, mode) {
        transactions.push(mode);
        const transaction = { objectStore: () => ({ get() {
          queueMicrotask(() => transaction.oncomplete());
          return { result: structuredClone(archived) };
        } }) };
        return transaction;
      } } };
      queueMicrotask(() => request.onsuccess());
      return request;
    },
  } });
  Object.defineProperty(globalThis, 'navigator', { configurable: true, value: {
    locks: { request: async (name, options, callback) => { locks.push(name); return callback({ name }); } },
  } });
  const inherited = await withM2Archive(value => Number.isInteger(value?.score),
    async (profile, source) => ({ profile, source }),
    () => assert.fail('the archive lock is available'), new AbortController().signal);
  assert.deepEqual(inherited.profile, archived.profile);
  assert.equal(inherited.source.source, 'm3');
  assert.equal(inherited.source.activeMatchId, 'old-live-match');
  assert.deepEqual(opened, [previousM3.database]);
  assert.deepEqual(locks, [previousM3.lock]);
  assert.deepEqual(transactions, ['readonly']);
  assert.equal(JSON.stringify(archived), before);
  assert.notEqual(m3Persistence.database, previousM3.database);
  assert.equal(inherited.run, undefined);
});
