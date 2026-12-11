import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cards } from '../src/game/m2/content.ts';
import { newMatch, enqueue, drain } from '../src/game/m2/match.ts';

// Draw purchases consume the luck roll before ItemOpenCard's 1–100 rarity roll.
const states = new Map();
for (let seed = 0; states.size < 100; seed++) {
  const luck = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  const rarity = (Math.imul(luck, 1664525) + 1013904223) >>> 0;
  const percentile = 1 + Math.floor(rarity / 2 ** 32 * 100);
  if (!states.has(percentile)) states.set(percentile, seed);
}

test('17.2.6 purchases cover every source rarity percentile, including strict orange/red/black thresholds', () => {
  const expected = {
    i001: { N: 79, R: 21 }, i002: { SR: 4, R: 75, N: 21 },
    i003: { SSR: 3, SR: 38, R: 59 }, i005: { SSR: 6, SR: 94 },
  };
  const costs = { i001: 1000, i002: 2500, i003: 5000, i005: 13000 };
  for (const draw of Object.keys(expected)) {
    const counts = {};
    for (const [percentile, randomState] of states) {
      const state = newMatch('rarity-boundary', 1);
      // Isolate rarity rolls from the permanently unlocked opening gifts.
      state.inventory = [];
      state.randomState = randomState;
      state.gold = costs[draw];
      enqueue(state, { id: 'draw', matchId: state.matchId, action: { type: 'draw', draw } });
      state.clock.targetUs = 1;
      while (drain(state, 10000) === 'pending') {}
      assert.equal(state.commandResults.draw.ok, true, `${draw}:${percentile}`);
      assert.equal(state.gold, 0);
      assert.equal(state.cards.length, 1);
      const rarity = cards.get(state.cards[0].card).rarity;
      const selected = draw === 'i001' ? percentile < 80 ? 'N' : 'R' :
        draw === 'i002' ? percentile < 5 ? 'SR' : percentile < 80 ? 'R' : 'N' :
        draw === 'i003' ? percentile < 4 ? 'SSR' : percentile < 42 ? 'SR' : 'R' :
        percentile < 7 ? 'SSR' : 'SR';
      assert.equal(rarity, selected, `${draw}:${percentile}`);
      counts[rarity] = (counts[rarity] ?? 0) + 1;
    }
    assert.deepEqual(counts, expected[draw]);
  }
});
