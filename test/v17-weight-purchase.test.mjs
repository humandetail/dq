import assert from "node:assert/strict";
import { test } from "node:test";
import { drain, enqueue, newMatch } from "../src/game/m2/match.ts";

test("weight purchases report their actual multiplier for every source percentile", () => {
  const seeds = new Map();
  for (let seed = 0; seeds.size < 100; seed++) {
    const next = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    const percentile = 1 + Math.floor(next / 2 ** 32 * 100);
    if (!seeds.has(percentile)) seeds.set(percentile, seed);
  }
  const counts = { 1: 0, 2: 0, 3: 0 };
  for (const [percentile, seed] of seeds) {
    const state = newMatch("v17-weight", 47);
    state.queue.pending = [];
    state.gold = 475;
    state.randomState = seed;
    const card = Object.keys(state.blackWeights)[0];
    assert.ok(enqueue(state, { id: "weight", matchId: state.matchId, action: { type: "buy-weight", card } }));
    state.clock.targetUs = 1;
    while (drain(state, 10000) === "pending") {}
    const multiplier = percentile === 1 ? 3 : percentile < 25 ? 2 : 1;
    assert.deepEqual(state.commandResults.weight, { ok: true, weightMultiplier: multiplier });
    assert.equal(state.blackWeights[card], 100 + 15 * multiplier);
    assert.equal(state.gold, 0);
    counts[multiplier]++;
    assert.equal(structuredClone(state).commandResults.weight.weightMultiplier, multiplier);
  }
  assert.deepEqual(counts, { 1: 76, 2: 23, 3: 1 });
});
