import assert from "node:assert/strict";
import { test } from "node:test";
import { learnHeroSkill, newHero, restoreHeroGrowth } from "../src/game/m2/hero.ts";
import { combatAttributes, drain, enqueue, newMatch } from "../src/game/m2/match.ts";
import { map } from "../src/game/m2/map.ts";

function advance(state, now) {
  state.clock.targetUs = now;
  while (drain(state, 1000) === "pending") {}
}

test("Centaur learns 25 permanent strength per rank and restores it only once", () => {
  const hero = newHero("H027");
  hero.level = 30;
  hero.points = 6;
  const initial = hero.natural.STR;
  for (let rank = 0; rank < 6; rank++) assert.ok(learnHeroSkill(hero, "H027", "A088"));
  assert.equal(hero.natural.STR, initial + 150);
  restoreHeroGrowth(hero, "H027");
  const saved = structuredClone(hero);
  restoreHeroGrowth(hero, "H027");
  assert.deepEqual(hero, saved);
  delete hero.centaurStrengthGranted;
  hero.natural.STR -= 150;
  restoreHeroGrowth(hero, "H027");
  assert.deepEqual(hero, saved);
});

test("Centaur keeps the strongest gift on recipients independently of the source and eight-second berserk", () => {
  const state = newMatch("centaur-gift", 47);
  state.queue.pending = [];
  const makeTower = (id, templateId, offset = 0) => ({
    ...map.worker, x: map.worker.x + offset, id, templateId, radius: 72, pending: null,
    qualification: "P001", hero: newHero(templateId), autoModes: { A086: false, A087: false, A088: false },
  });
  const strong = makeTower(900, "H027");
  strong.hero.ranks.A088 = 6;
  strong.hero.scepterStone = true;
  const weak = makeTower(901, "H027", 100);
  weak.hero.ranks.A088 = 1;
  const recipient = makeTower(902, "H003", 200);
  const ordinary = { ...map.worker, id: 903, templateId: "n189", radius: 72, pending: null };
  state.structures = [strong, weak, recipient, ordinary];
  state.nextId = 2000;
  const before = combatAttributes(state, recipient).STR;
  const cast = tower => {
    const id = `cast-${tower.id}`;
    assert.ok(enqueue(state, { id, matchId: state.matchId, action: { type: "cast-hero", towerId: tower.id, skillId: "A088" } }));
    advance(state, state.queue.nowUs + 1);
    assert.ok(state.commandResults[id].ok);
  };
  cast(strong);
  const gift = structuredClone(recipient.centaurStrength);
  assert.equal(combatAttributes(state, recipient).STR, before + 120);
  assert.equal(recipient.centaurInnerFire.armor, 5);
  assert.equal(ordinary.centaurStrength, undefined);
  cast(weak);
  assert.deepEqual(recipient.centaurStrength, gift);
  state.structures = [weak, recipient, ordinary];
  const restored = structuredClone(state);
  advance(restored, gift.untilUs - 1);
  assert.equal(combatAttributes(restored, restored.structures[1]).STR, before + 120);
  advance(restored, gift.untilUs);
  assert.equal(restored.structures[1].centaurStrength, undefined);
  assert.equal(restored.structures[1].centaurInnerFire, undefined);
  assert.equal(restored.structures[0].centaurBerserk, undefined);
  assert.equal(combatAttributes(restored, restored.structures[1]).STR, before);
});

test("Morphling learning grants 15 times the new rank and restores only the old-version shortfall", () => {
  const hero = newHero("H058");
  hero.level = 30;
  hero.points = 6;
  const before = { ...hero.natural };
  for (let rank = 0; rank < 6; rank++) assert.ok(learnHeroSkill(hero, "H058", "A225"));
  assert.equal(hero.natural.STR, before.STR + 315);
  assert.equal(hero.natural.AGI, before.AGI + 315);
  restoreHeroGrowth(hero, "H058");
  const expected = structuredClone(hero);
  hero.natural.STR -= 105;
  hero.natural.AGI -= 105;
  delete hero.morphTrainingGranted;
  restoreHeroGrowth(hero, "H058");
  restoreHeroGrowth(hero, "H058");
  assert.deepEqual(hero, expected);
});
