import assert from "node:assert/strict";
import { test } from "node:test";
import { newHero } from "../src/game/m2/hero.ts";
import { drain, enqueue, newMatch } from "../src/game/m2/match.ts";
import { map } from "../src/game/m2/map.ts";

function advance(state, time) {
  state.clock.targetUs = time;
  while (drain(state, 10000) === "pending") {}
}

test("Light Strike's delayed intelligence packet retains its amount across restore and does not consume a targeted shield", () => {
  const state = newMatch("v17-light-strike", 47);
  state.queue.pending = [];
  const hero = newHero("H008");
  hero.natural.INT = 400;
  hero.ranks.A028 = 1;
  const tower = { ...map.worker, id: 900, templateId: "H008", radius: 72, pending: null, qualification: null, hero };
  const enemy = { ...map.worker, x: tower.x + 200, id: 901, unitId: "echm", layer: "fly", hp: 100000,
    maxHp: 100000, mana: 0, armor: 0, points: 1, speed: 0, radius: 2, initialOverlaps: [], abilities: ["N535"], wave: 1 };
  state.structures = [tower];
  state.enemies = [enemy];
  state.nextId = 2000;
  assert.ok(enqueue(state, { id: "strike", matchId: state.matchId,
    action: { type: "cast-hero", towerId: tower.id, skillId: "A028", point: { x: enemy.x, y: enemy.y } } }));
  advance(state, 700001);
  assert.ok(state.commandResults.strike.ok);
  assert.equal(enemy.hp, enemy.maxHp);
  const delayed = state.queue.pending.find(event => event.payload.type === "light-strike-intelligence");
  assert.equal(delayed.payload.damage, 200);
  assert.equal(delayed.payload.radius, 300);
  assert.equal(delayed.dueUs, 1200001);
  const restored = structuredClone(state);
  restored.queue.pending = restored.queue.pending.filter(event => event.payload.type === "light-strike-intelligence");
  restored.structures[0].hero.natural.INT = 800;
  advance(restored, delayed.dueUs - 1);
  assert.equal(restored.enemies[0].hp, enemy.maxHp);
  advance(restored, delayed.dueUs);
  assert.ok(restored.enemies[0].hp < enemy.maxHp);
  assert.equal(restored.enemies[0].spellShieldReadyUs, undefined);
  assert.equal(restored.enemies[0].stunUntilUs, undefined);
});
