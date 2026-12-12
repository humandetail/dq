import assert from "node:assert/strict";
import { test } from "node:test";
import { scheduleEvent } from "../src/game/event-queue.ts";
import { gameModes, modeWave, difficultyFactor, endlessDamageFactor } from "../src/game/m2/modes.ts";
import { map, mapVersion } from "../src/game/m2/map.ts";
import { newHero } from "../src/game/m2/hero.ts";
import { newProgression } from "../src/game/m2/progression.ts";
import { newMatch, drain, enqueue, removeDeadEnemy, restoreHeroState, containmentLimit } from "../src/game/m2/match.ts";

const second = 1_000_000;
function advance(state, atUs) {
  state.clock.targetUs = atUs;
  while (drain(state, 1000) === "pending") {}
}
function command(state, action) {
  const id = `mode-${state.queue.nowUs}`;
  assert.ok(enqueue(state, { id, matchId: state.matchId, action }));
  advance(state, state.queue.nowUs + 1);
  return state.commandResults[id];
}
function bossFixture(continuation, mode = "normal", progression = newProgression()) {
  const state = newMatch("mode-terminal", 47, undefined, { mode, level: 1, continuation }, progression);
  // Controlled terminal fixture; full wave timing is checked separately below.
  state.queue.pending = [];
  scheduleEvent(state.queue, 1, { type: "start-wave", index: 54 });
  advance(state, 1);
  return state;
}
function kill(state, enemy) {
  enemy.hp = 0;
  assert.ok(removeDeadEnemy(state, enemy.id));
  assert.equal(removeDeadEnemy(state, enemy.id), false);
}

for (const [mode, factor] of Object.entries({ normal: 1.2, hard: 1.62, nightmare: 2.5, hell: 2.6, fast: 2, extreme: 3.5, elite: 12.5 })) {
  test(`${mode} executes all 55 waves and restores its remaining schedule without changing arrivals`, () => {
    const selection = { mode, level: 1, continuation: "finish" };
    assert.ok(Object.hasOwn(gameModes, mode));
    assert.equal(difficultyFactor(selection), factor);
    let state = newMatch("mode-schedule", 47, undefined, selection);
    state.queue.pending = state.queue.pending.filter(row => row.payload.type === "start-wave");
    const arrivals = new Map();
    let snapshotChecked = false;
    while (state.phase === "running") {
      const status = drain(state, 1);
      if (state.enemies.length) {
        for (const enemy of state.enemies.filter(enemy => !enemy.welfare && enemy.unitId === modeWave(enemy.wave - 1, selection).unitId)) {
          arrivals.set(enemy.wave, (arrivals.get(enemy.wave) ?? 0) + 1);
          assert.equal(enemy.maxHp, modeWave(enemy.wave - 1, selection).hp);
        }
        state.enemies = [];
      }
      if (state.wave === 28 && !snapshotChecked) {
        snapshotChecked = true;
        state = JSON.parse(JSON.stringify(state));
        assert.deepEqual(state.mode, selection);
      }
      if (status === "stopped") break;
      if (state.queue.pending.length && state.clock.targetUs <= state.queue.nowUs) state.clock.targetUs = state.queue.pending[0].dueUs;
    }
    // Enemy removal deliberately isolates timers; this is not combat victory evidence.
    assert.equal(state.wave, 55);
    assert.equal(state.totalArrivals, 2301);
    assert.equal(arrivals.size, 55);
    assert.equal(state.result.reason, "timeout");
    assert.equal(state.progressionBossRewarded, undefined);
    // Wave 30 grants one common mastery award; timeout grants no boss award.
    assert.equal(state.progression.masteryPool, mode === "fast" ? 2125 : 2100);
    assert.equal(state.queue.pending.length, 0);
  });
}

