import assert from "node:assert/strict";
import { test } from "node:test";

import { drain, enqueue, newMatch, spendableScore } from "../src/game/m2/match.ts";
import { startSeasons } from "../src/game/m2/seasons.ts";

function issue(state, id, action) {
  assert.ok(enqueue(state, { id, matchId: state.matchId, action }));
  state.clock.targetUs++;
  while (drain(state, 1000) === "pending") {}
  return state.commandResults[id];
}

function fixture() {
  const initial = startSeasons();
  const state = newMatch("hero-exchange", 14, initial.seasons);
  state.startingScore = initial.score;
  const pack = state.inventory.find(item => item.itemId === "i004");
  assert.ok(issue(state, "pack", { type: "use-item", itemId: pack.id }).ok);
  assert.ok(issue(state, "opening", { type: "choose-opening", card: state.openingCandidates[0] }).ok);
  return state;
}

test("i546 checks score and material before delivering and binding the i506 fallback exactly once", () => {
  let state = fixture();
  const material = state.cards[0];
  const exchange = { type: "exchange-hero", offer: "i546" };
  assert.equal(issue(state, "poor", exchange).reason, "resources");
  assert.equal(state.cards[0], material);
  assert.equal(state.seasons.spring.counts[9], undefined);
  state.startingScore = 100;
  const result = issue(state, "eligible", exchange);
  const returned = state.cards.find(card => card.id === result.createdId);
  assert.deepEqual([returned.card, returned.slot, returned.bound], ["i506", material.slot, true]);
  assert.equal(state.cards.some(card => card.id === material.id), false);
  assert.equal(spendableScore(state), 0);
  assert.equal(state.seasons.spring.counts[9], 1);
  state = JSON.parse(JSON.stringify(state));
  assert.equal(issue(state, "repeat", exchange).reason, "stock");
  assert.equal(issue(state, "drop", { type: "drop-card", cardId: returned.id }).ok, false);
  assert.equal(state.cards.find(card => card.id === returned.id).slot, returned.slot);
});

test("i549 uses real opening SR once and shares the wave 36 cap without ordinary score debit", () => {
  const state = fixture();
  const exchange = { type: "exchange-hero", offer: "i549" };
  // Closed-case setup represents a previously consumed different offer.
  state.mallHeroClaims = ["i548"];
  state.wave = 35;
  assert.equal(issue(state, "early", exchange).reason, "stock");
  state.wave = 36;
  const result = issue(state, "eligible", exchange);
  assert.ok(result.ok);
  assert.deepEqual(state.mallHeroClaims, ["i548", "i549"]);
  assert.equal(spendableScore(state), 60);
  assert.equal(state.seasons.spring.counts[9], 1);
  assert.deepEqual(state.cards.map(card => card.card), ["i549"]);
  assert.equal(issue(state, "twice", exchange).ok, false);
});

test("weekly SSR uses all 14 cards, switches Monday at UTC+8 and survives reload", async () => {
  const { weeklyHero } = await import("../src/game/m2/hero-exchange.ts");
  const monday = Date.UTC(2026, 11, 13, 16);
  const cards = Array.from({length:14}, (_, week) => weeklyHero(monday + week * 604800000));
  assert.equal(new Set(cards).size, 14);
  assert.equal(weeklyHero(monday - 1), cards[13]);
  for (const card of cards) {
    const state = fixture();
    state.weeklyHero = card;
    state.startingScore = 100;
    const saved = JSON.parse(JSON.stringify(state));
    const result = issue(saved, "weekly", {type:"exchange-hero", offer:"i546"});
    const reward = saved.cards.find(entry => entry.id === result.createdId);
    assert.equal(reward.card, card);
    assert.equal(reward.bound, true);
    assert.equal(spendableScore(saved), 0);
  }
});