test("extreme hero birth grants all three free permanent fragments once across restoration", () => {
  const state = newMatch("extreme-fragments", 47, undefined, { mode: "extreme", level: 1, continuation: "finish" });
  const pack = state.inventory.find(item => item.itemId === "i004");
  assert.ok(command(state, { type: "use-item", itemId: pack.id }).ok);
  const choice = command(state, { type: "choose-opening", card: state.openingCandidates[0] });
  assert.ok(choice.ok);
  const point = mapVersion === "m2-map-5" ? { x: -288, y: -160 } : { x: -2240, y: 832 };
  const built = command(state, { type: "build-card", cardId: choice.createdId, point });
  assert.ok(built.ok);
  const finish = state.queue.pending.find(row => row.payload.type === "finish-construction");
  advance(state, finish.dueUs);
  const tower = state.structures.find(unit => unit.id === built.createdId);
  const base = newHero(tower.templateId).natural;
  assert.deepEqual(tower.hero.natural, Object.fromEntries(Object.entries(base).map(([key, value]) => [key, value + 22 + 20])));
  const resumed = structuredClone(state);
  restoreHeroState(resumed);
  restoreHeroState(resumed);
  assert.deepEqual(resumed.structures[0].hero.natural, tower.hero.natural);
  assert.equal(resumed.structures[0].hero.extremeFragmentsApplied, true);
  assert.equal(resumed.mysteryRefreshTokens, 1);
});

test("actual boss death grants permanent completion and mastery once and restores before settlement", () => {
  for (const mode of ["normal", "hard", "nightmare", "hell", "fast", "extreme", "elite"]) {
    const state = bossFixture("finish", mode);
    const resumed = structuredClone(state);
    const boss = resumed.enemies.find(enemy => enemy.unitId === "mBOS");
    kill(resumed, boss);
    assert.equal(resumed.phase, "won");
    assert.equal(resumed.result.reason, "boss-killed");
    assert.equal(resumed.progression.masteryPool, mode === "fast" ? 2125 : 2100);
    assert.equal(resumed.progression.extremeCleared, mode === "extreme" ? 1 : 0);
    assert.equal(resumed.progression.eliteCleared, mode === "elite" ? 1 : 0);
    const progression = structuredClone(resumed.progression);
    restoreHeroState(resumed);
    assert.deepEqual(resumed.progression, progression);
  }
});

test("endless selection uses its saved window, grants jump resources once and preserves its 40-unit boundary", () => {
  let state = bossFixture("endless", "hard");
  kill(state, state.enemies.find(enemy => enemy.unitId === "mBOS"));
  assert.equal(state.phase, "running");
  assert.equal(state.battleStage, "endless");
  assert.equal(command(state, { type: "select-endless-wave", wave: 50 }).reason, "closed");
  advance(state, state.endlessSelection.opensUs);
  state = structuredClone(state);
  const lumber = state.lumber;
  assert.ok(command(state, { type: "select-endless-wave", wave: 50 }).ok);
  assert.equal(state.lumber, lumber + 300);
  assert.equal(state.inventory.find(item => item.itemId === "i329").charges, 3);
  assert.equal(command(state, { type: "select-endless-wave", wave: 50 }).reason, "closed");
  const start = state.queue.pending.find(row => row.payload.type === "endless-start").dueUs;
  advance(state, start);
  assert.equal(state.endlessWave, 50);
  assert.equal(state.enemies.length, 1);
  assert.equal(state.progression.endlessBest, 0);
  assert.equal(containmentLimit(state), 40);
  const enemy = state.enemies[0];
  assert.ok(/^mw1[1-7]$/.test(enemy.unitId));
  assert.equal(enemy.maxHp, 5000 + 50 * 14400);
  state.enemies = Array.from({ length: 40 }, (_, index) => ({ ...enemy, id: 10000 + index, points: 1 }));
  advance(state, state.queue.pending.find(row => row.payload.type === "endless-next").dueUs);
  assert.equal(state.phase, "running");
  assert.equal(state.endlessWave, 51);
  advance(state, state.queue.pending.find(row => row.payload.type === "endless-next").dueUs);
  assert.equal(state.phase, "failed");
  assert.equal(state.result.reason, "capacity");
  assert.equal(state.progression.endlessBest, 0);
  assert.equal(endlessDamageFactor(300), .1);
  assert.equal(endlessDamageFactor(320), .05);
  assert.equal(endlessDamageFactor(340), .02);
  assert.ok(Math.abs(endlessDamageFactor(360) - .008) < 1e-12);
  assert.equal(endlessDamageFactor(500), .0002);
});

test("abyss saves selection, independent rounds, health-preserving retries and original unit positions", () => {
  let state = bossFixture("abyss", "hell");
  const hero = { ...map.worker, id: 900, templateId: "H003", pending: null, radius: 72, hero: newHero("H003"), qualification: null, population: 20 };
  const ally = { ...map.worker, x: map.worker.x + 500, id: 901, templateId: "n001", pending: null, radius: 72, population: 5 };
  state.structures = [hero, ally];
  const original = state.structures.map(unit => ({ x: unit.x, y: unit.y }));
  kill(state, state.enemies.find(enemy => enemy.unitId === "mBOS"));
  assert.equal(state.battleStage, "abyss");
  assert.equal(state.abyss.round, 1);
  for (const round of [1, 2, 3, 4]) {
    advance(state, state.abyss.deadlineUs);
    assert.equal(state.abyss.phase, "preparing");
    assert.ok(command(state, { type: "select-abyss-hero", towerId: 900 }).ok);
    assert.equal(state.workerHidden, true);
    assert.equal(state.structures[0].abyssMobile, true);
    assert.equal(state.structures[1].abyssHidden, true);
    state = structuredClone(state);
    advance(state, state.abyss.deadlineUs);
    let boss = state.enemies.find(enemy => enemy.id === state.abyss.bossId);
    assert.equal(boss.unitId, ["ma01", "ma03", "ma06", "ma99"][round - 1]);
    if (round === 2) {
      boss.x = state.structures[0].x + 2000;
      boss.hp *= .6;
      const remaining = boss.hp;
      advance(state, state.abyss.deadlineUs);
      assert.equal(state.abyss.tries, 3);
      assert.equal(state.abyss.remainingHp, remaining);
      assert.deepEqual(state.structures.map(unit => ({ x: unit.x, y: unit.y })), original);
      advance(state, state.abyss.deadlineUs);
      assert.ok(command(state, { type: "select-abyss-hero", towerId: 900 }).ok);
      advance(state, state.abyss.deadlineUs);
      boss = state.enemies.find(enemy => enemy.id === state.abyss.bossId);
      assert.equal(boss.hp, remaining);
    }
    kill(state, boss);
    if (round < 4) {
      assert.equal(state.abyss.round, round + 1);
      assert.equal(state.workerHidden, undefined);
      assert.deepEqual(state.structures.map(unit => ({ x: unit.x, y: unit.y })), original);
    } else {
      assert.equal(state.abyss.phase, "rebirth");
      assert.equal(state.abyss.dragonLayer, 1);
      const position = { x: boss.x, y: boss.y };
      state = structuredClone(state);
      advance(state, state.abyss.deadlineUs);
      const dragon = state.enemies.find(enemy => enemy.id === state.abyss.bossId);
      assert.deepEqual({ x: dragon.x, y: dragon.y }, position);
      assert.equal(dragon.unitId, "ma99");
      assert.equal(dragon.manaMax, 10000);
    }
  }
  assert.equal(state.inventory.filter(item => item.itemId === "i800").length, 1);
  assert.equal(state.inventory.filter(item => item.itemId === "i237").length, 2);
  assert.equal(state.progressionBossRewarded, true);
});

test("abyss shop dagger blinks 1000 units during combat on non-building terrain", () => {
  const state = bossFixture("abyss", "hell");
  const hero = { ...map.worker, id: 900, templateId: "H003", pending: null, radius: 72,
    hero: newHero("H003"), qualification: null, population: 20 };
  state.structures = [hero];
  state.gold = 3000;
  kill(state, state.enemies.find(enemy => enemy.unitId === "mBOS"));
  advance(state, state.abyss.deadlineUs);
  const purchase = command(state, {type:"buy-special", shop:"abyss", itemId:"i234", towerId:900});
  assert.ok(purchase.ok);
  const cast = {type:"cast-equipment", itemId:purchase.createdId, towerId:900,
    point:{x:hero.x + 1300, y:hero.y}};
  assert.equal(command(state, cast).reason, "closed");
  assert.ok(command(state, {type:"select-abyss-hero", towerId:900}).ok);
  hero.mana = hero.manaMaximum = 500;
  hero.manaLastUs = state.queue.nowUs;
  const start = hero.x;
  assert.ok(command(state, cast).ok);
  assert.equal(hero.teleportReadyUs.i234, state.queue.nowUs + 5 * second);
  assert.equal(command(state, cast).reason, "cooldown");
  advance(state, state.queue.nowUs + 100000);
  assert.equal(hero.x - start, 1000);
});
