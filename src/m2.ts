import { pairPlayers } from "./game/m2/coop.ts";
import type { openRoom } from "./m2-room.ts";
import { newProgression, masteryHeroes, extremeAttributeFragments, type Progression } from "./game/m2/progression.ts";
import choiceRewards from "./game/v17/choice-rewards.json" with { type: "json" };
import activities from "./game/v17/activities.json" with { type: "json" };
import { gameModes, modeWave, type ModeSelection, type GameMode } from "./game/m2/modes.ts";
import type { OverBudgetSlice, SimulationInput, SimulationOutput } from "./m2-simulation-protocol.ts";
import { createCommandUI } from "./m2-command.ts";
import battleMusicUrl from "./assets/original-map/audio/BG_1.mp3";
import abyssBattleMusicUrl from "./assets/original-map/audio/BG_2.mp3";
import { prependOriginalIcon, setCommandIcon } from "./m2-icons.ts";
import { isDivineBook } from "./game/m2/divine.ts";
import { appearanceChoice, appearanceChoices, appearanceSlots, appearanceUnlocked, type Appearance, type AppearanceSlot } from "./game/m2/appearance.ts";
import { blackWeightPrice, configuration, summonCards, cardTemplates, directBuilds, firelordSkin, itemFields, items, openingChoices, ordinaryGoods, shopGoods, prayerBooks, qualificationChains, towerLevels, waveRewards, workerTowers } from "./game/m2/content.ts";
import { alchemistForms, dragonForms, lycanFormRanks } from "./game/m2/content.ts";
import { weapons } from "./game/m2/combat.ts";
import { activeHeroSkill, artilleryItems, attackOrb, bearAbilities, bloodlustTargets, canChooseOpening, canMoveItem, circleId, containmentLimit, containmentPoints, controlEquipmentTargets, flameArrowTargets, heroAllySpellTargets, heroSkins, heroSkinBase, heroSpellTargets, inspectBuildPlacement, mysteryRefreshLimit, isActiveTowerEquipment, isKnowledgeBook, isTargetedEquipment, creditTime, doomAbilities, drain, enqueue, eventInProgress, newMatch, purgeTargets, qualified, restoreHeroState, spendableScore, towerSpellTargets, transmuteTargets, usableWorkerItem, wolfTargets, type Action, type Match } from "./game/m2/match.ts";
import { createM3SaveStore, StaleM3Checkpoint, withM2Archive, type Checkpoint } from "./game/m2/save.ts";
import { learnableSkills, learningLevel } from "./game/m2/hero.ts";
import { talentChoices, talentRules } from "./game/m2/talents.ts";
import { challengeFamilyCount, challengeTemplates } from "./game/m2/shops.ts";
import { heroExchangeOffers, mallHeroLimit, weeklyHero, weeklyHeroes } from "./game/m2/hero-exchange.ts";
import { eventBoxes, eventBoxCost, eventBoxOffers } from "./game/m2/event-boxes.ts";
import { emptySeasons, seasonDefinitions, seasonNames, seasonTitles, startSeasons, type Seasons } from "./game/m2/seasons.ts";
import { pointTowerSpell, towerSpells } from "./game/m2/tower-spells.ts";
import { heroAutoCastOrder, heroSpellTargetMode, isCastableHeroSkill, invokerSkillNames, type HeroSpell } from "./game/m2/hero-spells.ts";
import { waves } from "./game/m2/waves.ts";
import { mapVersion } from "./game/m2/map.ts";
import { createM2Scene } from "./m2-scene.ts";
import { createM2Portrait } from "./m2-portrait.ts";
import { readAsset, subscribeAssets } from "./m2-loading.ts";
import simulationWorkerUrl from "./m2-simulation-worker.ts?worker&url";
import "./m2.css";

type Profile = { progression?: Progression; score: number; claims: string[]; seasons?: Seasons; enabledSkins?: string[]; appearance?: Appearance; activityScore?: number; fragments?: number; openGiftNum?: number };
type Saved = Checkpoint<Profile, Match>;
type Head = Pick<Saved, "revision" | "activeMatchId">;
type Placement = Extract<Action, { type: "build-worker-tower" | "build-card" }>;
type Build = { key: string; label: string; action: Omit<Extract<Placement, { type: "build-worker-tower" }>, "point"> |
  Omit<Extract<Placement, { type: "build-card" }>, "point"> };

const el = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const weightEffectContainer = el("black-weight-effect");
const weightEffectView = createM2Portrait(weightEffectContainer, () => undefined, { uiPlane: true });
let weightEffect: { id: string; startedMs?: number } | undefined;
window.addEventListener("pagehide", () => weightEffectView.dispose(), { once: true });

const loadingScreen = el("loading-screen");
const loadingProgress = el<HTMLProgressElement>("loading-progress");
let startupComplete = false;
const slowStartup = window.setTimeout(() => {
  if (!startupComplete && loadingScreen.getAttribute("aria-busy") === "true") el("loading-retry").hidden = false;
}, 15_000);
function loadingStage(title: string) {
  el("loading-title").textContent = title;
  el("loading-retry").hidden = true;
  loadingScreen.setAttribute("aria-busy", "true");
}
function loadingError(title: string, error: unknown) {
  el("loading-title").textContent = title;
  el("loading-detail").textContent = error instanceof Error ? error.message : String(error);
  el("loading-retry").hidden = false;
  loadingScreen.setAttribute("aria-busy", "false");
}
loadingStage("正在读取档案");
el("loading-detail").textContent = "读取当前浏览器中的对局。";
subscribeAssets(state => {
  const detail = `${state.completed} / ${state.total} 项资源 · 已读取 ${(state.bytes / 1_000_000).toFixed(1)} MB`;
  const failure = state.failures[0];
  if (!startupComplete) {
    if (state.total) {
      loadingProgress.max = state.total;
      loadingProgress.value = state.completed;
      el("loading-detail").textContent = failure ? `${failure.label}：${failure.message}` : detail;
    }
    return;
  }
  el("asset-status").hidden = state.pending === 0 && !failure;
  el("asset-detail").textContent = failure ? `资源加载失败：${failure.label}，${failure.message}` : `正在加载单位外观 · ${detail}`;
  el("asset-retry").hidden = !failure;
});
el<HTMLButtonElement>("asset-retry").onclick = async () => {
  const button = el<HTMLButtonElement>("asset-retry");
  button.disabled = true;
  try {
    await draw!.retryModels();
    el("asset-status").hidden = true;
  } catch (error) {
    el("asset-status").hidden = false;
    el("asset-detail").textContent = error instanceof Error ? error.message : String(error);
    button.hidden = false;
  } finally {
    button.disabled = false;
  }
};

function showText(element: HTMLElement, text: string) {
  if (element.textContent !== text) element.textContent = text;
}
const drawNames = { i001: "蓝卡", i002: "橙卡", i003: "红卡", i005: "黑卡" };
const rejection = {
  unreachable: "工人无法到达，请换个位置。",
  opening: "请先使用特制橙色卡片，或检查开局卡是否已选", placement: "此处不可建造", resources: "资源或人口不足",
  missing: "对象已变化或操作不可用", learning: "技能点不足或尚未满足学习条件", range: "工人距离目标过远", stock: "当前无库存", cooldown: "操作仍在冷却", equipment: "目标无法携带，物品留在其位置", full: "背包已满", materials: "材料不符合操作条件", closed: "商店尚未开放",
};

function record(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

const nonnegativeInteger = (value: unknown) =>
  typeof value === "number" && Number.isSafeInteger(value) && value >= 0;
const finite = (value: unknown): value is number => typeof value === "number" && Number.isFinite(value);
const point = (value: unknown) => record(value) && finite(value.x) && finite(value.y);

function validPriestessState(unit: Record<string, unknown>) {
  const rank = (value: unknown) => nonnegativeInteger(value) && Number(value) >= 1 && Number(value) <= 6;
  return (unit.priestessAuras === undefined || record(unit.priestessAuras) && Object.entries(unit.priestessAuras).every(([skill, aura]) =>
    ["A290", "A291"].includes(skill) && record(aura) && rank(aura.rank) && [aura.untilUs, aura.token].every(nonnegativeInteger))) &&
    (unit.priestessBuffs === undefined || record(unit.priestessBuffs) && Object.entries(unit.priestessBuffs).every(([skill, buffs]) =>
      ["A290", "A291"].includes(skill) && record(buffs) && Object.entries(buffs).every(([id, buff]) =>
        nonnegativeInteger(Number(id)) && record(buff) && rank(buff.rank) && nonnegativeInteger(buff.untilUs)))) &&
    (unit.priestessLeap === undefined || record(unit.priestessLeap) && nonnegativeInteger(unit.priestessLeap.token) &&
      finite(unit.priestessLeap.height) && Number(unit.priestessLeap.height) >= 0 && Number(unit.priestessLeap.height) <= 200);
}

function validOmniState(unit: Record<string, unknown>) {
  return [unit.trollFervor,unit.trollFocus].every(buffs=>buffs===undefined || record(buffs) && Object.entries(buffs).every(([id,buff])=>
    nonnegativeInteger(Number(id)) && record(buff) && nonnegativeInteger(buff.untilUs) && finite(buff.amount) && Number(buff.amount)>=0 && Number(buff.amount)<=1)) &&
    (unit.livingArmor===undefined || record(unit.livingArmor) && Object.entries(unit.livingArmor).every(([id,buff])=>nonnegativeInteger(Number(id)) && record(buff) && nonnegativeInteger(buff.untilUs) && finite(buff.attack) && Number(buff.attack)>=100 && Number(buff.attack)<=600)) &&
    [unit.abyssStunUntilUs,unit.abyssDegenerationUntilUs,unit.abyssWingUntilUs,unit.abyssBanishUntilUs,unit.natureAuraUntilUs,unit.livingArmorTargetId].every(value=>value===undefined||nonnegativeInteger(value)) &&
    (unit.trollFervorFxUntilUs===undefined || nonnegativeInteger(unit.trollFervorFxUntilUs)) && [unit.purificationTargetId,unit.heavenlyGraceTargetId].every(value=>value===undefined||nonnegativeInteger(value)) &&
    (unit.purification === undefined || record(unit.purification) &&
      [unit.purification.token,unit.purification.untilUs,unit.purification.bonus].every(nonnegativeInteger)) &&
    (unit.heavenlyGrace === undefined || record(unit.heavenlyGrace) &&
      [unit.heavenlyGrace.token,unit.heavenlyGrace.untilUs].every(nonnegativeInteger) &&
      [unit.heavenlyGrace.amount,unit.heavenlyGrace.armor].every(value=>finite(value)&&Number(value)>=0) &&
      (unit.heavenlyGrace.attribute===undefined||["STR","AGI","INT"].includes(String(unit.heavenlyGrace.attribute)))) &&
    [unit.centaurStrength,unit.centaurInnerFire,unit.centaurBerserk].every(buff => buff === undefined ||
      record(buff) && [buff.token,buff.untilUs].every(nonnegativeInteger)) &&
    (unit.centaurStrength === undefined || record(unit.centaurStrength) && nonnegativeInteger(unit.centaurStrength.amount) &&
      Number(unit.centaurStrength.amount) >= 5 && Number(unit.centaurStrength.amount) <= 120) &&
    (unit.centaurInnerFire === undefined || record(unit.centaurInnerFire) && unit.centaurInnerFire.armor === 5) &&
    (unit.centaurBerserk === undefined || record(unit.centaurBerserk) && unit.centaurBerserk.damageTaken === 2) &&
    (unit.guardianAngel===undefined||record(unit.guardianAngel)&&Object.entries(unit.guardianAngel).every(([id,buff])=>
      nonnegativeInteger(Number(id))&&record(buff)&&nonnegativeInteger(buff.rank)&&Number(buff.rank)>=1&&Number(buff.rank)<=6&&nonnegativeInteger(buff.untilUs)));
}

function validSeasons(value: unknown) {
  return value === undefined || record(value) && seasonNames.every(name => {
    const progress = value[name];
    if (progress === undefined && name !== "spring" && name !== "summer") return true;
    return record(progress) && nonnegativeInteger(progress.points) && Number(progress.points) <= 300 &&
      record(progress.counts) && Object.entries(progress.counts).every(([id, count]) =>
        /^[1-9]$/.test(id) && nonnegativeInteger(count)) &&
      Array.isArray(progress.nodes) && progress.nodes.every(node => nonnegativeInteger(node) && node >= 1 && node <= 30) &&
      Array.isArray(progress.unlocks) && progress.unlocks.every(unlock => typeof unlock === "string");
  });
}

function validAppearance(value: unknown): value is Appearance | undefined {
  if (value === undefined) return true;
  return record(value) && Object.entries(value).every(([slot, choice]) =>
    appearanceSlots.includes(slot as AppearanceSlot) && typeof choice === "string" && !!appearanceChoice(slot as AppearanceSlot, choice));
}

function validProgression(value: unknown) {
  if (value === undefined) return true;
  return record(value) && [value.masteryPool,value.extremeCleared,value.extremeBossKills,value.eliteCleared,value.endlessBest,value.abyssBest].every(nonnegativeInteger) &&
    Number(value.extremeCleared)<=80 && Number(value.extremeBossKills)<=150 && Number(value.eliteCleared)<=9 && typeof value.firePortrait==="boolean" &&
    record(value.heroMastery) && Object.entries(value.heroMastery).every(([id,points])=>masteryHeroes.some(hero=>hero.id===id) && nonnegativeInteger(points) && Number(points)<=5500) &&
    Array.isArray(value.eliteItems) && new Set(value.eliteItems).size===value.eliteItems.length && value.eliteItems.every(id=>nonnegativeInteger(id) && Number(id)>=1 && Number(id)<=54) &&
    record(value.elitePity) && Object.entries(value.elitePity).every(([level,chance])=>Number.isInteger(Number(level)) && Number(level)>=1 && Number(level)<=9 && nonnegativeInteger(chance) && Number(chance)>=30 && Number(chance)<=105);
}

function validProfile(value: unknown): value is Profile {
  return record(value) && validProgression(value.progression) && nonnegativeInteger(value.score) && validAppearance(value.appearance) &&
    [value.activityScore, value.fragments, value.openGiftNum].every(amount => amount === undefined || nonnegativeInteger(amount)) &&
    Array.isArray(value.claims) && value.claims.every(claim => typeof claim === "string") && validSeasons(value.seasons) && (value.enabledSkins === undefined ||
      Array.isArray(value.enabledSkins) && value.enabledSkins.every(id => typeof id === "string"));
}

function validHero(value: unknown) {
  return record(value) && nonnegativeInteger(value.level) && Number(value.level) >= 1 && Number(value.level) <= 30 &&
    nonnegativeInteger(value.xp) && nonnegativeInteger(value.points) &&
    (value.masteryLevel===undefined || nonnegativeInteger(value.masteryLevel) && Number(value.masteryLevel)<=10) &&
    (value.skinAttributeBonus===undefined || [10,30,40].includes(Number(value.skinAttributeBonus))) &&
    [value.skinStrengthBonus,value.skinManaPenalty].every(value=>value===undefined || finite(value) && Number(value)>=0) &&
    (value.awakening===undefined || ["STR","AGI","INT","attack"].includes(String(value.awakening))) &&
    (value.scepterStone===undefined || value.scepterStone===true) &&
    (value.mapBenefitsApplied===undefined || value.mapBenefitsApplied===true) &&
    (value.extremeFragmentsApplied===undefined || value.extremeFragmentsApplied===true) &&
    (value.penetrationAgility === undefined || nonnegativeInteger(value.penetrationAgility)) &&
    (value.centaurStrengthGranted === undefined || nonnegativeInteger(value.centaurStrengthGranted)) &&
    (value.morphTrainingGranted === undefined || nonnegativeInteger(value.morphTrainingGranted)) &&
    (value.ownedGrowthBonus===undefined || nonnegativeInteger(value.ownedGrowthBonus) && Number(value.ownedGrowthBonus)<=90) &&
    (value.talentAttributes === undefined || nonnegativeInteger(value.talentAttributes)) &&
    (value.divineForm === undefined || record(value.divineForm) && typeof value.divineForm.id === "string" &&
      (value.divineForm.id === "P200" ? value.divineForm.stars === 1 :
        /^P2(?:0[1-9]|1[0-9]|2[0-2])$/.test(value.divineForm.id) && nonnegativeInteger(value.divineForm.stars) &&
        Number(value.divineForm.stars) >= 1 && Number(value.divineForm.stars) <= 10)) &&
    (value.growthBonus === undefined || record(value.growthBonus) && nonnegativeInteger(value.growthBonus.attack) &&
      finite(value.growthBonus.modelScale) && Number(value.growthBonus.modelScale) > 0 &&
      (value.growthBonus.learnedIn === undefined || ["H021", "G059"].includes(String(value.growthBonus.learnedIn)))) &&
    record(value.ranks) && Object.values(value.ranks).every(nonnegativeInteger) &&
    (value.ranks.I424 === undefined || Number(value.ranks.I424) <= 6) &&
    Array.isArray(value.paid) && value.paid.every(id => typeof id === "string") &&
    record(value.natural) && [value.natural.STR, value.natural.AGI, value.natural.INT].every(finite);
}

function validArtilleryTarget(value: unknown) {
  return value === undefined || record(value) && (point(value.point) || nonnegativeInteger(value.objectId));
}

function validWeaponTiming(attack: unknown) {
  if (attack === undefined) return true;
  if (!record(attack)) return false;
  const { timing } = attack;
  return validArtilleryTarget(attack.artillery) && (attack.flakToken === undefined || nonnegativeInteger(attack.flakToken)) &&
    (timing === undefined || record(timing) && timing.version === 1 &&
    (timing.slot === 1 || timing.slot === 2) && finite(timing.rawRate) &&
    [timing.cycleUs, timing.pointUs, timing.recoveryUs, attack.startedUs, attack.readyUs].every(nonnegativeInteger) &&
    Number(timing.cycleUs) > 0 && typeof attack.winding === "boolean" &&
    [timing.cooldown, timing.windup, timing.backswing].every(phase => phase === undefined ||
      record(phase) && finite(phase.workUs) && Number(phase.workUs) >= 0 &&
      [phase.recordedUs, phase.dueUs, phase.timerId].every(nonnegativeInteger) &&
      Number(phase.dueUs) >= Number(phase.recordedUs)));
}

const PLAYER_COMMAND_TYPES = new Set(["give-item", "claim-welfare-gold", "blink-worker", "blink-circle", "sell-area", "buy-mystery-refresh", "exchange-fragments", "upgrade-lumber-mill", "forge-equipment", "spin-roulette", "buy-kill-reward", "choose-item-reward", "claim-owned-choice", "buy-hero-upgrade", "awaken-hero", "evolve-sword", "train-mastery", "set-mastery-portrait", "select-endless-wave", "select-abyss-hero", "detonate-mine", "set-invoker-sequence", "attack-ground", "attack-ground-item", "attack-with-wolf", "build-card", "build-worker-tower", "buy-book", "buy-event-box", "buy-item", "buy-special", "buy-weight", "cancel-construction", "cast-equipment", "cast-flame-arrow", "cast-hero", "cast-scepter-swap", "cast-talent", "cast-tower", "choose-appearance", "choose-opening", "choose-skin", "choose-talent", "claim-wave", "claim-worker-benefit", "draw", "drop-card", "drop-item", "exchange", "exchange-hero", "focus-target", "learn-skill", "move-wolf", "move-worker", "overdraft", "pick-up-card", "pick-up-item", "place-scout-ward", "recycle-tower", "reserve-challenge", "sell-item", "set-auto-mode", "set-snow-duration", "stop-tower-cast", "stop-wolf", "stop-worker", "swap-worker-slots", "toggle-flame-arrows", "toggle-morph", "toggle-worker-sharing", "transfer-item", "unit-order", "upgrade-tower", "use-book", "use-item"]);
function validPlayerCommand(value: unknown): boolean {
  if (!record(value) || typeof value.id !== "string" || typeof value.matchId !== "string" || !record(value.action)) return false;
  const action = value.action;
  if (!PLAYER_COMMAND_TYPES.has(String(action.type)) ||
      (action.queued !== undefined && typeof action.queued !== "boolean") ||
      (action.point !== undefined && !point(action.point))) return false;
  if (["move-worker", "move-wolf", "build-worker-tower", "build-card", "place-scout-ward",
       "attack-ground", "blink-worker", "blink-circle", "sell-area"].includes(String(action.type))) return point(action.point);
  if (action.type === "give-item") return nonnegativeInteger(action.itemId);
  if (action.type === "train-mastery") return typeof action.heroId==="string";
  if (action.type === "choose-item-reward") return nonnegativeInteger(action.itemId) && typeof action.resultId === "string";
  if (action.type === "claim-owned-choice") return ["SR","divine","artifact"].includes(String(action.kind)) && typeof action.resultId === "string";
  if (action.type === "buy-kill-reward") return typeof action.offer === "string";
  if (action.type === "forge-equipment") return typeof action.offer === "string";
  if (action.type === "set-mastery-portrait") return typeof action.enabled==="boolean";
  if (action.type === "select-endless-wave") return [1,50,100,150,200,250,300].includes(Number(action.wave));
  if (action.type === "buy-hero-upgrade") return ["i284","i285","i292","i297"].includes(String(action.itemId));
  if (action.type === "buy-mystery-refresh") return action.tier === 1 || action.tier === 2;
  if (action.type === "awaken-hero") return [action.itemId,action.towerId].every(nonnegativeInteger) && ["STR","AGI","INT","attack","scepter"].includes(String(action.direction));
  if (action.type === "evolve-sword") return [action.itemId,action.swordId].every(nonnegativeInteger) && typeof action.resultId === "string";
  if (action.type === "select-abyss-hero") return nonnegativeInteger(action.towerId);
  if (action.type === "detonate-mine") return [action.towerId,action.mineId].every(nonnegativeInteger);
  if (action.type === "set-invoker-sequence") return nonnegativeInteger(action.towerId) && typeof action.sequence === "string";
  if (action.type === "unit-order") return Number.isSafeInteger(action.unitId) &&
    ["hold", "patrol", "follow", "attack-move"].includes(String(action.order)) &&
    (action.order !== "follow" || Number.isSafeInteger(action.targetId)) &&
    (!["patrol", "attack-move"].includes(String(action.order)) || point(action.point));
  return true;
}

function validRun(value: unknown): value is Match {
  if (!record(value) || typeof value.matchId !== "string" || !record(value.queue) || !record(value.clock)) return false;
  if (!validProgression(value.progression)) return false;
  if (value.eliteBonuses!==undefined && (!record(value.eliteBonuses) || !Object.values(value.eliteBonuses).every(amount=>finite(amount) && Number(amount)>=0))) return false;
  if (![value.extremeStartingClears,value.extremeStartingBossKills].every(amount=>amount===undefined||nonnegativeInteger(amount))) return false;
  if (value.progressionBossRewarded!==undefined && value.progressionBossRewarded!==true) return false;
  if (value.walrusFlights !== undefined && (!record(value.walrusFlights) || !Object.entries(value.walrusFlights).every(([key, flight]) =>
    nonnegativeInteger(Number(key)) && record(flight) && point(flight) &&
    [flight.towerId, flight.targetId, flight.height, flight.step, flight.timerId].every(nonnegativeInteger) && Number(flight.step) < 80 &&
    finite(flight.attack) && Number(flight.attack) >= 0))) return false;
  if (value.iceBarriers !== undefined && (!Array.isArray(value.iceBarriers) || !value.iceBarriers.every(barrier =>
    record(barrier) && point(barrier) && [barrier.id, barrier.towerId, barrier.rank, barrier.untilUs, barrier.timerId].every(nonnegativeInteger) &&
    Number(barrier.rank) >= 1 && Number(barrier.rank) <= 6 && typeof barrier.skin === "boolean" &&
    Array.isArray(barrier.points) && barrier.points.length === 7 && barrier.points.every(point)))) return false;
  if (value.abyss!==undefined && (!record(value.abyss) ||
      ![value.abyss.round,value.abyss.dragonLayer,value.abyss.tries,value.abyss.timerId,value.abyss.deadlineUs,value.abyss.rankTimeUs,value.abyss.damage].every(nonnegativeInteger) ||
      Number(value.abyss.round)<1 || Number(value.abyss.round)>4 || Number(value.abyss.tries)>4 ||
      !["preparing","fighting","intermission","rebirth"].includes(String(value.abyss.phase)) ||
      ![value.abyss.heroId,value.abyss.bossId].every(id=>id===undefined||nonnegativeInteger(id)) ||
      value.abyss.remainingHp!==undefined && (!finite(value.abyss.remainingHp)||Number(value.abyss.remainingHp)<=0) ||
      value.abyss.helps!==undefined && !nonnegativeInteger(value.abyss.helps) ||
      value.abyss.musicStartedUs!==undefined && !nonnegativeInteger(value.abyss.musicStartedUs) ||
      !record(value.abyss.positions) || !Object.entries(value.abyss.positions).every(([id,position])=>(Number(id)===-1 || nonnegativeInteger(Number(id)))&&point(position)))) return false;
  if (value.mode!==undefined && (!record(value.mode) || !Object.hasOwn(gameModes,String(value.mode.mode)) || !nonnegativeInteger(value.mode.level) || Number(value.mode.level)>80 || !["finish","endless","abyss"].includes(String(value.mode.continuation)))) return false;
  if (value.battleStage!==undefined && !["main","endless","abyss"].includes(String(value.battleStage))) return false;
  if (![value.endlessWave,value.bossKills].every(value=>value===undefined||nonnegativeInteger(value))) return false;
  if (value.endlessStartWave !== undefined && ![1,50,100,150,200,250,300].includes(Number(value.endlessStartWave))) return false;
  if (value.extremeChallengeUsed !== undefined && value.extremeChallengeUsed !== true) return false;
  if (value.welfareGoldClaimed !== undefined && value.welfareGoldClaimed !== true) return false;
  if (value.weeklyHero !== undefined && (typeof value.weeklyHero !== "string" || !weeklyHeroes.includes(value.weeklyHero))) return false;
  if (value.circlePoint !== undefined && !point(value.circlePoint)) return false;
  for (const due of [value.circleReadyUs, value.saleReadyUs]) {
    if (due !== undefined && !nonnegativeInteger(due)) return false;
  }
  if (value.workerHidden !== undefined && value.workerHidden !== true) return false;
  if (![value.knifeUpgradePurchased,value.knifeUpgradeUsed].every(flag=>flag===undefined || flag===true)) return false;
  if (![value.starStoneUsed,value.breakthroughVoucherUsed].every(flag=>flag===undefined || flag===true)) return false;
  if (value.itemRewardClaims !== undefined && (!Array.isArray(value.itemRewardClaims) || !value.itemRewardClaims.every(id=>["i287","i298","i299"].includes(String(id))))) return false;
  if (value.ownedChoiceClaims !== undefined && (!Array.isArray(value.ownedChoiceClaims) || !value.ownedChoiceClaims.every(id=>["SR","divine","artifact"].includes(String(id))))) return false;
  if (value.spentKills!==undefined && !nonnegativeInteger(value.spentKills)) return false;
  if (value.mysteryRefreshUsed !== undefined && !nonnegativeInteger(value.mysteryRefreshUsed)) return false;
  if (value.mysteryRefreshTokens !== undefined && value.mysteryRefreshTokens !== 0 && value.mysteryRefreshTokens !== 1) return false;
  if (value.mysteryRefreshClaims !== undefined && (!Array.isArray(value.mysteryRefreshClaims) || value.mysteryRefreshClaims.length > 2 ||
      new Set(value.mysteryRefreshClaims).size !== value.mysteryRefreshClaims.length || !value.mysteryRefreshClaims.every(tier=>tier===1 || tier===2))) return false;
  if (value.lumberMill !== undefined && (!record(value.lumberMill) || !nonnegativeInteger(value.lumberMill.research) ||
      Number(value.lumberMill.research) > 20 || value.lumberMill.readyUs !== undefined && !nonnegativeInteger(value.lumberMill.readyUs))) return false;
  if (![value.forgingPurchases,value.forgingTokens].every(entry=>entry===undefined || nonnegativeInteger(entry))) return false;
  if (![value.lanternRewarded].every(flag=>flag===undefined || flag===true)) return false;
  if (![value.drumGoldRemaining,value.drumLumberRemaining].every(count=>count===undefined || nonnegativeInteger(count))) return false;
  if (value.lanterns!==undefined && (!Array.isArray(value.lanterns) || value.lanterns.length!==2 || !value.lanterns.every(flag=>record(flag) &&
      point(flag) && nonnegativeInteger(flag.id) && ["q094","q095"].includes(String(flag.templateId)) && (flag.lit===undefined || flag.lit===true)))) return false;
  if (value.roulette!==undefined && (!record(value.roulette) ||
      ![value.roulette.tier,value.roulette.tokens,value.roulette.position].every(nonnegativeInteger) ||
      Number(value.roulette.tier)<1 || Number(value.roulette.tier)>6 || Number(value.roulette.position)<1 || Number(value.roulette.position)>10 ||
      !Array.isArray(value.roulette.offers) || value.roulette.offers.length!==10 || !value.roulette.offers.every(reward=>record(reward) &&
        ["item","gold","lumber","score"].includes(String(reward.kind)) && nonnegativeInteger(reward.amount) &&
        (reward.kind!=="item" || typeof reward.itemId==="string" && (items.has(reward.itemId)||cardTemplates.has(reward.itemId)))) ||
      value.roulette.spin!==undefined && (!record(value.roulette.spin) || ![value.roulette.spin.step,value.roulette.spin.max,value.roulette.spin.timerId].every(nonnegativeInteger)))) return false;
  if (![value.awakeningPurchases,value.scepterStonePurchases].every(count=>count===undefined || nonnegativeInteger(count))) return false;
  if (value.endlessSelection !== undefined && (!record(value.endlessSelection) ||
      ![value.endlessSelection.opensUs,value.endlessSelection.deadlineUs,value.endlessSelection.timerId].every(nonnegativeInteger))) return false;
  if (value.endlessUnitId!==undefined && (typeof value.endlessUnitId!=="string" || !/^mw(?:0[1-4]|1[1-7])$/.test(value.endlessUnitId))) return false;
  if (value.rulesMode !== undefined && value.rulesMode !== "personal" && value.rulesMode !== "team-one") return false;
  if (value.playerOrders !== undefined && (!record(value.playerOrders) || !Object.entries(value.playerOrders).every(([key, orders]) =>
    Number.isSafeInteger(Number(key)) && record(orders) && Array.isArray(orders.waiting) && orders.waiting.length <= 35 &&
    orders.waiting.every(validPlayerCommand) && (orders.active === undefined || validPlayerCommand(orders.active))))) return false;
  if (value.unitStances !== undefined && (!record(value.unitStances) || !Object.entries(value.unitStances).every(([key, stance]) =>
    Number.isSafeInteger(Number(key)) && record(stance) && ["hold", "patrol", "follow", "attack-move"].includes(String(stance.kind)) &&
    point(stance.origin) && (stance.point === undefined || point(stance.point)) &&
    (stance.kind !== "follow" || Number.isSafeInteger(stance.targetId)) &&
    (!["patrol", "attack-move"].includes(String(stance.kind)) || point(stance.point))))) return false;
  const { queue, clock } = value;
  const eventTypes = new Set([
    "abyss-enemy-channel", "abyss-blast", "abyss-drain", "abyss-storm", "abyss-swarm", "abyss-swarm-return", "abyss-guard-end", "abyss-unit-debuff-end",
    "abyss-prepare", "abyss-fight", "abyss-birth", "abyss-timeout", "abyss-rebirth", "abyss-chicken", "abyss-contact",
    "endless-start", "endless-next", "endless-spawn", "endless-stop", "endless-choice-end", "endless-shop-close", "sword-armor-end", "feather-arrow", "giant-ring", "roulette-spin", "templar-buff-end", "death-coil", "aphotic-end", "elder-stomp", "elder-spirit-cast", "nethertoxin",
    "whirling-end", "timber-overload-end", "chakram", "nature-tree-end", "nature-aura-end", "tree-cut-end", "living-armor-end", "overgrowth-tick",
    "demon-form-end",
    "napalm-end", "flamebreak", "bat-burn", "firefly-intro", "firefly-start", "firefly-pulse",
    "cold-feet", "chilling-touch-end", "ice-vortex", "ice-vortex-end", "ice-blast-flight", "ice-blast-impact", "ice-blast-tick",
    "ghoul-rage-end", "open-wounds-end",
    "troll-speed-end", "troll-bash",
    "pudge-hook", "hook-soul-expire", "pudge-rot", "pudge-rot-aura", "pudge-regen", "dismember",
    "queen-poison-end", "sonic-rebate", "queen-blink",
    "techies-scan", "land-mine-explode",
    "arc-flux", "flux-slow-end", "magnetic-field",
    "midnight-pulse", "black-hole", "eidolon-split",
    "burrow-impact", "burrow-lift", "sand-storm", "epicenter",
    "arcane-bolt", "ancient-seal-end", "mystic-flare",
    "purification-hit", "omni-buff-end", "guardian-angel-end",
    "chronosphere", "time-lock-end",
    "riki-tricks",
    "priestess-aura", "priestess-buff-end", "priestess-leap",
    "earthshaker-aftershock", "assassinate-projectile", "storm-remnant", "ball-lightning", "overload-end",
    "phoenix-spirits", "phoenix-ray", "phoenix-supernova", "natures-aid", "frozen-sigil", "ice-shards", "ice-barrier",
    "untouchable-carrier-expire",
    "walrus-flight", "walrus-slow-end", "invoker-cooldown", "invoker-prepare", "sun-strike", "alacrity-end", "ghost-walk-end", "cold-snap-end", "cold-snap-stun", "emp-charge", "meteor-land", "meteor-roll", "ice-wall-tick", "forge-corrosion-end", "tornado-lift", "blast-control", "blast-slow-end", "priestess-star-hit", "priestess-star-second", "impale-lift", "lion-hex-tail", "lion-carrier-expire",
    "pit-pulse", "firestorm-impact", "firestorm-projectile", "firestorm-burn", "pit-net-end", "death-aura-end",
    "tide-wave-expire", "morph-shift", "morph-bolt",
    "lumber-mill-income", "lumber-mill-upgraded", "demon-image-sync", "will-o-wisp",
    "wild-axes", "boar-venom-end", "world-night-change", "dark-ascension-end", "void-slow", "void-carrier-expire", "void-slow-end",
    "tide-projectile", "tide-carrier-expire", "tide-corrosion-end", "ravage-step", "vacuum-tick", "vacuum-carrier-expire", "ion-shell-tick", "replica-expire",
    "razor-plasma", "razor-static-tick", "razor-static-end", "razor-storm-shot", "razor-storm-impact",
    "magnus-push", "empower-end", "magnus-carrier-expire", "illuminate-timeout", "spirit-wave", "illuminate-blind-end",
    "searing-chains", "searing-chains-release", "flame-guard", "sleight-of-fist",
    "quill-layers-end", "bristle-goo-armor-end", "bristle-goo-slow-end", "bristle-goo-carrier-end", "bristle-goo-projectile",
    "fatal-bonds-expire", "fatal-bonds-carrier-expire", "upheaval-progress", "upheaval-expire", "infernal-land", "infernal-immolation",
    "oracle-flame-end", "oracle-edict-end", "oracle-promise", "oracle-purge-step", "oracle-pause-end", "oracle-carrier-expire",
    "alchemist-restore-range", "alchemist-end", "lycan-restore-range", "lycan-end", "acid-cloud-tick", "acid-cloud-end", "goblin-greed-end",
    "focus-restore", "focus-carrier-expire", "shackle-projectile", "phantom-spear", "phantom-slow-end", "phantom-illusion",
    "nether-blast", "light-strike-intelligence", "decrepify-end", "life-drain-tick",
    "march-robot-launch", "rearm-finish",
    "bounty-projectile", "bounty-mark-end", "bounty-armor-end", "shadow-wind-boundary", "bounty-track-scan", "shadow-wind-expire",
    "cask-projectile", "witch-curse", "death-ward-area",
    "burning-spear", "berserker-blood", "inner-vitality", "life-break-slow-end",
    "dragon-restore-range", "dragon-end", "dragon-imprint", "dragon-imprint-end", "barrage-launch", "barrage-rocket", "flak-end",
    "calldown", "calldown-damage", "calldown-slow-end", "calldown-carrier-expire", "arcane-poison-end", "astral-intelligence-end",
    "duel-projectile", "duel-observe", "duel-unlock", "exorcism", "mana-counter-expire", "mana-void-projectile", "torrent-step", "tidebringer-ready", "fleet-release", "fleet-expire",
    "movement", "move-route", "worker-benefit", "start-wave", "spawn", "stop-wave", "welfare-spawn", "welfare-end",
    "divine-effect-end", "hero-spell-end", "spell-immunity-expire", "accuracy-expire", "jingu-expire", "jingu-hammer", "wraith-projectile", "native-slow-scan", "boulder-projectile", "bloodlust-scan", "ogre-repeat", "ogre-projectile", "nova-tick", "dark-pact-start", "dark-pact-tick", "essence-expire", "freezing-pulse", "freezing-end", "freezing-scepter", "storm-hammer", "requiem-carrier-expire", "wisp-link-tick", "wisp-overload-tick", "wisp-relocate", "zeus-cloud", "zeus-wrath-rebate", "spectre-refraction", "prophet-teleport", "death-pulse", "heartstopper-tick", "stone-gaze-end", "blade-storm-tick", "blade-storm-end", "eclipse-tick", "eclipse-end", "eclipse-hammer", "omnislash-tick", "omnislash-end", "bear-update", "bear-form-end", "bear-cast", "fury-swipes-end", "ursa-carrier-expire", "bear-frenzy-end", "doom-digest", "doom-retry", "doom-scorch", "doom-curse", "doom-blink", "doom-infernal", "coup-carrier-expire",
    "doom-projectile", "doom-poison-cast", "doom-poison", "doom-frost", "doom-frost-hit", "doom-drain", "doom-drain-end", "axe-bleed-impact", "axe-bleed-tick", "axe-cull-rebate", "soul-burn-end", "soul-burn-focus", "weapon-backswing-end", "weapon-rate-end", "equipment-volley", "ice-path-impact", "auto-control-equipment", "equipment-hex-end",
    "boss-timeout", "command", "finish-construction", "commit-talent", "challenge-spawn", "weapon-fire", "weapon-ready", "weapon-impact", "spawn-rune", "demonflame", "scepter-swap", "hero-spell", "tower-spell", "sword-rain-emit", "sword-rain-travel", "spell-sweep", "contract-expire", "magic-arrow", "magic-arrow-restore", "hero-leash", "summon-expire", "detector-expire", "mana-debt", "spell-zones", "equipment-snow", "equipment-seal-end", "equipment-doom-impact", "equipment-hex-damage", "equipment-frost", "equipment-lightning", "equipment-burn", "immolation", "disease-tick", "poison-tick", "equipment-teleport", "frost-expire", "avalanche", "stun-expire", "tree-grab-expire", "enemy-cast", "enemy-speed-expire", "enemy-summon-expire", "enemy-form-end", "enemy-egg-end",
  ]);
  const validStock = (stock: unknown) => stock === undefined || record(stock) &&
    Object.entries(stock).every(([id, count]) => items.has(id) && nonnegativeInteger(count) && Number(count) <= 4);
  return validSeasons(value.seasons) && validAppearance(value.appearance) &&
    [value.seasonScore, value.seasonRevision, value.seasonalChallengeUnlocks, value.transmuteReadyUs].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
    [value.seasonalFourHeroes, value.seasonalOverdraftSurvival, value.seasonalSacrificeMax].every(entry => entry === undefined || entry === true) &&
    validStock(value.mysteryStock) && validStock(value.challengeStock) &&
    (value.waveRewardSlots === undefined || Array.isArray(value.waveRewardSlots) &&
      value.waveRewardSlots.length === waveRewards.length && value.waveRewardSlots.every(status => nonnegativeInteger(status) && status <= 3)) &&
    (value.mysteryRefreshed === undefined || typeof value.mysteryRefreshed === "boolean") &&
    (value.scoreShopClaimed === undefined || value.scoreShopClaimed === true) &&
    (value.scoreHeroClaimed === undefined || value.scoreHeroClaimed === true) &&
    (value.mallHeroClaims === undefined || Array.isArray(value.mallHeroClaims) && value.mallHeroClaims.length <= mallHeroLimit(41) &&
      new Set(value.mallHeroClaims).size === value.mallHeroClaims.length &&
      value.mallHeroClaims.every(id => typeof id === "string" && heroExchangeOffers.get(id)?.cost === 0)) &&
    [value.activityScore, value.fragments, value.eventScore, value.startingScore, value.spentScore].every(amount => amount === undefined || nonnegativeInteger(amount)) &&
    (value.bladeStorms === undefined || record(value.bladeStorms) && Object.values(value.bladeStorms).every(storm =>
      record(storm) && point(storm) && [storm.towerId, storm.untilUs, storm.raw].every(nonnegativeInteger))) &&
    (value.movementAnchorUs === undefined || nonnegativeInteger(value.movementAnchorUs)) &&
    (value.worldNight === undefined || typeof value.worldNight === "boolean") &&
    (value.wildAxes === undefined || record(value.wildAxes) && Object.values(value.wildAxes).every(cast =>
      record(cast) && [cast.towerId, cast.step, cast.timerId].every(nonnegativeInteger) && point(cast.crossing) &&
      Array.isArray(cast.turns) && cast.turns.length === 2 && cast.turns.every(point) &&
      Array.isArray(cast.axes) && cast.axes.length === 2 && cast.axes.every(axe => record(axe) && point(axe) &&
        nonnegativeInteger(axe.id) && Array.isArray(axe.hit) && axe.hit.every(nonnegativeInteger)))) &&
    (value.ionShells === undefined || record(value.ionShells) && Object.values(value.ionShells).every(shell =>
      record(shell) && [shell.towerId, shell.timerId, shell.remaining].every(nonnegativeInteger) &&
      finite(shell.amount) && (shell.corpsePoint === undefined || point(shell.corpsePoint)))) &&
    (value.razorStorms === undefined || record(value.razorStorms) && Object.values(value.razorStorms).every(storm =>
      record(storm) && point(storm) && [storm.id, storm.towerId, storm.intervalUs, storm.untilUs, storm.inFlight].every(nonnegativeInteger) &&
      (storm.targetId === undefined || nonnegativeInteger(storm.targetId)))) &&
    (value.iceWalls === undefined || record(value.iceWalls) && Object.values(value.iceWalls).every(wall => record(wall) &&
      [wall.towerId,wall.startedUs,wall.untilUs,wall.iceRank,wall.fireRank].every(nonnegativeInteger) &&
      Number(wall.iceRank)<=7 && Number(wall.fireRank)<=7 && ["q081","q090"].includes(String(wall.visual)) &&
      Array.isArray(wall.segments) && [7,11].includes(wall.segments.length) &&
      wall.segments.every(segment=>record(segment)&&point(segment)&&nonnegativeInteger(segment.id)))) &&
    (value.shadowWindAuras === undefined || record(value.shadowWindAuras) && Object.values(value.shadowWindAuras).every(aura =>
      point(aura) && record(aura) && nonnegativeInteger(aura.untilUs))) &&
    (value.fatalBonds === undefined || record(value.fatalBonds) && Object.values(value.fatalBonds).every(group =>
      record(group) && nonnegativeInteger(group.untilUs) && Array.isArray(group.members) && group.members.every(nonnegativeInteger))) &&
    (value.fatalBondsCarrier === undefined || record(value.fatalBondsCarrier) && point(value.fatalBondsCarrier) &&
      [value.fatalBondsCarrier.id, value.fatalBondsCarrier.untilUs].every(nonnegativeInteger)) &&
    (value.upheavalAuras === undefined || record(value.upheavalAuras) && Object.values(value.upheavalAuras).every(aura =>
      record(aura) && point(aura) && [aura.towerId, aura.untilUs, aura.rank, aura.stage].every(nonnegativeInteger) &&
      (aura.visual === "q040" || aura.visual === "q044") && (aura.progressTimer === undefined || nonnegativeInteger(aura.progressTimer)))) &&
    (value.witchCurses === undefined || record(value.witchCurses) && Object.values(value.witchCurses).every(curse =>
      record(curse) && nonnegativeInteger(curse.towerId) && finite(curse.rate) && Array.isArray(curse.targets) &&
      curse.targets.every(target => record(target) && nonnegativeInteger(target.id) && finite(target.hp)))) &&
    (value.lifeDrains === undefined || record(value.lifeDrains) && Object.values(value.lifeDrains).every(drain =>
      record(drain) && [drain.targetId, drain.timerId, drain.rank, drain.endUs].every(nonnegativeInteger) &&
      (drain.skillId === "A103" || drain.skillId === "A176") && (drain.carrier === undefined ||
        record(drain.carrier) && point(drain.carrier) && nonnegativeInteger(drain.carrier.id) && finite(drain.carrier.hp) &&
        typeof drain.carrier.active === "boolean"))) &&
    (value.dragonImprints === undefined || record(value.dragonImprints) && Object.values(value.dragonImprints).every(mark =>
      record(mark) && point(mark.point) && [mark.towerId, mark.untilUs, mark.period].every(nonnegativeInteger))) &&
    (value.acidClouds === undefined || record(value.acidClouds) && Object.values(value.acidClouds).every(cloud =>
      record(cloud) && point(cloud.point) && nonnegativeInteger(cloud.towerId) && nonnegativeInteger(cloud.rank) &&
      Number(cloud.rank) >= 1 && Number(cloud.rank) <= 6 && finite(cloud.amount))) &&
    (value.ghostFleets === undefined || record(value.ghostFleets) && Object.values(value.ghostFleets).every(fleet =>
      record(fleet) && point(fleet.source) && point(fleet.point) && nonnegativeInteger(fleet.towerId) && finite(fleet.amount) &&
      (fleet.visual === "T079" || fleet.visual === "T080") && Array.isArray(fleet.seen) && fleet.seen.every(nonnegativeInteger))) &&
    (value.freezingFields === undefined || record(value.freezingFields) &&
      Object.values(value.freezingFields).every(field => record(field) && point(field.point) &&
        [field.towerId, field.endsUs, field.rank].every(nonnegativeInteger) && Number(field.rank) >= 1 && Number(field.rank) <= 6 &&
        Array.isArray(field.carrierIds) && field.carrierIds.length === 3 && field.carrierIds.every(nonnegativeInteger))) &&
    (value.eventBoxReadyUs === undefined || record(value.eventBoxReadyUs) &&
      Object.entries(value.eventBoxReadyUs).every(([group, time]) => ["I007", "I009"].includes(group) && nonnegativeInteger(time))) &&
    (value.welfareResult === undefined || record(value.welfareResult) &&
      [value.welfareResult.wave, value.welfareResult.atUs, value.welfareResult.gold].every(nonnegativeInteger) &&
      finite(value.welfareResult.damage) && Number(value.welfareResult.damage) >= 0) &&
    (value.towerDamage === undefined || record(value.towerDamage) &&
      Object.entries(value.towerDamage).every(([id, entry]) => nonnegativeInteger(Number(id)) && record(entry) &&
        finite(entry.total) && Number(entry.total) >= 0 && Array.isArray(entry.samples) &&
        entry.samples.every(sample => record(sample) && nonnegativeInteger(sample.atUs) &&
          finite(sample.amount) && Number(sample.amount) >= 0))) &&
    (value.killScore === undefined || nonnegativeInteger(value.killScore)) &&
    (value.kills === undefined || nonnegativeInteger(value.kills)) &&
    (value.battleAnimations === undefined || Array.isArray(value.battleAnimations) &&
      value.battleAnimations.every(effect => record(effect) && point(effect) && nonnegativeInteger(effect.atUs) &&
        (effect.enemyId === undefined || nonnegativeInteger(effect.enemyId)) &&
        (effect.allyId === undefined || nonnegativeInteger(effect.allyId)) &&
        (effect.opacity === undefined || finite(effect.opacity) && Number(effect.opacity)>=0 && Number(effect.opacity)<=1) &&
        (effect.scale === undefined || finite(effect.scale) && Number(effect.scale) > 0) &&
        (effect.instanceId === undefined || nonnegativeInteger(effect.instanceId)) &&
        (effect.attachment === undefined || ["origin","head","overhead","chest","hand left","hand right"].includes(String(effect.attachment)) &&
          (nonnegativeInteger(effect.allyId)||nonnegativeInteger(effect.enemyId))) &&
        (effect.durationUs === undefined || nonnegativeInteger(effect.durationUs)) &&
        (effect.unitId !== "T583" || effect.kind !== "model-effect" || point(effect.target) && nonnegativeInteger(effect.durationUs) && Number(effect.durationUs)>0) &&
        typeof effect.unitId === "string" && (effect.kind === "walrus-caption" || effect.kind === "death" || effect.kind === "revive" || effect.kind === "artillery-impact" || effect.kind === "stomp-impact" ||
          effect.kind === "relocation-impact" || effect.kind === "model-effect" || effect.kind === "ice-shard" ||
          (effect.kind === "heal-link" || effect.kind === "weapon-link" || effect.kind === "spell-link") && point(effect.target)))) &&
    (value.damageEvents === undefined || Array.isArray(value.damageEvents) && value.damageEvents.every(hit =>
      record(hit) && point(hit) && finite(hit.amount) && nonnegativeInteger(hit.atUs))) &&
    (value.recentHits === undefined || Array.isArray(value.recentHits) && value.recentHits.length <= 64 &&
      value.recentHits.every(hit => record(hit) && point(hit) && finite(hit.amount) &&
        [hit.atUs, hit.targetId].every(nonnegativeInteger) && Number.isSafeInteger(hit.casterId))) &&
    (value.swordRainImpacts === undefined || Array.isArray(value.swordRainImpacts) && value.swordRainImpacts.every(entry =>
      record(entry) && point(entry) && nonnegativeInteger(entry.atUs))) &&
    (value.challengeReadyUs === undefined || nonnegativeInteger(value.challengeReadyUs)) &&
    (value.challengeStages === undefined || Array.isArray(value.challengeStages) && value.challengeStages.length === challengeFamilyCount &&
      value.challengeStages.every(stage => nonnegativeInteger(stage) && stage <= 3)) &&
    (value.challenges === undefined || record(value.challenges) && Object.values(value.challenges).every(entry =>
      record(entry) && challengeTemplates.some(template => template.unitId === entry.unitId) &&
      nonnegativeInteger(entry.remaining) && nonnegativeInteger(entry.timer))) &&
    (value.talent === undefined || record(value.talent) && typeof value.talent.id === "string" && talentRules.has(value.talent.id) &&
      [value.talent.rank, value.talent.readyUs, value.talent.busyUntilUs].every(nonnegativeInteger) &&
      Number(value.talent.rank) >= 1 && Number(value.talent.rank) <= 5) &&
    typeof queue.nowUs === "number" && nonnegativeInteger(queue.nowUs) &&
    nonnegativeInteger(queue.nextSequence) && Array.isArray(queue.pending) &&
    queue.pending.every(event => record(event) && typeof event.dueUs === "number" &&
      nonnegativeInteger(event.dueUs) && event.dueUs >= (queue.nowUs as number) &&
      [event.sequence, event.timerId, event.periodUs].every(nonnegativeInteger) &&
      record(event.payload) && typeof event.payload.type === "string" && eventTypes.has(event.payload.type) &&
      (event.payload.type !== "untouchable-carrier-expire" || point(event.payload.point) &&
        [event.payload.ownerId, event.payload.targetId, event.payload.rank].every(nonnegativeInteger) &&
        Number(event.payload.rank) >= 1 && Number(event.payload.rank) <= 3 && event.periodUs === 0) &&
      (event.payload.type !== "nether-blast" || point(event.payload.point) && nonnegativeInteger(event.payload.towerId) && finite(event.payload.damage) &&
        (event.payload.visual === "WispExplode" || event.payload.visual === "PsiWave")) &&
      (event.payload.type !== "light-strike-intelligence" || point(event.payload.point) && record(event.payload.source) &&
        point(event.payload.source) && nonnegativeInteger(event.payload.source.id) &&
        typeof event.payload.source.templateId === "string" && towerLevels.has(event.payload.source.templateId) &&
        finite(event.payload.damage) && Number(event.payload.damage) >= 0 &&
        finite(event.payload.radius) && [300,350,400,450,500,600].includes(event.payload.radius) && event.periodUs === 0) &&
      (event.payload.type !== "decrepify-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "life-drain-tick" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "march-robot-launch" || point(event.payload.point) && point(event.payload.direction) &&
        [event.payload.towerId, event.payload.sourceId, event.payload.index].every(nonnegativeInteger) &&
        Number(event.payload.index) <= 143 && finite(event.payload.amount)) &&
      (event.payload.type !== "rearm-finish" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "earthshaker-aftershock" || nonnegativeInteger(event.payload.towerId) && event.periodUs === 0) &&
      (event.payload.type !== "storm-remnant" || [event.payload.towerId, event.payload.remnantId].every(nonnegativeInteger) && event.periodUs === 200000) &&
      (event.payload.type !== "ball-lightning" || nonnegativeInteger(event.payload.towerId) && Number(event.periodUs) > 0) &&
      (event.payload.type !== "overload-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "ice-shards" || nonnegativeInteger(event.payload.towerId) && event.periodUs === 50000) &&
      (event.payload.type !== "ice-barrier" || nonnegativeInteger(event.payload.barrierId) && event.periodUs === 1000000) &&
      (!["natures-aid", "frozen-sigil"].includes(event.payload.type) || nonnegativeInteger(event.payload.towerId) && event.periodUs === 1000000) &&
      (!["phoenix-spirits", "phoenix-ray", "phoenix-supernova"].includes(event.payload.type) ||
        nonnegativeInteger(event.payload.towerId) && event.periodUs === (event.payload.type === "phoenix-spirits" ? 30000 : event.payload.type === "phoenix-ray" ? 100000 : 1000000)) &&
      (event.payload.type !== "assassinate-projectile" || point(event.payload.position) && record(event.payload.source) && point(event.payload.source) &&
        [event.payload.source.id, event.payload.towerId, event.payload.targetId, event.payload.travelUs, event.payload.rank].every(nonnegativeInteger) &&
        Number(event.payload.rank) >= 1 && Number(event.payload.rank) <= 6 &&
        ["T414", "T418", "T397"].includes(String(event.payload.missile)) && event.periodUs === 0) &&
      (event.payload.type !== "bounty-projectile" || point(event.payload.position) && point(event.payload.source) && record(event.payload.source) &&
        [event.payload.source.id, event.payload.towerId, event.payload.targetId, event.payload.travelUs, event.payload.rank, event.payload.throwId].every(nonnegativeInteger) &&
        (event.payload.expiresUs === undefined || nonnegativeInteger(event.payload.expiresUs)) &&
        (event.payload.remaining === undefined || nonnegativeInteger(event.payload.remaining) && Number(event.payload.remaining) <= 6)) &&
      (!["bounty-mark-end", "bounty-armor-end", "shadow-wind-boundary"].includes(event.payload.type) || nonnegativeInteger(event.payload.enemyId)) &&
      (event.payload.type !== "bounty-track-scan" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "shadow-wind-expire" || nonnegativeInteger(event.payload.auraId)) &&
      (event.payload.type !== "cask-projectile" || point(event.payload.position) && point(event.payload.source) && record(event.payload.source) &&
        record(event.payload.source.cask) && [event.payload.source.id, event.payload.source.cask.castId, event.payload.source.cask.jumps,
          event.payload.towerId, event.payload.targetId, event.payload.expiresUs, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "witch-curse" || nonnegativeInteger(event.payload.curseId) && typeof event.payload.final === "boolean") &&
      (event.payload.type !== "death-ward-area" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) && finite(event.payload.amount)) &&
      (event.payload.type !== "burning-spear" || [event.payload.towerId, event.payload.targetId, event.payload.remaining].every(nonnegativeInteger) &&
        Number(event.payload.remaining) >= 1 && Number(event.payload.remaining) <= 6) &&
      (event.payload.type !== "berserker-blood" && event.payload.type !== "inner-vitality" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "life-break-slow-end" || [event.payload.targetId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (!["oracle-flame-end", "oracle-edict-end", "oracle-pause-end", "oracle-purge-step"].includes(event.payload.type) ||
        nonnegativeInteger(event.payload.enemyId)) &&
      (event.payload.type !== "oracle-pause-end" && event.payload.type !== "oracle-purge-step" || nonnegativeInteger(event.payload.untilUs)) &&
      (event.payload.type !== "oracle-purge-step" || finite(event.payload.factor)) &&
      (event.payload.type !== "oracle-promise" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "oracle-carrier-expire" ||
        [event.payload.towerId, event.payload.sourceId, event.payload.targetId, event.payload.mana].every(nonnegativeInteger)) &&
      (event.payload.type !== "quill-layers-end" && event.payload.type !== "bristle-goo-armor-end" ||
        [event.payload.enemyId, event.payload.towerId].every(nonnegativeInteger)) &&
      (event.payload.type !== "bristle-goo-slow-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "bristle-goo-carrier-end" || point(event.payload.point) &&
        [event.payload.towerId, event.payload.sourceId, event.payload.targetId].every(nonnegativeInteger)) &&
      (event.payload.type !== "bristle-goo-projectile" || point(event.payload.position) &&
        [event.payload.sourceId, event.payload.targetId, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "bristle-goo-carrier-end" && event.payload.type !== "bristle-goo-projectile" ||
        nonnegativeInteger(event.payload.stacks) && Number(event.payload.stacks) >= 1 && Number(event.payload.stacks) <= 5) &&
      (event.payload.type !== "fatal-bonds-expire" || nonnegativeInteger(event.payload.groupId)) &&
      (event.payload.type !== "fatal-bonds-carrier-expire" || nonnegativeInteger(event.payload.carrierId)) &&
      (event.payload.type !== "upheaval-progress" && event.payload.type !== "upheaval-expire" || nonnegativeInteger(event.payload.auraId)) &&
      (event.payload.type !== "infernal-land" || [event.payload.towerId, event.payload.rank].every(nonnegativeInteger) &&
        record(event.payload.source) && point(event.payload.source) && nonnegativeInteger(event.payload.source.id)) &&
      (event.payload.type !== "infernal-immolation" || nonnegativeInteger(event.payload.unitId)) &&
      (event.payload.type !== "searing-chains" && event.payload.type !== "flame-guard" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "searing-chains-release" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "sleight-of-fist" || [event.payload.towerId, event.payload.sequence].every(nonnegativeInteger)) &&
      (event.payload.type !== "magnus-push" || nonnegativeInteger(event.payload.enemyId)) &&
      (event.payload.type !== "empower-end" && event.payload.type !== "illuminate-timeout" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "magnus-carrier-expire" || [event.payload.towerId, event.payload.sourceId, event.payload.rank].every(nonnegativeInteger) &&
        (event.payload.skillId === "T205" || event.payload.skillId === "T199")) &&
      (event.payload.type !== "spirit-wave" || nonnegativeInteger(event.payload.towerId) && point(event.payload.aim)) &&
      (event.payload.type !== "illuminate-blind-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "wild-axes" || nonnegativeInteger(event.payload.castId)) &&
      (event.payload.type !== "boar-venom-end" || [event.payload.sourceId, event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "dark-ascension-end" && event.payload.type !== "vacuum-tick" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "void-slow" || [event.payload.sourceId, event.payload.carrierTimer, event.payload.targetId].every(nonnegativeInteger)) &&
      (event.payload.type !== "void-carrier-expire" && event.payload.type !== "vacuum-carrier-expire" ||
        [event.payload.towerId, event.payload.sourceId, event.payload.targetId, event.payload.mana].every(nonnegativeInteger) && point(event.payload.point)) &&
      (event.payload.type !== "void-slow-end" && event.payload.type !== "tide-corrosion-end" ||
        [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "morph-shift" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "morph-bolt" || record(event.payload.source) && point(event.payload.source) && point(event.payload.position) &&
        [event.payload.source.id, event.payload.towerId, event.payload.targetId, event.payload.travelUs, event.payload.expiresUs].every(nonnegativeInteger) &&
        finite(event.payload.stun)) &&
      (event.payload.type !== "tide-wave-expire" || [event.payload.sourceId, event.payload.towerId].every(nonnegativeInteger)) &&
      (event.payload.type !== "pit-pulse" || nonnegativeInteger(event.payload.towerId) &&
        (event.payload.skillId === "A233" || event.payload.skillId === "A234")) &&
      (event.payload.type !== "firestorm-impact" || point(event.payload.point) && point(event.payload.source) &&
        nonnegativeInteger(event.payload.towerId) && finite(event.payload.amount)) &&
      (event.payload.type !== "firestorm-projectile" || record(event.payload.source) && point(event.payload.source) && point(event.payload.position) &&
        [event.payload.source.id, event.payload.towerId, event.payload.targetId, event.payload.expiresUs, event.payload.travelUs, event.payload.rank].every(nonnegativeInteger)) &&
      (event.payload.type !== "firestorm-burn" || nonnegativeInteger(event.payload.enemyId)) &&
      (event.payload.type !== "pit-net-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "death-aura-end" || [event.payload.towerId, event.payload.amount].every(nonnegativeInteger)) &&
      (event.payload.type !== "walrus-flight" || nonnegativeInteger(event.payload.flightId) && event.periodUs === 20000) &&
      (event.payload.type !== "invoker-prepare" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)<=4 && event.periodUs===0) &&
      (event.payload.type !== "invoker-cooldown" || nonnegativeInteger(event.payload.towerId) && event.periodUs === 0) &&
      (event.payload.type !== "sun-strike" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) &&
        finite(event.payload.damage) && Number(event.payload.damage) >= 0 && typeof event.payload.skin === "boolean" && event.periodUs === 0) &&
      (event.payload.type !== "priestess-star-hit" || nonnegativeInteger(event.payload.towerId) && finite(event.payload.damage) && Number(event.payload.damage) >= 0 &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "priestess-star-second" || nonnegativeInteger(event.payload.towerId) && finite(event.payload.damage) && Number(event.payload.damage) >= 0 &&
        point(event.payload.point) && event.periodUs === 0) &&
      (event.payload.type !== "priestess-aura" || [event.payload.towerId,event.payload.token].every(nonnegativeInteger) &&
        ["A290","A291"].includes(String(event.payload.skillId)) && event.periodUs === 0) &&
      (event.payload.type !== "priestess-buff-end" || nonnegativeInteger(event.payload.targetId) &&
        ["A290","A291"].includes(String(event.payload.skillId)) && event.periodUs === 0) &&
      (event.payload.type !== "priestess-leap" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.step)>=1 && Number(event.payload.step)<=41 && event.periodUs === 0) &&
      (event.payload.type !== "riki-tricks" || nonnegativeInteger(event.payload.towerId) && event.periodUs === 1000000) &&
      (event.payload.type !== "chronosphere" || nonnegativeInteger(event.payload.sphereId) && event.periodUs === 50000) &&
      (event.payload.type !== "time-lock-end" || [event.payload.enemyId,event.payload.token].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type!=="abyss-enemy-channel" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && ["N550","N563"].includes(String(event.payload.skill)) && event.periodUs===0) &&
      (event.payload.type!=="abyss-blast" || point(event.payload.point) && ["pugna","sun","meteor"].includes(String(event.payload.kind)) && [0,1].includes(Number(event.payload.stage)) && event.periodUs===0) &&
      (event.payload.type!=="abyss-drain" || [event.payload.enemyId,event.payload.targetId,event.payload.remaining].every(nonnegativeInteger) && Number(event.payload.remaining)>=1 && Number(event.payload.remaining)<=80 && event.periodUs===0) &&
      (event.payload.type!=="abyss-storm" || [event.payload.enemyId,event.payload.token,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)>=1 && Number(event.payload.step)<=81 && [event.payload.elapsed,event.payload.interval].every(finite) && Number(event.payload.elapsed)>=0 && Number(event.payload.interval)>=.1 && Number(event.payload.interval)<=1 && event.periodUs===0) &&
      (event.payload.type!=="abyss-swarm" || [event.payload.enemyId,event.payload.token,event.payload.step,event.payload.count].every(nonnegativeInteger) && Number(event.payload.count)>=11 && Number(event.payload.count)<=30 && Number(event.payload.step)>=1 && Number(event.payload.step)<=Number(event.payload.count) && event.periodUs===0) &&
      (event.payload.type!=="abyss-swarm-return" || [event.payload.enemyId,event.payload.token].every(nonnegativeInteger) && typeof event.payload.remove==="boolean" && event.periodUs===0) &&
      (event.payload.type!=="abyss-guard-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type!=="abyss-unit-debuff-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && ["wing","banish"].includes(String(event.payload.kind)) && event.periodUs===0) &&
      (!["abyss-prepare","abyss-fight","abyss-birth","abyss-timeout"].includes(event.payload.type) || event.periodUs===0) &&
      (event.payload.type!=="abyss-rebirth" || point(event.payload.point) && event.periodUs===0) &&
      (event.payload.type!=="abyss-chicken" || event.periodUs===800000) &&
      (event.payload.type!=="abyss-contact" || event.periodUs===3000000) &&
      (!["endless-start","endless-next","endless-stop","endless-choice-end","endless-shop-close"].includes(event.payload.type) || event.periodUs===0) &&
      (event.payload.type!=="endless-spawn" || event.periodUs===2000000) &&
      (event.payload.type!=="sword-armor-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type!=="giant-ring" || nonnegativeInteger(event.payload.towerId) && event.periodUs===0) &&
      (event.payload.type!=="roulette-spin" || event.periodUs===0 && record(value.roulette) && record(value.roulette.spin)) &&
      (event.payload.type!=="templar-buff-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && ["A383","A384"].includes(String(event.payload.skillId)) && event.periodUs===0) &&
      (event.payload.type!=="death-coil" || [event.payload.towerId,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)<=5 &&
        finite(event.payload.damage) && Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) &&
        record(event.payload.source) && point(event.payload.source) && nonnegativeInteger(event.payload.source.id) && typeof event.payload.source.templateId==="string" && event.periodUs===0) &&
      (event.payload.type!=="aphotic-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type!=="elder-stomp" || nonnegativeInteger(event.payload.towerId) && finite(event.payload.damage) &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && record(event.payload.source) &&
        point(event.payload.source) && nonnegativeInteger(event.payload.source.id) && typeof event.payload.source.templateId==="string" && event.periodUs===0) &&
      (event.payload.type!=="elder-spirit-cast" || nonnegativeInteger(event.payload.unitId) && ["A390","A392"].includes(String(event.payload.skillId)) && event.periodUs===0) &&
      (event.payload.type!=="nethertoxin" || [event.payload.towerId,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)<=5 && point(event.payload.point) && event.periodUs===0) &&
      (event.payload.type!=="feather-arrow" || [event.payload.towerId,event.payload.targetId,event.payload.sourceId,event.payload.travelUs].every(nonnegativeInteger) &&
        point(event.payload.source) && point(event.payload.position) && event.periodUs===0) &&
      (event.payload.type !== "whirling-end" || [event.payload.enemyId,event.payload.towerId,event.payload.token].every(nonnegativeInteger) && event.periodUs===0) &&
      (!["timber-overload-end","tree-cut-end"].includes(event.payload.type) || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "chakram" || nonnegativeInteger(event.payload.towerId) && event.periodUs===20000) &&
      (event.payload.type !== "nature-tree-end" || nonnegativeInteger(event.payload.id) && event.periodUs===0) &&
      (event.payload.type !== "nature-aura-end" || nonnegativeInteger(event.payload.towerId) && event.periodUs===0) &&
      (event.payload.type !== "living-armor-end" || [event.payload.towerId,event.payload.token].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "overgrowth-tick" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)>=1 && Number(event.payload.step)<=5 && Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "demon-form-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "demon-image-sync" || nonnegativeInteger(event.payload.towerId) && event.periodUs===0) &&
      (event.payload.type !== "will-o-wisp" || point(event.payload.point) &&
        [event.payload.towerId, event.payload.token, event.payload.remaining].every(nonnegativeInteger) && Number(event.payload.remaining) <= 3 && event.periodUs === 0) &&
      (event.payload.type !== "zeus-cloud" || point(event.payload.point) &&
        [event.payload.cloudId, event.payload.towerId, event.payload.remaining, event.payload.visualUntilUs].every(nonnegativeInteger) &&
        Number(event.payload.remaining) >= 1 && Number(event.payload.remaining) <= 20 &&
        ["A106H031", "A106G048"].includes(String(event.payload.visualModelId)) && event.periodUs === 0) &&
      (event.payload.type !== "napalm-end" || [event.payload.enemyId,event.payload.sourceId].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "flamebreak" || nonnegativeInteger(event.payload.towerId) && event.periodUs===20000) &&
      (event.payload.type !== "firefly-intro" || nonnegativeInteger(event.payload.towerId) && event.periodUs===18000) &&
      (event.payload.type !== "firefly-start" || [event.payload.towerId,event.payload.rank].every(nonnegativeInteger) && Number(event.payload.rank)>=1 && Number(event.payload.rank)<=6 && event.periodUs===0) &&
      (event.payload.type !== "firefly-pulse" || nonnegativeInteger(event.payload.id) && event.periodUs===1000000) &&
      (event.payload.type !== "bat-burn" || [event.payload.towerId,event.payload.targetId,event.payload.remaining].every(nonnegativeInteger) && Number(event.payload.remaining)>=1 && Number(event.payload.remaining)<=9 && record(event.payload.source) && point(event.payload.source) && nonnegativeInteger(event.payload.source.id) && event.periodUs===0) &&
      (event.payload.type !== "cold-feet" || [event.payload.towerId,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)>=1 && Number(event.payload.step)<=4 &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "chilling-touch-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "ice-vortex" || nonnegativeInteger(event.payload.towerId) && event.periodUs===100000) &&
      (event.payload.type !== "ice-vortex-end" || nonnegativeInteger(event.payload.enemyId) && event.periodUs===0) &&
      (!["ice-blast-flight","ice-blast-impact"].includes(event.payload.type) || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) && finite(event.payload.distance) &&
        Number(event.payload.distance)>=0 && (event.payload.type!=="ice-blast-flight"||nonnegativeInteger(event.payload.travelUs)) && event.periodUs===0) &&
      (event.payload.type !== "ice-blast-tick" || [event.payload.towerId,event.payload.step].every(nonnegativeInteger) && Number(event.payload.step)>=1 && Number(event.payload.step)<=8 &&
        [event.payload.damage,event.payload.threshold].every(value=>finite(value)&&Number(value)>=0) &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "ghoul-rage-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "open-wounds-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "troll-speed-end" || [event.payload.towerId,event.payload.token].every(nonnegativeInteger) &&
        ["trollFervor","trollFocus"].includes(String(event.payload.kind)) && event.periodUs===0) &&
      (event.payload.type !== "troll-bash" || nonnegativeInteger(event.payload.enemyId) && event.periodUs===0) &&
      (event.payload.type !== "pudge-hook" || nonnegativeInteger(event.payload.towerId) && event.periodUs===20000) &&
      (event.payload.type !== "hook-soul-expire" || nonnegativeInteger(event.payload.enemyId) && event.periodUs===0) &&
      (!["pudge-rot","pudge-rot-aura","pudge-regen"].includes(event.payload.type) || nonnegativeInteger(event.payload.towerId) &&
        event.periodUs===(event.payload.type==="pudge-rot"?1000000:event.payload.type==="pudge-regen"?500000:100000)) &&
      (event.payload.type !== "dismember" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        [1,2].includes(Number(event.payload.step)) && finite(event.payload.damage) && Number(event.payload.damage)>=0 &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "queen-poison-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "sonic-rebate" || nonnegativeInteger(event.payload.towerId) && event.periodUs===0) &&
      (event.payload.type !== "queen-blink" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) && event.periodUs===0) &&
      (event.payload.type !== "techies-scan" || event.periodUs===100000) &&
      (event.payload.type !== "land-mine-explode" || nonnegativeInteger(event.payload.mineId) && event.periodUs===0) &&
      (event.payload.type !== "arc-flux" || [event.payload.towerId,event.payload.targetId,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.step)>=1 && Number(event.payload.step)<=50 && ["A334","A357"].includes(String(event.payload.skillId)) && point(event.payload.point) && event.periodUs===0) &&
      (event.payload.type !== "flux-slow-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "magnetic-field" || nonnegativeInteger(event.payload.id) && event.periodUs===100000) &&
      (event.payload.type !== "midnight-pulse" || [event.payload.towerId,event.payload.rank,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.rank)>=1 && Number(event.payload.rank)<=6 && Number(event.payload.step)>=1 && Number(event.payload.step)<=8 &&
        record(event.payload.source) && point(event.payload.source) && nonnegativeInteger(event.payload.source.id) && event.periodUs===0) &&
      (event.payload.type !== "black-hole" || nonnegativeInteger(event.payload.id) && event.periodUs===100000) &&
      (event.payload.type !== "eidolon-split" || nonnegativeInteger(event.payload.unitId) && event.periodUs===0) &&
      (event.payload.type !== "burrow-impact" || [event.payload.towerId,event.payload.token].every(nonnegativeInteger) && point(event.payload.point) && event.periodUs===0) &&
      (event.payload.type !== "burrow-lift" || [event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.step)>=1 && Number(event.payload.step)<=60 && Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "sand-storm" || nonnegativeInteger(event.payload.towerId) && event.periodUs===1000000) &&
      (event.payload.type !== "epicenter" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.step)>=1 && Number(event.payload.step)<=12 && event.periodUs===0) &&
      (event.payload.type !== "arcane-bolt" || [event.payload.towerId,event.payload.targetId].every(nonnegativeInteger) &&
        point(event.payload.position) && ["q097","q107"].includes(String(event.payload.visual)) && event.periodUs===20000) &&
      (event.payload.type !== "ancient-seal-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "mystic-flare" || [event.payload.towerId,event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        [1,2].includes(Number(event.payload.lane)) && Number(event.payload.step)<20 && point(event.payload.point) &&
        finite(event.payload.damage) && Number(event.payload.damage)>=0 && event.periodUs===100000) &&
      (event.payload.type !== "purification-hit" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) &&
        finite(event.payload.damage) && Number(event.payload.damage)>=0 && event.periodUs===0) &&
      (event.payload.type !== "omni-buff-end" || [event.payload.targetId,event.payload.token].every(nonnegativeInteger) &&
        ["purification","heavenlyGrace","centaurStrength","centaurInnerFire","centaurBerserk"].includes(String(event.payload.kind)) && event.periodUs===0) &&
      (event.payload.type !== "guardian-angel-end" || [event.payload.targetId,event.payload.sourceId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "alacrity-end" || [event.payload.targetId,event.payload.sourceId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "ghost-walk-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "cold-snap-end" || [event.payload.towerId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "cold-snap-stun" || point(event.payload.position) &&
        [event.payload.targetId,event.payload.travelUs,event.payload.expiresUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "emp-charge" || nonnegativeInteger(event.payload.towerId) && event.periodUs === 100000) &&
      (event.payload.type !== "meteor-land" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point) &&
        [event.payload.dx,event.payload.dy].every(finite) && [event.payload.wexRank,event.payload.fireRank].every(value=>nonnegativeInteger(value)&&Number(value)<=7) &&
        typeof event.payload.skin === "boolean" && event.periodUs===0) &&
      (event.payload.type !== "meteor-roll" || nonnegativeInteger(event.payload.towerId) && event.periodUs===100000) &&
      (event.payload.type !== "ice-wall-tick" || nonnegativeInteger(event.payload.wallId) && event.periodUs===0) &&
      (event.payload.type !== "tornado-lift" || [event.payload.towerId,event.payload.targetId,event.payload.token,event.payload.step].every(nonnegativeInteger) &&
        Number(event.payload.step)>=1 && Number(event.payload.step)<=80 && event.periodUs===0) &&
      (event.payload.type !== "blast-control" || nonnegativeInteger(event.payload.targetId) &&
        [event.payload.iceRank,event.payload.wexRank].every(value=>nonnegativeInteger(value)&&Number(value)<=7) && event.periodUs===0) &&
      (event.payload.type !== "forge-corrosion-end" || [event.payload.targetId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "blast-slow-end" || [event.payload.targetId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs===0) &&
      (event.payload.type !== "walrus-slow-end" || [event.payload.enemyId,event.payload.untilUs].every(nonnegativeInteger) && event.periodUs === 0) &&
      (event.payload.type !== "impale-lift" || [event.payload.token, event.payload.step].every(nonnegativeInteger) &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger)) &&
      (event.payload.type !== "lion-hex-tail" || nonnegativeInteger(event.payload.towerId) && point(event.payload.point)) &&
      (event.payload.type !== "lion-carrier-expire" || point(event.payload.point) &&
        [event.payload.towerId, event.payload.sourceId, event.payload.targetId, event.payload.mana].every(nonnegativeInteger) &&
        (event.payload.skillId === "T405" || event.payload.skillId === "T406")) &&
      (event.payload.type !== "replica-expire" || nonnegativeInteger(event.payload.enemyId)) &&
      (event.payload.type !== "ion-shell-tick" || nonnegativeInteger(event.payload.targetId)) &&
      (event.payload.type !== "tide-projectile" || record(event.payload.source) && point(event.payload.source) && point(event.payload.position) &&
        [event.payload.source.id, event.payload.targetId, event.payload.expiresUs, event.payload.travelUs, event.payload.rank].every(nonnegativeInteger)) &&
      (event.payload.type !== "tide-carrier-expire" || point(event.payload.point) && [event.payload.sourceId, event.payload.targetId].every(nonnegativeInteger)) &&
      (event.payload.type !== "tide-projectile" && event.payload.type !== "tide-carrier-expire" ||
        (event.payload.towerId === undefined || nonnegativeInteger(event.payload.towerId)) &&
        (event.payload.skillId === "T276" || event.payload.skillId === "T278")) &&
      (event.payload.type !== "ravage-step" || [event.payload.token, event.payload.step, event.payload.rank].every(nonnegativeInteger) &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger) &&
        Array.isArray(event.payload.stuns) && event.payload.stuns.every(nonnegativeInteger)) &&
      (event.payload.type !== "razor-plasma" || [event.payload.towerId, event.payload.tick].every(nonnegativeInteger) && finite(event.payload.amount) &&
        Array.isArray(event.payload.hit) && event.payload.hit.every(nonnegativeInteger)) &&
      (event.payload.type !== "razor-static-tick" || record(event.payload.source) && point(event.payload.source) &&
        [event.payload.source.id, event.payload.towerId, event.payload.targetId, event.payload.linkId, event.payload.remaining].every(nonnegativeInteger)) &&
      (event.payload.type !== "razor-static-end" || [event.payload.towerId, event.payload.linkId].every(nonnegativeInteger)) &&
      (event.payload.type !== "razor-storm-shot" && event.payload.type !== "razor-storm-impact" || nonnegativeInteger(event.payload.stormId)) &&
      (event.payload.type !== "razor-storm-impact" || [event.payload.targetId, event.payload.travelUs].every(nonnegativeInteger) && point(event.payload.position)) &&
      (event.payload.type !== "spell-sweep" || record(event.payload.sweep) &&
        (event.payload.sweep.sourceTemplate === undefined || typeof event.payload.sweep.sourceTemplate === "string" && towerLevels.has(event.payload.sweep.sourceTemplate)) &&
        (event.payload.sweep.visual === undefined || typeof event.payload.sweep.visual === "string") &&
        (event.payload.sweep.lightCarrier === undefined || ["q001", "q062", "q064"].includes(String(event.payload.sweep.lightCarrier))) &&
        (event.payload.sweep.tide === undefined || record(event.payload.sweep.tide) && nonnegativeInteger(event.payload.sweep.tide.rank) &&
          (event.payload.sweep.tide.excludeId === undefined || nonnegativeInteger(event.payload.sweep.tide.excludeId)))) &&
      (!["dragon-restore-range", "dragon-end", "alchemist-restore-range", "alchemist-end", "lycan-restore-range", "lycan-end"].includes(event.payload.type) ||
        [event.payload.towerId, event.payload.formTimer].every(nonnegativeInteger)) &&
      (event.payload.type !== "acid-cloud-tick" && event.payload.type !== "acid-cloud-end" || nonnegativeInteger(event.payload.cloudId)) &&
      (event.payload.type !== "goblin-greed-end" && event.payload.type !== "focus-restore" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "focus-carrier-expire" || point(event.payload.point) &&
        [event.payload.towerId, event.payload.sourceId, event.payload.rank, event.payload.mana].every(nonnegativeInteger) &&
        ["T171", "T172", "T173", "T260", "T261"].includes(String(event.payload.skillId))) &&
      (event.payload.type !== "shackle-projectile" || point(event.payload.position) &&
        [event.payload.towerId, event.payload.targetId, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "phantom-spear" || point(event.payload.position) && point(event.payload.source) &&
        record(event.payload.source) && record(event.payload.source.spear) && [event.payload.source.id, event.payload.source.spear.castId,
          event.payload.source.spear.contacts, event.payload.towerId, event.payload.targetId, event.payload.rank,
          event.payload.expiresUs, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "phantom-slow-end" || [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "phantom-illusion" || nonnegativeInteger(event.payload.towerId) &&
        (event.payload.kind === "spear" && nonnegativeInteger(event.payload.targetId) ||
          event.payload.kind === "parallel" && point(event.payload.point) && nonnegativeInteger(event.payload.actorId))) &&
      (event.payload.type !== "dragon-imprint" && event.payload.type !== "dragon-imprint-end" || nonnegativeInteger(event.payload.imprintId)) &&
      (event.payload.type !== "arcane-poison-end" && event.payload.type !== "calldown-slow-end" ||
        [event.payload.enemyId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "astral-intelligence-end" || [event.payload.towerId, event.payload.amount].every(nonnegativeInteger)) &&
      (event.payload.type !== "barrage-launch" || [event.payload.towerId, event.payload.remaining].every(nonnegativeInteger) && finite(event.payload.amount)) &&
      (event.payload.type !== "barrage-rocket" || point(event.payload.position) && finite(event.payload.amount) &&
        [event.payload.towerId, event.payload.targetId, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "flak-end" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "calldown" || point(event.payload.point) && nonnegativeInteger(event.payload.towerId) &&
        (event.payload.stage === "first" || event.payload.stage === "second")) &&
      (event.payload.type !== "calldown-damage" || point(event.payload.source) && record(event.payload.source) &&
        nonnegativeInteger(event.payload.source.id) && point(event.payload.point) && finite(event.payload.amount) &&
        ["H051","G080","G111"].includes(String(event.payload.sourceTemplate))) &&
      (event.payload.type !== "calldown-carrier-expire" ||
        [event.payload.sourceId, event.payload.towerId, event.payload.targetId, event.payload.mana].every(nonnegativeInteger) &&
        (event.payload.skillId === "T218" || event.payload.skillId === "T219")) &&
      (event.payload.type !== "exorcism" || nonnegativeInteger(event.payload.towerId) && nonnegativeInteger(event.payload.token) &&
        (event.payload.stage === "spawn" && nonnegativeInteger(event.payload.remaining) ||
          ["control", "return", "remove"].includes(String(event.payload.stage)))) &&
      (event.payload.type !== "duel-projectile" || point(event.payload.position) &&
        [event.payload.targetId, event.payload.travelUs, event.payload.expiresUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "duel-observe" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "duel-unlock" || [event.payload.targetId, event.payload.untilUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "mana-counter-expire" || [event.payload.towerId, event.payload.amount].every(nonnegativeInteger)) &&
      (event.payload.type !== "mana-void-projectile" || point(event.payload.position) &&
        [event.payload.towerId, event.payload.targetId, event.payload.travelUs].every(nonnegativeInteger)) &&
      (event.payload.type !== "torrent-step" || nonnegativeInteger(event.payload.token) &&
        nonnegativeInteger(event.payload.step) && Number(event.payload.step) <= 80 &&
        Array.isArray(event.payload.targets) && event.payload.targets.every(nonnegativeInteger)) &&
      (event.payload.type !== "tidebringer-ready" || nonnegativeInteger(event.payload.towerId)) &&
      (event.payload.type !== "fleet-release" && event.payload.type !== "fleet-expire" || nonnegativeInteger(event.payload.fleetId)) &&
      (event.payload.type !== "weapon-impact" || record(event.payload.shot) &&
        (event.payload.shot.impetusPaid === undefined || event.payload.shot.impetusPaid === true) &&
        (event.payload.shot.arcaneOrbPaid === undefined || event.payload.shot.arcaneOrbPaid === true) &&
        [event.payload.shot.blademasterCritRank, event.payload.shot.coupCritRank, event.payload.shot.moonGlaiveRank].every(rank =>
          rank === undefined || nonnegativeInteger(rank) && Number(rank) <= 6) &&
        (event.payload.shot.doomCritRank === undefined || nonnegativeInteger(event.payload.shot.doomCritRank) &&
          Number(event.payload.shot.doomCritRank) <= 4) &&
        (event.payload.shot.bounce === undefined || record(event.payload.shot.bounce) &&
          nonnegativeInteger(event.payload.shot.bounce.remaining) && Number(event.payload.shot.bounce.remaining) <= 4 &&
          Array.isArray(event.payload.shot.bounce.visited) && event.payload.shot.bounce.visited.length >= 2 &&
          event.payload.shot.bounce.visited.length <= 6 && event.payload.shot.bounce.visited.every(nonnegativeInteger) &&
          new Set(event.payload.shot.bounce.visited).size === event.payload.shot.bounce.visited.length &&
          event.payload.shot.bounce.visited.includes(event.payload.shot.targetId)))) &&
    typeof clock.targetUs === "number" && nonnegativeInteger(clock.targetUs) && clock.targetUs >= queue.nowUs &&
    typeof clock.fractionUs === "number" && clock.fractionUs >= 0 && clock.fractionUs < 1 &&
    (clock.speed === 1 || clock.speed === 4) && typeof clock.paused === "boolean" &&
    [value.seed, value.randomState, value.wave, value.batch, value.totalArrivals, value.nextId,
      value.gold, value.lumber, value.population, value.populationLimit, value.luckLevel].every(nonnegativeInteger) &&
    Array.isArray(value.openingCandidates) && value.openingCandidates.length === 4 &&
    new Set(value.openingCandidates).size === 4 &&
    value.openingCandidates.every(card => typeof card === "string" && openingChoices.includes(card)) &&
    (value.openingCard === null || typeof value.openingCard === "string" && value.openingCandidates.includes(value.openingCard)) &&
    Array.isArray(value.enemies) && value.enemies.every(enemy => record(enemy) && point(enemy) &&
      nonnegativeInteger(enemy.id) &&
      (enemy.oracleFlame === undefined || record(enemy.oracleFlame) &&
        [enemy.oracleFlame.timerId, enemy.oracleFlame.stacks].every(nonnegativeInteger)) &&
      (enemy.oracleEdict === undefined || record(enemy.oracleEdict) && nonnegativeInteger(enemy.oracleEdict.timerId)) &&
      (enemy.oraclePauseUntilUs === undefined || nonnegativeInteger(enemy.oraclePauseUntilUs)) &&
      (enemy.searingChainsUntilUs === undefined || nonnegativeInteger(enemy.searingChainsUntilUs)) &&
      (enemy.voidSlowUntilUs === undefined || nonnegativeInteger(enemy.voidSlowUntilUs)) &&
      (enemy.ancientSealUntilUs === undefined || nonnegativeInteger(enemy.ancientSealUntilUs)) &&
      [enemy.abyssRageUntilUs,enemy.abyssStormToken,enemy.swarmOwnerId].every(value=>value===undefined||nonnegativeInteger(value)) &&
      (enemy.abyssGuard===undefined || record(enemy.abyssGuard) && ["magic","physical"].includes(String(enemy.abyssGuard.kind)) && nonnegativeInteger(enemy.abyssGuard.untilUs)) &&
      (enemy.abyssRefraction===undefined || record(enemy.abyssRefraction) && [enemy.abyssRefraction.charges,enemy.abyssRefraction.untilUs].every(nonnegativeInteger) && Number(enemy.abyssRefraction.charges)<=90) &&
      (enemy.dragonSwarm===undefined || record(enemy.dragonSwarm) && nonnegativeInteger(enemy.dragonSwarm.token) && typeof enemy.dragonSwarm.returning==="boolean" && Array.isArray(enemy.dragonSwarm.ids) && enemy.dragonSwarm.ids.every(nonnegativeInteger)) &&
      (enemy.overgrowthUntilUs===undefined || nonnegativeInteger(enemy.overgrowthUntilUs)) &&
      (enemy.chakramSlow===undefined || record(enemy.chakramSlow) && nonnegativeInteger(enemy.chakramSlow.untilUs) && finite(enemy.chakramSlow.factor) && Number(enemy.chakramSlow.factor)>=.5 && Number(enemy.chakramSlow.factor)<=.8) &&
      (enemy.whirling===undefined || record(enemy.whirling) && Object.entries(enemy.whirling).every(([id,mark])=>nonnegativeInteger(Number(id)) && record(mark) && [mark.amount,mark.token].every(nonnegativeInteger))) &&
      (enemy.swordArmor===undefined || record(enemy.swordArmor) && finite(enemy.swordArmor.amount) && nonnegativeInteger(enemy.swordArmor.untilUs)) &&
      (enemy.meldArmor===undefined || record(enemy.meldArmor) && nonnegativeInteger(enemy.meldArmor.untilUs) && nonnegativeInteger(enemy.meldArmor.rank) && Number(enemy.meldArmor.rank)>=1 && Number(enemy.meldArmor.rank)<=6) &&
      (enemy.frostmourne===undefined || record(enemy.frostmourne) && [enemy.frostmourne.rank,enemy.frostmourne.highestRank,enemy.frostmourne.untilUs].every(nonnegativeInteger) &&
        Number(enemy.frostmourne.rank)<=6 && Number(enemy.frostmourne.highestRank)>=1 && Number(enemy.frostmourne.highestRank)<=6) &&
      (enemy.naturalOrder===undefined || record(enemy.naturalOrder) && [enemy.naturalOrder.rank,enemy.naturalOrder.untilUs].every(nonnegativeInteger) && Number(enemy.naturalOrder.rank)>=1 && Number(enemy.naturalOrder.rank)<=6) &&
      (enemy.batBurn===undefined || record(enemy.batBurn) && nonnegativeInteger(enemy.batBurn.timerId)) &&
      (enemy.napalm===undefined || record(enemy.napalm) && Object.entries(enemy.napalm).every(([id,mark])=>nonnegativeInteger(Number(id)) && record(mark) && [mark.stacks,mark.untilUs,mark.timerId].every(nonnegativeInteger) && Number(mark.stacks)>=1 && Number(mark.stacks)<=10 && finite(mark.intelligence))) &&
      (enemy.iceVortex===undefined || record(enemy.iceVortex) && Object.entries(enemy.iceVortex).every(([id,buff])=>
        nonnegativeInteger(Number(id)) && record(buff) && nonnegativeInteger(buff.untilUs) && nonnegativeInteger(buff.rank) && Number(buff.rank)>=1 && Number(buff.rank)<=6)) &&
      (enemy.openWounds===undefined || record(enemy.openWounds) && nonnegativeInteger(enemy.openWounds.untilUs) &&
        finite(enemy.openWounds.factor) && Number(enemy.openWounds.factor)>=.45 && Number(enemy.openWounds.factor)<=.7) &&
      (enemy.hookSoul===undefined || record(enemy.hookSoul) && [enemy.hookSoul.ownerId,enemy.hookSoul.targetId,enemy.hookSoul.damage].every(nonnegativeInteger) &&
        finite(enemy.hookSoul.scale) && Number(enemy.hookSoul.scale)>=.2 && Number(enemy.hookSoul.scale)<=1 &&
        (enemy.hookSoul.linked===undefined || enemy.hookSoul.linked===true)) &&
      (enemy.rotSlowUntilUs===undefined || nonnegativeInteger(enemy.rotSlowUntilUs)) &&
      (enemy.queenPoisonUntilUs === undefined || nonnegativeInteger(enemy.queenPoisonUntilUs)) &&
      (enemy.fluxSlowUntilUs === undefined || nonnegativeInteger(enemy.fluxSlowUntilUs)) &&
      (enemy.overloadSlowUntilUs === undefined || nonnegativeInteger(enemy.overloadSlowUntilUs)) &&
      (enemy.pitNetUntilUs === undefined || nonnegativeInteger(enemy.pitNetUntilUs)) &&
      (enemy.firestormBurn === undefined || record(enemy.firestormBurn) && record(enemy.firestormBurn.source) && point(enemy.firestormBurn.source) &&
        [enemy.firestormBurn.source.id, enemy.firestormBurn.towerId, enemy.firestormBurn.rank, enemy.firestormBurn.untilUs,
          enemy.firestormBurn.nextUs, enemy.firestormBurn.timerId].every(nonnegativeInteger)) &&
      (enemy.replica === undefined || enemy.replica === true) && (enemy.overdraftLife === undefined || finite(enemy.overdraftLife)) &&
      (enemy.hexForm === undefined || ["nsno", "npig", "nsea", "ncrb", "nhmc", "nrat", "nfro", "necr", "nrac", "nsha", "nshw"].includes(String(enemy.hexForm))) &&
      (enemy.tideCorrosion === undefined || record(enemy.tideCorrosion) && finite(enemy.tideCorrosion.armor) && nonnegativeInteger(enemy.tideCorrosion.untilUs)) &&
      (enemy.ravageLift === undefined || record(enemy.ravageLift) && [enemy.ravageLift.token, enemy.ravageLift.height].every(nonnegativeInteger)) &&
      (enemy.forgeCorrosionUntilUs === undefined || nonnegativeInteger(enemy.forgeCorrosionUntilUs)) &&
      (enemy.walrusSlowUntilUs === undefined || nonnegativeInteger(enemy.walrusSlowUntilUs)) &&
      (enemy.tornadoLift === undefined || record(enemy.tornadoLift) && [enemy.tornadoLift.token,enemy.tornadoLift.height].every(nonnegativeInteger)) &&
      (enemy.timePause === undefined || record(enemy.timePause) && nonnegativeInteger(enemy.timePause.frozenFrameUs) &&
        Array.isArray(enemy.timePause.tokens) && enemy.timePause.tokens.length>0 && enemy.timePause.tokens.every(nonnegativeInteger)) &&
      (enemy.blastSlow === undefined || record(enemy.blastSlow) && nonnegativeInteger(enemy.blastSlow.untilUs) && finite(enemy.blastSlow.factor) && Number(enemy.blastSlow.factor)>0 && Number(enemy.blastSlow.factor)<=1) &&
      (enemy.walrusLift === undefined || record(enemy.walrusLift) && nonnegativeInteger(enemy.walrusLift.height) &&
        Array.isArray(enemy.walrusLift.tokens) && enemy.walrusLift.tokens.length > 0 && enemy.walrusLift.tokens.every(nonnegativeInteger)) &&
      (enemy.sandLift === undefined || record(enemy.sandLift) && [enemy.sandLift.token,enemy.sandLift.height].every(nonnegativeInteger)) &&
      (enemy.impaleLift === undefined || record(enemy.impaleLift) && [enemy.impaleLift.token, enemy.impaleLift.height].every(nonnegativeInteger)) &&
      (enemy.boarVenom === undefined || record(enemy.boarVenom) && Object.values(enemy.boarVenom).every(mark =>
        record(mark) && nonnegativeInteger(mark.untilUs) && finite(mark.rate))) &&
      (enemy.illuminateBlindUntilUs === undefined || nonnegativeInteger(enemy.illuminateBlindUntilUs)) &&
      (enemy.magnusPush === undefined || record(enemy.magnusPush) && finite(enemy.magnusPush.dx) && finite(enemy.magnusPush.dy) &&
        [enemy.magnusPush.timerId, enemy.magnusPush.remaining].every(nonnegativeInteger)) &&
      (enemy.iceWallSlow === undefined || finite(enemy.iceWallSlow) && Number(enemy.iceWallSlow)>0 && Number(enemy.iceWallSlow)<=1) &&
      (enemy.upheavalSlow === undefined || finite(enemy.upheavalSlow)) &&
      (enemy.quills === undefined || record(enemy.quills) && Object.values(enemy.quills).every(layer => record(layer) &&
        nonnegativeInteger(layer.timerId) && nonnegativeInteger(layer.stacks) && Number(layer.stacks) >= 1 && Number(layer.stacks) <= 12)) &&
      (enemy.bristleGoo === undefined || record(enemy.bristleGoo) && Object.entries(enemy.bristleGoo).every(([sourceId, mark]) =>
        /^\d+$/.test(sourceId) && nonnegativeInteger(Number(sourceId)) && record(mark) &&
        nonnegativeInteger(mark.timerId) && nonnegativeInteger(mark.stacks) && Number(mark.stacks) >= 1 && Number(mark.stacks) <= 5)) &&
      (enemy.bristleGooArmor === undefined || record(enemy.bristleGooArmor) &&
        [enemy.bristleGooArmor.level, enemy.bristleGooArmor.value].every(nonnegativeInteger) &&
        Number(enemy.bristleGooArmor.level) >= 1 && Number(enemy.bristleGooArmor.level) <= 26 &&
        Number(enemy.bristleGooArmor.value) >= 5 && Number(enemy.bristleGooArmor.value) <= 100) &&
      (enemy.bristleGooSlow === undefined || record(enemy.bristleGooSlow) &&
        nonnegativeInteger(enemy.bristleGooSlow.untilUs) && finite(enemy.bristleGooSlow.factor) &&
        [.60, .68, .76, .84, .92].includes(Number(enemy.bristleGooSlow.factor))) &&
      (enemy.phantomSlow === undefined || record(enemy.phantomSlow) &&
        nonnegativeInteger(enemy.phantomSlow.untilUs) && finite(enemy.phantomSlow.attackPenalty)) &&
      (enemy.decrepifyUntilUs === undefined || nonnegativeInteger(enemy.decrepifyUntilUs)) &&
      (enemy.bountyMark === undefined || record(enemy.bountyMark) && [enemy.bountyMark.towerId, enemy.bountyMark.timerId].every(nonnegativeInteger)) &&
      (enemy.bountyArmor === undefined || record(enemy.bountyArmor) && finite(enemy.bountyArmor.amount) &&
        [enemy.bountyArmor.untilUs, enemy.bountyArmor.timerId].every(nonnegativeInteger)) &&
      (enemy.shadowWindTimer === undefined || nonnegativeInteger(enemy.shadowWindTimer)) &&
      (enemy.shadowWindSlow === undefined || enemy.shadowWindSlow === true) &&
      (enemy.coldSnap === undefined || record(enemy.coldSnap) &&
        [enemy.coldSnap.towerId,enemy.coldSnap.untilUs,enemy.coldSnap.readyUs].every(nonnegativeInteger)) &&
      (enemy.ghostWalkSlow === undefined || finite(enemy.ghostWalkSlow) && Number(enemy.ghostWalkSlow)>0 && Number(enemy.ghostWalkSlow)<=1) &&
      (enemy.lifeBreakSlowUs === undefined || nonnegativeInteger(enemy.lifeBreakSlowUs)) &&
      (enemy.nativeSlow === undefined || record(enemy.nativeSlow) &&
        nonnegativeInteger(enemy.nativeSlow.untilUs) && finite(enemy.nativeSlow.factor) && finite(enemy.nativeSlow.attackPenalty)) &&
      (enemy.lichChainSlow === undefined || record(enemy.lichChainSlow) &&
        nonnegativeInteger(enemy.lichChainSlow.untilUs) && finite(enemy.lichChainSlow.factor) && finite(enemy.lichChainSlow.attackPenalty)) &&
      (enemy.arcanePoisonUntilUs === undefined || nonnegativeInteger(enemy.arcanePoisonUntilUs)) &&
      (enemy.calldownSlow === undefined || record(enemy.calldownSlow) && finite(enemy.calldownSlow.factor) && nonnegativeInteger(enemy.calldownSlow.untilUs)) &&
      (enemy.dragonFrost === undefined || record(enemy.dragonFrost) &&
        finite(enemy.dragonFrost.factor) && finite(enemy.dragonFrost.attackPenalty) && nonnegativeInteger(enemy.dragonFrost.expiresUs)) &&
      (enemy.torrentLift === undefined || record(enemy.torrentLift) &&
        [enemy.torrentLift.token, enemy.torrentLift.height].every(nonnegativeInteger)) &&
      (enemy.axeBleed === undefined || record(enemy.axeBleed) &&
        nonnegativeInteger(enemy.axeBleed.sourceId) && nonnegativeInteger(enemy.axeBleed.untilUs)) &&
      [enemy.bearRootUntilUs, enemy.bearRootLockUntilUs, enemy.bearRoarUntilUs, enemy.stormHammerMarkUntilUs].every(value => value === undefined || nonnegativeInteger(value)) &&
      [enemy.doomRoarUntilUs, enemy.doomFrostUntilUs, enemy.duelLockUntilUs].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (enemy.routeSpan === undefined || record(enemy.routeSpan) && point(enemy.routeSpan.from) && point(enemy.routeSpan.to) &&
        [enemy.routeSpan.fromUs, enemy.routeSpan.untilUs].every(nonnegativeInteger) && finite(enemy.routeSpan.rate) &&
        (enemy.routeSpan.endsAt === undefined || enemy.routeSpan.endsAt === "corner" || nonnegativeInteger(enemy.routeSpan.endsAt)) &&
        (enemy.routeSpan.timerId === undefined || nonnegativeInteger(enemy.routeSpan.timerId)) &&
        (enemy.routeSpan.phased === undefined || enemy.routeSpan.phased === true)) &&
      (enemy.stoneGaze === undefined || record(enemy.stoneGaze) &&
        typeof enemy.stoneGaze.paused === "boolean" && record(enemy.stoneGaze.timers) &&
        Object.values(enemy.stoneGaze.timers).every(nonnegativeInteger) &&
        (enemy.stoneGaze.frozenFrameUs === undefined || nonnegativeInteger(enemy.stoneGaze.frozenFrameUs)) &&
        (enemy.stoneGaze.crystalline === undefined || typeof enemy.stoneGaze.crystalline === "boolean")) &&
      (enemy.doomPoison === undefined || record(enemy.doomPoison) && Object.values(enemy.doomPoison).every(nonnegativeInteger)) &&
      (enemy.doomWave === undefined || record(enemy.doomWave) && finite(enemy.doomWave.amount) && nonnegativeInteger(enemy.doomWave.untilUs)) &&
      (enemy.doomTrack === undefined || record(enemy.doomTrack) &&
        [enemy.doomTrack.casterId, enemy.doomTrack.amount, enemy.doomTrack.untilUs].every(nonnegativeInteger)) &&
      (enemy.doomWeave === undefined || record(enemy.doomWeave) &&
        nonnegativeInteger(enemy.doomWeave.untilUs) && finite(enemy.doomWeave.amount)) &&
      (enemy.doomCurse === undefined || record(enemy.doomCurse) &&
        [enemy.doomCurse.token, enemy.doomCurse.untilUs].every(nonnegativeInteger) && Array.isArray(enemy.doomCurse.suppressed) && enemy.doomCurse.suppressed.every(id => typeof id === "string")) &&
      (enemy.iceBindingUntilUs === undefined || nonnegativeInteger(enemy.iceBindingUntilUs)) &&
      (enemy.freezingFieldSlow === undefined || enemy.freezingFieldSlow === true) &&
      (enemy.wraithMarkUntilUs === undefined || nonnegativeInteger(enemy.wraithMarkUntilUs)) &&
      (enemy.ogreBlastUntilUs === undefined || nonnegativeInteger(enemy.ogreBlastUntilUs)) &&
      (enemy.zeusCloudUntilUs === undefined || nonnegativeInteger(enemy.zeusCloudUntilUs)) &&
      (enemy.willOWispFacing === undefined || record(enemy.willOWispFacing) && point(enemy.willOWispFacing) && nonnegativeInteger(enemy.willOWispFacing.token)) &&
      (enemy.frostNovaUntilUs === undefined || nonnegativeInteger(enemy.frostNovaUntilUs)) &&
      (enemy.soulBurn === undefined || record(enemy.soulBurn) &&
        [enemy.soulBurn.timerId, enemy.soulBurn.untilUs, enemy.soulBurn.casterId].every(nonnegativeInteger) &&
        typeof enemy.soulBurn.casterTemplate === "string" && point(enemy.soulBurn.casterPoint) &&
        (enemy.soulBurn.itemId === "i224" || enemy.soulBurn.itemId === "i226") && finite(enemy.soulBurn.total) &&
        (enemy.soulBurn.dispelled === undefined || enemy.soulBurn.dispelled === true)) &&
      (enemy.nativeCorrosion === undefined || record(enemy.nativeCorrosion) &&
        [10, 25, 40].includes(Number(enemy.nativeCorrosion.value)) && nonnegativeInteger(enemy.nativeCorrosion.untilUs)) &&
      (enemy.poisonAttackSlow === undefined || record(enemy.poisonAttackSlow) &&
        finite(enemy.poisonAttackSlow.amount) && nonnegativeInteger(enemy.poisonAttackSlow.expiresUs)) &&
      (enemy.poison === undefined || record(enemy.poison) &&
        Object.entries(enemy.poison).every(([source, poison]) => /^\d+$/.test(source) && record(poison) &&
          ["N093", "N095", "A011", "A012"].includes(String(poison.skillId)) &&
          nonnegativeInteger(poison.expiresUs) && nonnegativeInteger(poison.nextUs))) &&
      (enemy.diseaseClouds === undefined || record(enemy.diseaseClouds) &&
        Object.entries(enemy.diseaseClouds).every(([source, cloud]) => /^\d+$/.test(source) && record(cloud) &&
          nonnegativeInteger(cloud.expiresUs) && nonnegativeInteger(cloud.nextUs))) && finite(enemy.speed) && finite(enemy.radius) && Array.isArray(enemy.initialOverlaps)) &&
    (value.techiesScan===undefined || nonnegativeInteger(value.techiesScan)) &&
    (value.techiesMines===undefined || record(value.techiesMines) && Object.entries(value.techiesMines).every(([id,mine])=>
      nonnegativeInteger(Number(id)) && record(mine) && point(mine) && [mine.towerId,mine.rank,mine.placedUs].every(nonnegativeInteger) &&
      Number(mine.rank)>=1 && Number(mine.rank)<=6 && ["land","remote","stasis"].includes(String(mine.kind)) &&
      (mine.detonating===undefined || mine.detonating===true))) &&
    (value.magneticFields===undefined || record(value.magneticFields) && Object.entries(value.magneticFields).every(([id,field])=>
      nonnegativeInteger(Number(id)) && record(field) && point(field) && [field.towerId,field.untilUs].every(nonnegativeInteger) &&
      ["A335","A358"].includes(String(field.skillId)) && finite(field.haste) && Number(field.haste)>=0 && Number(field.haste)<=1.5)) &&
    (value.natureTrees===undefined || record(value.natureTrees) && Object.entries(value.natureTrees).every(([id,tree])=>nonnegativeInteger(Number(id)) && record(tree) && point(tree) && nonnegativeInteger(tree.untilUs))) &&
    (value.fireflyZones===undefined || record(value.fireflyZones) && Object.entries(value.fireflyZones).every(([id,zone])=>nonnegativeInteger(Number(id)) && record(zone) && point(zone) && [zone.towerId,zone.rank,zone.pulses,zone.carrierId].every(nonnegativeInteger) && Number(zone.rank)>=1 && Number(zone.rank)<=6 && Number(zone.pulses)<15)) &&
    (value.blackHoles === undefined || record(value.blackHoles) && Object.entries(value.blackHoles).every(([id,hole]) =>
      nonnegativeInteger(Number(id)) && record(hole) && point(hole) && [hole.towerId,hole.timerId,hole.step].every(nonnegativeInteger) &&
      finite(hole.damage) && Number(hole.damage)>=0 && Array.isArray(hole.targets) && hole.targets.every(nonnegativeInteger))) &&
    (value.chronospheres === undefined || record(value.chronospheres) && Object.entries(value.chronospheres).every(([id,sphere]) =>
      nonnegativeInteger(Number(id)) && record(sphere) && point(sphere) &&
      [sphere.towerId,sphere.timerId,sphere.startedUs,sphere.step].every(nonnegativeInteger) &&
      Array.isArray(sphere.targets) && sphere.targets.every(nonnegativeInteger))) &&
    Array.isArray(value.structures) && value.structures.every(tower => record(tower) && point(tower) && validPriestessState(tower) && validOmniState(tower) &&
      nonnegativeInteger(tower.id) && typeof tower.templateId === "string" && towerLevels.has(tower.templateId) &&
      (tower.autoModes === undefined || record(tower.autoModes) && Object.values(tower.autoModes).every(value => typeof value === "boolean")) &&
      (tower.focusTarget === undefined || nonnegativeInteger(tower.focusTarget)) &&
      validWeaponTiming(tower.attack) && validArtilleryTarget(tower.artilleryOrder) &&
      (tower.scepterWard === undefined || typeof tower.scepterWard === "boolean") &&
      (tower.hero === undefined || validHero(tower.hero)) &&
      [tower.bountyTrackTimer, tower.bountyTrackingGold, tower.deathWardId, tower.rearmTimer].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (tower.deathWardIds === undefined || Array.isArray(tower.deathWardIds) && tower.deathWardIds.length <= 2 && tower.deathWardIds.every(nonnegativeInteger)) &&
      (tower.berserkerBlood === undefined || record(tower.berserkerBlood) &&
        (tower.berserkerBlood.attack === undefined || nonnegativeInteger(tower.berserkerBlood.attack) && Number(tower.berserkerBlood.attack) <= 1260) &&
        [tower.berserkerBlood.timerId, tower.berserkerBlood.tier].every(nonnegativeInteger) && Number(tower.berserkerBlood.tier) <= 20) &&
      (tower.innerVitality === undefined || record(tower.innerVitality) &&
        [tower.innerVitality.timerId, tower.innerVitality.remaining].every(nonnegativeInteger) && Number(tower.innerVitality.remaining) <= 8) &&
      (tower.life === undefined || record(tower.life) &&
        [tower.life.hp, tower.life.maximum, tower.life.staticMaximum, tower.life.regen].every(finite) &&
        nonnegativeInteger(tower.life.lastUs)) &&
      (tower.enrageUntilUs === undefined || nonnegativeInteger(tower.enrageUntilUs)) &&
      (tower.overpower === undefined || record(tower.overpower) &&
        [tower.overpower.untilUs, tower.overpower.sourceId, tower.overpower.rank].every(nonnegativeInteger)) &&
      (tower.furySwipes === undefined || record(tower.furySwipes) &&
        [tower.furySwipes.count, tower.furySwipes.amount, tower.furySwipes.untilUs, tower.furySwipes.timerId].every(nonnegativeInteger)) &&
      (tower.slardarScepterAura === undefined || tower.slardarScepterAura === true) &&
      [tower.doomDigestTimer, tower.doomScorchToken, tower.doomInfernalToken, tower.doomChakraTargetId].every(value => value === undefined || nonnegativeInteger(value)) &&
      (tower.doomFrost === undefined || record(tower.doomFrost) && [tower.doomFrost.token, tower.doomFrost.targetId].every(nonnegativeInteger)) &&
      (tower.doomDrain === undefined || record(tower.doomDrain) && finite(tower.doomDrain.bonus) && nonnegativeInteger(tower.doomDrain.untilUs)) &&
      (tower.aftershockTimer === undefined || nonnegativeInteger(tower.aftershockTimer)) &&
      (tower.overload === undefined || tower.overload === true) &&
      (tower.walrusArmReadyUs === undefined || nonnegativeInteger(tower.walrusArmReadyUs)) &&
      (tower.alacrity === undefined || record(tower.alacrity) &&
        [tower.alacrity.sourceId,tower.alacrity.untilUs].every(nonnegativeInteger) &&
        [tower.alacrity.attack,tower.alacrity.speed].every(value=>finite(value)&&Number(value)>=0)) &&
      (tower.rikiTricks === undefined || record(tower.rikiTricks) &&
        [tower.rikiTricks.timerId,tower.rikiTricks.step].every(nonnegativeInteger) && Number(tower.rikiTricks.step)<=7) &&
      [tower.abyssHidden,tower.abyssMobile].every(value=>value===undefined||value===true) &&
      [tower.timberOverloadUntilUs,tower.overgrowthToken].every(value=>value===undefined||nonnegativeInteger(value)) &&
      (tower.soulBladeCharges===undefined || nonnegativeInteger(tower.soulBladeCharges) && Number(tower.soulBladeCharges)<=3) &&
      [tower.giantRingTimer,tower.bladelessHasteUs].every(value=>value===undefined || nonnegativeInteger(value)) &&
      (tower.festivalReady===undefined || record(tower.festivalReady) && Object.entries(tower.festivalReady).every(([key,value])=>["i341","i343"].includes(key) && nonnegativeInteger(value))) &&
      (tower.wanxiang===undefined || record(tower.wanxiang) && [tower.wanxiang.untilUs,tower.wanxiang.readyUs,tower.wanxiang.stackReadyUs].every(nonnegativeInteger)) &&
      (tower.refraction===undefined || record(tower.refraction) && [tower.refraction.attack,tower.refraction.untilUs].every(nonnegativeInteger)) &&
      (tower.psiCarrier===undefined || record(tower.psiCarrier) && [tower.psiCarrier.id,tower.psiCarrier.untilUs].every(nonnegativeInteger)) &&
      (tower.psiBladesUntilUs===undefined || nonnegativeInteger(tower.psiBladesUntilUs)) &&
      (tower.psiBladeDamage===undefined || finite(tower.psiBladeDamage)) &&
      (tower.meld===undefined || record(tower.meld) && nonnegativeInteger(tower.meld.rank) && Number(tower.meld.rank)>=1 && Number(tower.meld.rank)<=6) &&
      (tower.aphotic===undefined || record(tower.aphotic) && nonnegativeInteger(tower.aphotic.untilUs) && nonnegativeInteger(tower.aphotic.rank) && Number(tower.aphotic.rank)>=1 && Number(tower.aphotic.rank)<=6) &&
      (tower.mistCurseReadyUs===undefined || nonnegativeInteger(tower.mistCurseReadyUs)) &&
      (tower.elderSpiritId===undefined || nonnegativeInteger(tower.elderSpiritId)) &&
      (tower.treeCut===undefined || record(tower.treeCut) && [tower.treeCut.stacks,tower.treeCut.untilUs].every(nonnegativeInteger) && Number(tower.treeCut.stacks)>=1 && Number(tower.treeCut.stacks)<=6) &&
      (tower.chakram===undefined || record(tower.chakram) && point(tower.chakram) && [tower.chakram.timerId,tower.chakram.step,tower.chakram.idle,tower.chakram.startedUs,tower.chakram.rank].every(nonnegativeInteger) && Number(tower.chakram.rank)>=1 && Number(tower.chakram.rank)<=6 && [tower.chakram.dx,tower.chakram.dy,tower.chakram.remaining,tower.chakram.damage].every(finite) && Number(tower.chakram.damage)>=0 && typeof tower.chakram.returning==="boolean") &&
      (tower.demonForm===undefined || record(tower.demonForm) && [tower.demonForm.untilUs,tower.demonForm.rank].every(nonnegativeInteger) && Number(tower.demonForm.rank)>=1 && Number(tower.demonForm.rank)<=6 && typeof tower.demonForm.skin==="boolean") &&
      (tower.flamebreak===undefined || record(tower.flamebreak) && point(tower.flamebreak) && [tower.flamebreak.dx,tower.flamebreak.dy,tower.flamebreak.height].every(finite) && [tower.flamebreak.timerId,tower.flamebreak.remaining,tower.flamebreak.total].every(nonnegativeInteger) && Number(tower.flamebreak.remaining)>=1 && Number(tower.flamebreak.remaining)<=Number(tower.flamebreak.total) && Number(tower.flamebreak.height)>=0 && Number(tower.flamebreak.height)<=300) &&
      (tower.fireflyIntro===undefined || record(tower.fireflyIntro) && [tower.fireflyIntro.timerId,tower.fireflyIntro.step].every(nonnegativeInteger) && Number(tower.fireflyIntro.step)<55) &&
      (tower.chillingTouch===undefined || record(tower.chillingTouch) && nonnegativeInteger(tower.chillingTouch.untilUs) &&
        finite(tower.chillingTouch.damage) && Number(tower.chillingTouch.damage)>=500 && Number(tower.chillingTouch.damage)<=1500) &&
      (tower.iceVortexTimer===undefined || nonnegativeInteger(tower.iceVortexTimer)) &&
      (tower.ghoulRage===undefined || record(tower.ghoulRage) && nonnegativeInteger(tower.ghoulRage.untilUs) &&
        finite(tower.ghoulRage.attack) && Number(tower.ghoulRage.attack)>=500 && Number(tower.ghoulRage.attack)<=1000) &&
      (tower.pudgeHook===undefined || record(tower.pudgeHook) && [tower.pudgeHook.timerId,tower.pudgeHook.rank].every(nonnegativeInteger) &&
        Number(tower.pudgeHook.rank)>=1 && Number(tower.pudgeHook.rank)<=6 && point(tower.pudgeHook.origin) && point(tower.pudgeHook.head) &&
        [tower.pudgeHook.dx,tower.pudgeHook.dy].every(finite) && typeof tower.pudgeHook.returning==="boolean" &&
        Array.isArray(tower.pudgeHook.segments) && tower.pudgeHook.segments.length>=1 && tower.pudgeHook.segments.length<=43 && tower.pudgeHook.segments.every(point) &&
        (tower.pudgeHook.caught===undefined || tower.pudgeHook.caught===true)) &&
      ([tower.hookSoulId,tower.dismemberToken].every(value=>value===undefined||nonnegativeInteger(value))) &&
      (tower.rot===undefined || record(tower.rot) && [tower.rot.timerId,tower.rot.auraTimer].every(nonnegativeInteger)) &&
      (tower.rotRegen===undefined || record(tower.rotRegen) && [tower.rotRegen.timerId,tower.rotRegen.ticks].every(nonnegativeInteger) && Number(tower.rotRegen.ticks)<3) &&
      (tower.fleshKills===undefined || nonnegativeInteger(tower.fleshKills) && Number(tower.fleshKills)<=1400) &&
      (tower.painStacks===undefined || nonnegativeInteger(tower.painStacks)) &&
      (tower.magneticTarget===undefined || point(tower.magneticTarget)) &&
      ([tower.arcDoubleId,tower.blackHoleId,tower.burrowToken,tower.epicenterToken].every(value=>value===undefined||nonnegativeInteger(value))) &&
      (tower.sandStorm===undefined || record(tower.sandStorm) && [tower.sandStorm.timerId,tower.sandStorm.pulses].every(nonnegativeInteger) && Number(tower.sandStorm.pulses)<=6) &&
      (tower.mysticFlareIds === undefined || record(tower.mysticFlareIds) && Object.entries(tower.mysticFlareIds).every(([lane,id])=>
        ["1","2"].includes(lane) && nonnegativeInteger(id))) &&
      (tower.chronosphereId === undefined || nonnegativeInteger(tower.chronosphereId)) &&
      (tower.ghostWalk === undefined || record(tower.ghostWalk) &&
        [tower.ghostWalk.untilUs,tower.ghostWalk.iceRank].every(nonnegativeInteger) && Number(tower.ghostWalk.iceRank)<=7) &&
      (tower.emp === undefined || record(tower.emp) && point(tower.emp) &&
        [tower.emp.timerId,tower.emp.step].every(nonnegativeInteger) && Number(tower.emp.step)<20 &&
        ["q083","q092"].includes(String(tower.emp.visual))) &&
      (tower.meteor === undefined || record(tower.meteor) && point(tower.meteor) &&
        [tower.meteor.timerId,tower.meteor.remaining,tower.meteor.step].every(nonnegativeInteger) &&
        Number(tower.meteor.remaining)>0 && Number(tower.meteor.remaining)<=18 && Number(tower.meteor.step)<18 &&
        [tower.meteor.dx,tower.meteor.dy,tower.meteor.damage].every(finite) && Number(tower.meteor.damage)>=0 &&
        ["q079","q088"].includes(String(tower.meteor.visual))) &&
      (tower.invoker === undefined || record(tower.invoker) && Array.isArray(tower.invoker.balls) &&
        tower.invoker.balls.length <= 3 && tower.invoker.balls.every(ball => ["A285", "A286", "A287"].includes(String(ball))) &&
        (tower.invoker.inactiveBalls === undefined || Array.isArray(tower.invoker.inactiveBalls) &&
          tower.invoker.inactiveBalls.every(i => nonnegativeInteger(i) && Number(i) < 3) &&
          new Set(tower.invoker.inactiveBalls).size === tower.invoker.inactiveBalls.length) &&
        nonnegativeInteger(tower.invoker.nextBall) && Number(tower.invoker.nextBall) <= 2 &&
        Array.isArray(tower.invoker.slots) && tower.invoker.slots.length <= 2 &&
        tower.invoker.slots.every(skill => /^A(29[2-9]|30[01])$/.test(String(skill))) &&
        new Set(tower.invoker.slots).size === tower.invoker.slots.length &&
        ((tower.invoker.sequence === undefined && tower.invoker.sequenceIndex === undefined && tower.invoker.preparing === undefined) ||
          typeof tower.invoker.sequence === "string" && /^[0-9]+$/.test(tower.invoker.sequence) &&
          nonnegativeInteger(tower.invoker.sequenceIndex) && Number(tower.invoker.sequenceIndex)<tower.invoker.sequence.length &&
          (tower.invoker.preparing === undefined || nonnegativeInteger(tower.invoker.preparing))) &&
        (tower.invoker.alacrityTargetId === undefined || nonnegativeInteger(tower.invoker.alacrityTargetId)) &&
        nonnegativeInteger(tower.invoker.nextSlot) && Number(tower.invoker.nextSlot) <= 1) &&
      (tower.walrusPunchRank === undefined || nonnegativeInteger(tower.walrusPunchRank) && Number(tower.walrusPunchRank) >= 1 && Number(tower.walrusPunchRank) <= 6) &&
      (tower.iceShards === undefined || record(tower.iceShards) && point(tower.iceShards) &&
        [tower.iceShards.timerId, tower.iceShards.step].every(nonnegativeInteger) && Number(tower.iceShards.step) <= 15 &&
        [tower.iceShards.dx, tower.iceShards.dy].every(finite)) &&
      (tower.frozenSigil === undefined || record(tower.frozenSigil) &&
        point(tower.frozenSigil) && /^b(19[6-9]|20[013-8])$/.test(String(tower.frozenSigil.visual)) &&
        [tower.frozenSigil.timerId, tower.frozenSigil.untilUs].every(nonnegativeInteger)) &&
      (tower.naturesAid === undefined || record(tower.naturesAid) &&
        [tower.naturesAid.timerId, tower.naturesAid.untilUs].every(nonnegativeInteger)) &&
      (tower.fireSpirits === undefined || record(tower.fireSpirits) && point(tower.fireSpirits.origin) && point(tower.fireSpirits.point) &&
        [tower.fireSpirits.timerId, tower.fireSpirits.step].every(nonnegativeInteger) && Number(tower.fireSpirits.step) <= 20 &&
        finite(tower.fireSpirits.lifeCost) && Number(tower.fireSpirits.lifeCost) > 0 && ["q076", "q077"].includes(String(tower.fireSpirits.visual))) &&
      (tower.sunRay === undefined || record(tower.sunRay) && nonnegativeInteger(tower.sunRay.timerId) && finite(tower.sunRay.angle) &&
        typeof tower.sunRay.templateId === "string" && towerLevels.has(tower.sunRay.templateId)) &&
      (tower.supernova === undefined || record(tower.supernova) &&
        [tower.supernova.timerId, tower.supernova.pulses, tower.supernova.untilUs].every(nonnegativeInteger) &&
        Number(tower.supernova.pulses) >= 1 && Number(tower.supernova.pulses) <= 4 && ["A260", "A263"].includes(String(tower.supernova.skillId)) &&
        ["b186", "b187"].includes(String(tower.supernova.visual))) &&
      (tower.stormRemnants === undefined || Array.isArray(tower.stormRemnants) && tower.stormRemnants.every(remnant =>
        record(remnant) && point(remnant) && [remnant.id, remnant.timerId, remnant.checks].every(nonnegativeInteger) &&
        Number(remnant.checks) < 60 && ["q070", "q073"].includes(String(remnant.visual)))) &&
      (tower.ballLightning === undefined || record(tower.ballLightning) && point(tower.ballLightning) &&
        [tower.ballLightning.dx, tower.ballLightning.dy].every(finite) &&
        [tower.ballLightning.timerId, tower.ballLightning.steps, tower.ballLightning.total].every(nonnegativeInteger) &&
        Array.isArray(tower.ballLightning.hit) && tower.ballLightning.hit.every(nonnegativeInteger) &&
        ["q071", "q072"].includes(String(tower.ballLightning.visual))) &&
      (tower.doomTotem === undefined || record(tower.doomTotem) && finite(tower.doomTotem.scale) && nonnegativeInteger(tower.doomTotem.untilUs)) &&
      (tower.doomBloodlust === undefined || record(tower.doomBloodlust) &&
        nonnegativeInteger(tower.doomBloodlust.untilUs) && finite(tower.doomBloodlust.amount)) &&
      (tower.attackSpeedTrainingRank === undefined || nonnegativeInteger(tower.attackSpeedTrainingRank) && Number(tower.attackSpeedTrainingRank) <= 6) &&
      (tower.doomBorrowed === undefined || record(tower.doomBorrowed) && typeof tower.doomBorrowed.id === "string" &&
        nonnegativeInteger(tower.doomBorrowed.rank) && Number(tower.doomBorrowed.rank) <= 6) &&
      (tower.spiritBear === undefined || record(tower.spiritBear) &&
        (tower.spiritBear.id === undefined || nonnegativeInteger(tower.spiritBear.id)) &&
        (tower.spiritBear.stored === undefined || Array.isArray(tower.spiritBear.stored) && tower.spiritBear.stored.length <= 6 &&
          tower.spiritBear.stored.every(nonnegativeInteger))) &&
      (tower.souls === undefined || nonnegativeInteger(tower.souls)) &&
      (tower.requiemFollowTimer === undefined || nonnegativeInteger(tower.requiemFollowTimer)) &&
      (tower.heartstopperTimer === undefined || nonnegativeInteger(tower.heartstopperTimer)) &&
      [tower.exorcismToken, tower.pressTheAttackTarget, tower.tidebringerTimer, tower.fleetFollowId, tower.barrageTimer].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (tower.dragonShape === undefined || record(tower.dragonShape) && dragonForms.flat().some(id => id === tower.templateId) &&
        typeof tower.dragonShape.normal === "string" && towerLevels.has(tower.dragonShape.normal) &&
        (tower.dragonShape.rangeTimerId === undefined || nonnegativeInteger(tower.dragonShape.rangeTimerId)) &&
        nonnegativeInteger(tower.dragonShape.timerId) && typeof tower.dragonShape.lance === "boolean" && Number.isSafeInteger(tower.dragonShape.rangeDelta)) &&
      (tower.alchemistShape === undefined || record(tower.alchemistShape) && alchemistForms.some(id => id === tower.templateId) &&
        typeof tower.alchemistShape.normal === "string" && towerLevels.has(tower.alchemistShape.normal) &&
        (tower.alchemistShape.rangeTimerId === undefined || nonnegativeInteger(tower.alchemistShape.rangeTimerId)) &&
        [tower.alchemistShape.timerId, tower.alchemistShape.rank].every(nonnegativeInteger) &&
        Number(tower.alchemistShape.rank) >= 1 && Number(tower.alchemistShape.rank) <= 6 &&
        typeof tower.alchemistShape.lance === "boolean" && Number.isSafeInteger(tower.alchemistShape.rangeDelta)) &&
      (tower.lycanShape === undefined || record(tower.lycanShape) && lycanFormRanks.has(String(tower.templateId)) &&
        ["H043","G107"].includes(String(tower.lycanShape.normal)) && nonnegativeInteger(tower.lycanShape.timerId) &&
        (tower.lycanShape.rangeTimerId === undefined || nonnegativeInteger(tower.lycanShape.rangeTimerId)) &&
        typeof tower.lycanShape.lance === "boolean" && Number.isSafeInteger(tower.lycanShape.rangeDelta)) &&
      [tower.goblinGreedGold, tower.focusCycleReductionUs, tower.focusRestoreTimer, tower.focusRecoveryUntilUs].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (tower.goblinGreed === undefined || record(tower.goblinGreed) && [tower.goblinGreed.timerId, tower.goblinGreed.accumulated].every(nonnegativeInteger)) &&
      (tower.focusFire === undefined || record(tower.focusFire) && [tower.focusFire.untilUs, tower.focusFire.sourceId, tower.focusFire.rank].every(nonnegativeInteger)) &&
      (tower.oraclePromise === undefined || record(tower.oraclePromise) &&
        [tower.oraclePromise.targetId, tower.oraclePromise.timerId, tower.oraclePromise.remaining].every(nonnegativeInteger) &&
        finite(tower.oraclePromise.initialHp) && (tower.oraclePromise.dead === undefined || tower.oraclePromise.dead === true)) &&
      (tower.upheavalId === undefined || nonnegativeInteger(tower.upheavalId)) &&
      (tower.tideWaveScepter === undefined || tower.tideWaveScepter === true) &&
      (tower.morphShift === undefined || record(tower.morphShift) &&
        (tower.morphShift.attribute === "STR" || tower.morphShift.attribute === "AGI") && nonnegativeInteger(tower.morphShift.timerId)) &&
      [tower.pit, tower.firestorm].every(area => area === undefined || record(area) && point(area) && [area.timerId, area.remaining].every(nonnegativeInteger)) &&
      (tower.deathAuraCount === undefined || nonnegativeInteger(tower.deathAuraCount)) &&
      (tower.fingerStacks === undefined || nonnegativeInteger(tower.fingerStacks) && Number(tower.fingerStacks) <= 998) &&
      (tower.zeusFeedbackInt === undefined || nonnegativeInteger(tower.zeusFeedbackInt) && Number(tower.zeusFeedbackInt) <= 600) &&
      (tower.essenceCapacityGranted === undefined || nonnegativeInteger(tower.essenceCapacityGranted) && Number(tower.essenceCapacityGranted) <= 8000) &&
      (tower.willOWispToken === undefined || nonnegativeInteger(tower.willOWispToken)) &&
      (tower.fingerDisplayUntilUs === undefined || nonnegativeInteger(tower.fingerDisplayUntilUs)) &&
      (tower.fingerDisplayPoint === undefined || point(tower.fingerDisplayPoint)) &&
      (tower.razorStormUntilUs === undefined || nonnegativeInteger(tower.razorStormUntilUs)) &&
      (tower.razorStatic === undefined || record(tower.razorStatic) && finite(tower.razorStatic.attack) &&
        [tower.razorStatic.id, tower.razorStatic.untilUs].every(nonnegativeInteger)) &&
      (tower.ionShellTarget === undefined || nonnegativeInteger(tower.ionShellTarget)) &&
      (tower.vacuum === undefined || record(tower.vacuum) && point(tower.vacuum.point) &&
        [tower.vacuum.timerId, tower.vacuum.step].every(nonnegativeInteger) &&
        Array.isArray(tower.vacuum.targets) && tower.vacuum.targets.every(nonnegativeInteger)) &&
      (tower.nightHunter === undefined || record(tower.nightHunter) &&
        (tower.nightHunter.registered === undefined || tower.nightHunter.registered === true) &&
        [tower.nightHunter.attackRank, tower.nightHunter.speedRank].every(nonnegativeInteger) &&
        (tower.nightHunter.personalTimer === undefined || nonnegativeInteger(tower.nightHunter.personalTimer)) &&
        Array.isArray(tower.nightHunter.marks) && tower.nightHunter.marks.every(mark => ["T214", "T215", "T255", "T256", "T257", "T258"].includes(mark))) &&
      [tower.empowerTarget, tower.chakraTargetId, tower.chakraHasteUntilUs].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (tower.empower === undefined || record(tower.empower) && [tower.empower.rank, tower.empower.timerId].every(nonnegativeInteger) &&
        Number(tower.empower.rank) >= 1 && Number(tower.empower.rank) <= 6) &&
      (tower.chakraToken === undefined || record(tower.chakraToken) && [tower.chakraToken.id, tower.chakraToken.untilUs].every(nonnegativeInteger)) &&
      (tower.chakraUses === undefined || record(tower.chakraUses) && Object.values(tower.chakraUses).every(nonnegativeInteger)) &&
      (tower.illuminateCharge === undefined || record(tower.illuminateCharge) && point(tower.illuminateCharge.point) &&
        point(tower.illuminateCharge.orb) && [tower.illuminateCharge.startedUs, tower.illuminateCharge.maxUs, tower.illuminateCharge.timerId].every(nonnegativeInteger)) &&
      (tower.searingChains === undefined || record(tower.searingChains) &&
        [tower.searingChains.timerId, tower.searingChains.remaining].every(nonnegativeInteger) &&
        Array.isArray(tower.searingChains.targets) && tower.searingChains.targets.length <= 6 && tower.searingChains.targets.every(nonnegativeInteger)) &&
      (tower.flameGuard === undefined || record(tower.flameGuard) && [tower.flameGuard.timerId, tower.flameGuard.remaining].every(nonnegativeInteger) &&
        (tower.flameGuard.startedUs === undefined || nonnegativeInteger(tower.flameGuard.startedUs))) &&
      (tower.sleight === undefined || record(tower.sleight) && point(tower.sleight) &&
        [tower.sleight.next, tower.sleight.timerId].every(nonnegativeInteger) && Number.isSafeInteger(tower.sleight.cycleDeltaUs) &&
        Array.isArray(tower.sleight.targets) && tower.sleight.targets.every(nonnegativeInteger) &&
        (tower.sleight.visual === "q036" || tower.sleight.visual === "q043")) &&
      (tower.flak === undefined || record(tower.flak) && [tower.flak.timerId, tower.flak.remaining].every(nonnegativeInteger)) &&
      (tower.calldown === undefined || record(tower.calldown) && Object.values(tower.calldown).every(nonnegativeInteger)) &&
      (tower.fleetAura === undefined || record(tower.fleetAura) &&
        [tower.fleetAura.layers, tower.fleetAura.untilUs].every(nonnegativeInteger)) &&
      (tower.pressTheAttack === undefined || record(tower.pressTheAttack) && nonnegativeInteger(tower.pressTheAttack.untilUs) &&
        (tower.pressTheAttack.startedUs === undefined || nonnegativeInteger(tower.pressTheAttack.startedUs)) &&
        nonnegativeInteger(tower.pressTheAttack.rank) && Number(tower.pressTheAttack.rank) >= 1 && Number(tower.pressTheAttack.rank) <= 6) &&
      (tower.duelWins === undefined || nonnegativeInteger(tower.duelWins) && Number(tower.duelWins) <= 150) &&
      (tower.duel === undefined || record(tower.duel) && point(tower.duel.point) && typeof tower.duel.skin === "boolean" &&
        [tower.duel.targetId, tower.duel.timerId, tower.duel.untilUs].every(nonnegativeInteger) &&
        (tower.duel.dead === undefined || tower.duel.dead === true)) &&
      (tower.sadist === undefined || record(tower.sadist) && typeof tower.sadist.half === "boolean" && nonnegativeInteger(tower.sadist.gained)) &&
      (tower.prophetTeleportTimer === undefined || nonnegativeInteger(tower.prophetTeleportTimer)) &&
      (tower.eclipse === undefined || record(tower.eclipse) &&
        [tower.eclipse.periodic, tower.eclipse.end].every(nonnegativeInteger)) &&
      (tower.godsStrength === undefined || record(tower.godsStrength) &&
        [tower.godsStrength.untilUs, tower.godsStrength.rank].every(nonnegativeInteger) &&
        (tower.godsStrength.variant === "A063" || tower.godsStrength.variant === "A118")) &&
      (tower.bladeStormHasteUs === undefined || nonnegativeInteger(tower.bladeStormHasteUs)) &&
      (tower.omnislash === undefined || record(tower.omnislash) && point(tower.omnislash) &&
        ["q002", "q020", "q021"].includes(String(tower.omnislash.templateId)) &&
        [tower.omnislash.id, tower.omnislash.facing, tower.omnislash.lastAttackUs, tower.omnislash.endTimer].every(nonnegativeInteger) &&
        (tower.omnislash.repeatTimer === undefined || nonnegativeInteger(tower.omnislash.repeatTimer))) &&
      (tower.bearFormInterval === undefined || record(tower.bearFormInterval) &&
        finite(tower.bearFormInterval.seconds) && nonnegativeInteger(tower.bearFormInterval.timerId)) &&
      (tower.bearFrenzy === undefined || record(tower.bearFrenzy) &&
        finite(tower.bearFrenzy.amount) && nonnegativeInteger(tower.bearFrenzy.timerId) &&
        (tower.bearFrenzy.unitId === null || nonnegativeInteger(tower.bearFrenzy.unitId))) &&
      (tower.spectreRefraction === undefined || record(tower.spectreRefraction) &&
        [tower.spectreRefraction.timerId, tower.spectreRefraction.untilUs].every(nonnegativeInteger) &&
        finite(tower.spectreRefraction.total)) &&
      (tower.spectreDesolateReadyUs === undefined || nonnegativeInteger(tower.spectreDesolateReadyUs)) &&
      (tower.bloodlust === undefined || record(tower.bloodlust) &&
        nonnegativeInteger(tower.bloodlust.untilUs) && finite(tower.bloodlust.amount) && (tower.bloodlust.modelScale===undefined || finite(tower.bloodlust.modelScale) && Number(tower.bloodlust.modelScale)>0)) &&
      (tower.ogreMulticast === undefined || record(tower.ogreMulticast) &&
        [tower.ogreMulticast.count, tower.ogreMulticast.atUs].every(nonnegativeInteger)) &&
      (tower.wispLink === undefined || record(tower.wispLink) && nonnegativeInteger(tower.wispLink.targetId) &&
        nonnegativeInteger(tower.wispLink.timer) && (tower.wispLink.shared === undefined || tower.wispLink.shared === true) &&
        (tower.wispLink.boost === undefined || record(tower.wispLink.boost) &&
          ["STR", "AGI", "INT"].includes(String(tower.wispLink.boost.stat)) && nonnegativeInteger(tower.wispLink.boost.amount))) &&
      (tower.wispLinked === undefined || tower.wispLinked === true) &&
      (tower.wispOverload === undefined || record(tower.wispOverload) &&
        ["A112", "A142", "A143"].includes(String(tower.wispOverload.buff)) && nonnegativeInteger(tower.wispOverload.timer)) &&
      [tower.wispOverloadReadyUs, tower.wispRelocateTimer, tower.novaTimer, tower.freezingFieldId].every(value => value === undefined || nonnegativeInteger(value)) &&
      (tower.jingu === undefined || record(tower.jingu) && nonnegativeInteger(tower.jingu.count) &&
        [tower.jingu.rank, tower.jingu.untilUs, tower.jingu.displayUntilUs].every(value => value === undefined || nonnegativeInteger(value))) &&
      (tower.jinguWaveDamage === undefined || finite(tower.jinguWaveDamage) && Number(tower.jinguWaveDamage) >= 0) &&
      (tower.accuracy === undefined || record(tower.accuracy) && typeof tower.accuracy.templateId === "string" &&
        [tower.accuracy.attack, tower.accuracy.agility, tower.accuracy.armor, tower.accuracy.untilUs].every(nonnegativeInteger)) &&
      (tower.spellImmunity === undefined || record(tower.spellImmunity) &&
        [tower.spellImmunity.sourceId, tower.spellImmunity.carrierUntilUs, tower.spellImmunity.untilUs].every(nonnegativeInteger)) &&
      (tower.teleportReadyUs === undefined || record(tower.teleportReadyUs) &&
        Object.entries(tower.teleportReadyUs).every(([key, due]) =>
          (key === "i207" || key === "i230" || key === "i234" || key === "i236") && nonnegativeInteger(due))) &&
      [tower.flameTarget, tower.swordRainToken, tower.blackKingBarReadyUs, tower.teleportTimer, tower.soulBurnReadyUs, tower.mirrorReadyUs, tower.accuracyReadyUs, tower.accuracySelfUntilUs, tower.axeBloodlustUntilUs, tower.axeHelixUntilUs, tower.axeFailures, tower.axeRebateTimer].every(entry => entry === undefined || nonnegativeInteger(entry)) &&
      (tower.pending === null || record(tower.pending) && nonnegativeInteger(tower.pending.timer))) &&
    (value.summons === undefined || Array.isArray(value.summons) && value.summons.every(summon =>
      record(summon) && point(summon) && validPriestessState(summon) && validOmniState(summon) && nonnegativeInteger(summon.id) && summon.pending === null &&
      validWeaponTiming(summon.attack) &&
      typeof summon.templateId === "string" && record(summon.summon) &&
      (/^(?:b10[0-9]|b110|b11[7-9]|b12[0-7]|b13[2-79]|b140|b14[4-9]|b15[0-9]|b16[0-9]|b17[0-3])$/.test(summon.templateId) ||
        ["G119","G329"].includes(summon.templateId) && record(summon.summon.arcDouble) &&
          finite(summon.summon.arcDouble.baseAttack) && validHero(summon.hero) ||
        /^b23[5-8]$/.test(summon.templateId) && summon.summon.skillId==="A372" && record(summon.summon.spiritImage) && finite(summon.summon.spiritImage.baseAttack) && nonnegativeInteger(summon.summon.spiritImage.expiresUs) ||
        /^b23[0-4]$|^b229$/.test(summon.templateId) && summon.summon.skillId === "A326" &&
          record(summon.summon.eidolon) && nonnegativeInteger(summon.summon.eidolon.hits) &&
          nonnegativeInteger(summon.summon.eidolon.expiresUs) && typeof summon.summon.eidolon.canSplit === "boolean" ||
        /^b22[12]$/.test(summon.templateId) && summon.summon.skillId === "A294" ||
        /^q(?:096|106)$/.test(summon.templateId) && summon.summon.skillId === "A314" ||
        /^q08[56]$/.test(summon.templateId) && summon.summon.skillId === "I292" ||
        /^b(?:17[4-9]|18[0-5])$/.test(summon.templateId) && summon.summon.skillId === "A250" ||
        /^b(?:189|19[0-4])$/.test(summon.templateId) && ["A271","A051"].includes(String(summon.summon.skillId)) ||
        /^b22[3-8]$/.test(summon.templateId) && summon.summon.skillId === "A308" ||
        /^b(?:209|21[0-9]|220)$/.test(summon.templateId) && ["A303","A304"].includes(String(summon.summon.skillId)) ||
        /^b2(?:39|40)$/.test(summon.templateId) && summon.summon.skillId === "A393" && validHero(summon.hero) ||
        /^n26[1-6]$/.test(summon.templateId) && summon.summon.skillId === "A175" ||
        /^q01[12]$/.test(summon.templateId) && record(summon.spiritOrder) && point(summon.spiritOrder.birth) &&
          [summon.spiritOrder.token, summon.spiritOrder.nextRoamUs].every(nonnegativeInteger) && typeof summon.spiritOrder.sureHit === "boolean" &&
          (summon.spiritOrder.targetId === undefined || nonnegativeInteger(summon.spiritOrder.targetId)) &&
          (summon.spiritOrder.move === undefined || record(summon.spiritOrder.move) && point(summon.spiritOrder.move.point) &&
            ["roam", "return", "retire"].includes(String(summon.spiritOrder.move.kind))) ||
        /^n25[5-9]$|^n260$/.test(summon.templateId) && record(summon.bear) &&
          finite(summon.bear.inheritedAttack) && typeof summon.bear.scepter === "boolean" &&
          (summon.bear.timerId === undefined || nonnegativeInteger(summon.bear.timerId)) &&
          record(summon.bear.gear) && Object.values(summon.bear.gear).every(amount => amount === .2 || amount === .3 || amount === .5) ||
        summon.summon.illusion === true && !!weapons[summon.templateId]?.length) && nonnegativeInteger(summon.summon.ownerId) &&
      (summon.summon.independent === undefined || summon.summon.independent === true && /^b10[3-6]$/.test(summon.templateId)) &&
      (summon.summon.birthBenefits === undefined || record(summon.summon.birthBenefits) &&
        [summon.summon.birthBenefits.attack, summon.summon.birthBenefits.speed].every(finite)) &&
      (summon.summon.illusionStats === undefined || summon.summon.illusion === true && record(summon.summon.illusionStats) &&
        finite(summon.summon.illusionStats.lifeMaximum) && Number(summon.summon.illusionStats.lifeMaximum) >= 1 &&
        finite(summon.summon.illusionStats.lifeRegenBonus) &&
        (summon.summon.illusionStats.manaMaximum === undefined || finite(summon.summon.illusionStats.manaMaximum) && Number(summon.summon.illusionStats.manaMaximum) >= 0) &&
        (summon.summon.illusionStats.manaRegen === undefined || finite(summon.summon.illusionStats.manaRegen)) &&
        (summon.summon.illusionStats.masteryManaAura === undefined || summon.summon.illusionStats.masteryManaAura === 5) &&
        (summon.summon.illusionStats.attributes === undefined || record(summon.summon.illusionStats.attributes) &&
          [summon.summon.illusionStats.attributes.STR, summon.summon.illusionStats.attributes.AGI, summon.summon.illusionStats.attributes.INT].every(finite))) &&
      [summon.abyssHidden,summon.abyssMobile].every(value=>value===undefined||value===true) &&
      (summon.summon.soulEdge===undefined || record(summon.summon.soulEdge) && nonnegativeInteger(summon.summon.soulEdge.rank) && Number(summon.summon.soulEdge.rank)>=1 && Number(summon.summon.soulEdge.rank)<=6 && finite(summon.summon.soulEdge.agility)) &&
      (summon.summon.feastRank===undefined || nonnegativeInteger(summon.summon.feastRank) && Number(summon.summon.feastRank)<=6) &&
      (summon.summon.voidRanks === undefined || record(summon.summon.voidRanks) &&
        [summon.summon.voidRanks.walk,summon.summon.voidRanks.lock].every(rank=>nonnegativeInteger(rank)&&Number(rank)<=6)) &&
      (summon.summon.voidWalker === undefined || record(summon.summon.voidWalker) &&
        (summon.summon.voidWalker.used === undefined || summon.summon.voidWalker.used === true)) &&
      (summon.wolfOrder === undefined || (summon.summon.independent === true || summon.summon.mobile === true) && record(summon.wolfOrder) &&
        Array.isArray(summon.wolfOrder.path) && summon.wolfOrder.path.every(point) &&
        (summon.wolfOrder.type === "move" && point(summon.wolfOrder.point) ||
          summon.wolfOrder.type === "attack" && nonnegativeInteger(summon.wolfOrder.targetId))) &&
      (summon.walkDirection === undefined || point(summon.walkDirection)) &&
      (summon.summon.phantom === undefined || record(summon.summon.phantom) &&
        (summon.summon.phantom.agilityGift === undefined || summon.summon.phantom.agilityGift === 50) &&
        [summon.summon.phantom.forkRank, summon.summon.phantom.edgeRank].every(nonnegativeInteger) &&
        finite(summon.summon.phantom.agility) && typeof summon.summon.phantom.counted === "boolean") &&
      (summon.summon.wildHowlRank === undefined || nonnegativeInteger(summon.summon.wildHowlRank) &&
        Number(summon.summon.wildHowlRank) >= 1 && Number(summon.summon.wildHowlRank) <= 6) &&
      (summon.summon.beastmasterHasteRank === undefined || nonnegativeInteger(summon.summon.beastmasterHasteRank) &&
        Number(summon.summon.beastmasterHasteRank) >= 1 && Number(summon.summon.beastmasterHasteRank) <= 6) &&
      (summon.spawnOverlaps === undefined || Array.isArray(summon.spawnOverlaps) && summon.spawnOverlaps.every(nonnegativeInteger)) &&
      (summon.summon.range === undefined || finite(summon.summon.range) && Number(summon.summon.range)>0) &&
      (summon.summon.mobile === undefined || summon.summon.mobile === true) &&
      (summon.summon.mobileLayer === undefined || ["ground","fly"].includes(String(summon.summon.mobileLayer))) &&
      [summon.summon.attack, summon.summon.speed, summon.summon.green, summon.summon.blue].every(finite) &&
      (summon.summon.shadowDance === undefined || record(summon.summon.shadowDance) &&
        nonnegativeInteger(summon.summon.shadowDance.rank) && finite(summon.summon.shadowDance.attributes)) &&
      [summon.summon.manaBreak, summon.summon.manaCounter].every(value => value === undefined || value === true) &&
      [summon.summon.moonGlaiveRank, summon.summon.swordCleaveRank, summon.summon.output, summon.summon.damageTaken, summon.summon.criticalRank, summon.summon.spectreRank, summon.summon.overpowerRank, summon.summon.doomOverpowerRank].every(value =>
        value === undefined || finite(value) && Number(value) > 0))) &&
    (value.detectors === undefined || Array.isArray(value.detectors) && value.detectors.every(detector =>
      record(detector) && point(detector) && nonnegativeInteger(detector.id) && nonnegativeInteger(detector.ownerId) &&
      (detector.hp === undefined || finite(detector.hp) && Number(detector.hp) > 0))) &&
    Array.isArray(value.cards) && value.cards.every(card => record(card) && nonnegativeInteger(card.id) &&
      typeof card.card === "string" && cardTemplates.has(card.card) && point(card.point) &&
      finite(card.hp) && (card.bound === undefined || card.bound === true) && (card.invulnerable === undefined || card.invulnerable === true) &&
      nonnegativeInteger(card.charges) && Number(card.charges) > 0) &&
    (value.openingChoicesUnlocked === undefined || typeof value.openingChoicesUnlocked === "boolean") &&
    (value.chestReadyUs === undefined || nonnegativeInteger(value.chestReadyUs)) &&
    (value.openedChests === undefined || nonnegativeInteger(value.openedChests)) &&
    (value.inventory === undefined || Array.isArray(value.inventory) && value.inventory.every(item =>
      record(item) && (item.eternalAttribute === undefined || ["STR", "AGI", "INT"].includes(String(item.eternalAttribute))) && nonnegativeInteger(item.id) && typeof item.itemId === "string" && (items.has(item.itemId) || eventBoxes.has(item.itemId)) &&
      (item.slot === null || nonnegativeInteger(item.slot) && Number(item.slot) < 6) &&
      (item.towerId === undefined || item.slot !== null && (item.towerId === circleId ||
        (value.structures as Array<{ id: number }>).some(tower => tower.id === item.towerId) ||
        Array.isArray(value.summons) && value.summons.some(unit => unit.id === item.towerId && (unit.bear || record(unit.summon) && record(unit.summon.arcDouble))))) &&
      (item.invulnerable === undefined || item.invulnerable === true) &&
      (item.pawnable === undefined || typeof item.pawnable === "boolean") &&
      (item.hp === undefined || finite(item.hp) && Number(item.hp) > 0) &&
      nonnegativeInteger(item.charges) && point(item.point))) &&
    (value.books === undefined || Array.isArray(value.books) && value.books.every(book =>
      record(book) && nonnegativeInteger(book.id) && nonnegativeInteger(book.slot) && Number(book.slot) < 6 &&
      nonnegativeInteger(book.charges) && Number(book.charges) > 0 && prayerBooks.some(entry => entry.id === book.bookId))) &&
    (value.bookRestock === undefined || record(value.bookRestock) && Object.entries(value.bookRestock).every(([id, due]) =>
      prayerBooks.some(book => book.id === id) && Array.isArray(due) && due.every(nonnegativeInteger))) &&
    (value.shopRestock === undefined || record(value.shopRestock) && Object.entries(value.shopRestock).every(([id, due]) =>
      shopGoods.has(id) && Array.isArray(due) && due.every(nonnegativeInteger))) &&
    point(value.worker) && (value.approach === null || record(value.approach)) &&
    record(value.commandResults) && record(value.blackWeights) &&
    ["running", "failed", "won"].includes(String(value.phase));
}

const invite = /^#join=([a-f0-9]{24})$/.exec(location.hash)?.[1];
const hosting = location.hash === "#host";
let room: ReturnType<typeof openRoom> | undefined;
let online = false;
const store = createM3SaveStore(validProfile, validRun);
let run: Match | undefined;
let backgroundPauseRequested = document.hidden;
let profile: Profile = { score: 0, claims: [] };
let head: Head | undefined;
let writer: Pick<Parameters<Parameters<typeof store.withWriter>[0]>[0], "commit" | "restart"> | undefined;
let build: Build | undefined;
let busy = false;
let previousTime = performance.now();
let lastSave = previousTime;
let jobs: Promise<unknown> = Promise.resolve();
let lastControls = "";
let pendingCommand: string | undefined;
let pendingWorkerFeedback: string | undefined;
let pendingBuild: { commandId: string; key: string } | undefined;
let scoutWard: { itemId: number; towerId: number; mode: "scout" | "snow" | "teleport" } | undefined;
let pointSpell: {
  label: string;
  action: { type: "cast-hero"; towerId: number; skillId: HeroSpell } |
    { type: "cast-tower"; towerId: number; skillId: string };
} | undefined;
let artilleryTowerId: number | undefined;
let wolfMoveId: number | undefined;
const compatibleMap = () => !!run && run.mapVersion === mapVersion;
let releaseWriter: (() => void) | undefined;
let pendingTransaction: { id: string; action: Action; dueUs: number; draft?: Match } | undefined;
let simulation: {
  worker: Worker;
  hold?: { id: string; realMs: number };
  waitingForView: boolean;
  lastViewMs: number;
  held: boolean;
  continuation?: PerformanceContinuation["actions"];
} | undefined;
let workerDrainMs = 0;
const overBudgetSlices: OverBudgetSlice[] = [];
let recoveryStartedMs: number | undefined;
let replayOutcomes: FramePerformance["recordedOutcomes"];

function sendSimulation(message: SimulationInput) {
  simulation!.worker.postMessage(message);
}

async function prepareSimulation() {
  if (simulation || !compatibleMap()) return;
  await readAsset(simulationWorkerUrl, "战斗程序");
  await new Promise<void>((resolve, reject) => {
    const worker = new Worker(simulationWorkerUrl, { type: "module" });
    const owner = { worker, waitingForView: false, lastViewMs: 0, held: false };
    simulation = owner;
    const timeout = window.setTimeout(() => {
      worker.terminate();
      simulation = undefined;
      reject(new Error("战斗程序未能启动，请重新加载。"));
    }, 30_000);
    worker.onmessage = ({ data }: MessageEvent<SimulationOutput>) => {
      if (data.type === "ready") {
        window.clearTimeout(timeout);
        el("field").dataset.simulationReady = "true";
        resolve();
        return;
      }
      if (simulation === owner) acceptSimulation(data);
    };
    worker.onerror = () => {
      window.clearTimeout(timeout);
      reject(new Error("战斗程序加载失败，请检查网络后重新加载。"));
      if (simulation !== owner) return;
      worker.terminate();
      simulation = undefined;
      delete el("field").dataset.simulationReady;
      releaseWriter?.();
      el("save").textContent = "战斗计算中断。可重新载入最近存档。";
      retrySave.hidden = false;
    };
  });
}

function startSimulation() {
  if (!run || (!writer && !hosting) || !simulation || !compatibleMap()) return;
  if (document.hidden || backgroundPauseRequested) {
    run.clock.paused = true;
    backgroundPauseRequested = false;
    save();
  }
  simulation.held = false;
  simulation.hold = undefined;
  simulation.waitingForView = false;
  simulation.lastViewMs = 0;
  recoveryStartedMs = undefined;
  previousTime = performance.now();
  sendSimulation({ type: "load", run, realMs: previousTime });
}

function holdSimulation(id: string) {
  const request = { id, realMs: previousTime };
  simulation!.hold = request;
  sendSimulation({ type: "hold", realMs: request.realMs, requestId: request.id });
}

function acceptSimulation(message: Exclude<SimulationOutput, { type: "ready" }>) {
  if (message.type === "queued") {
    if (message.actionType === "stop-worker" && framePerformanceProbe()) performanceStops.set(message.id, message.dueUs);
    return;
  }
  if (message.type === "rejected") {
    if (message.actionType === "stop-worker" && framePerformanceProbe()) {
      rejectedStops.push({ id: message.id, atUs: message.atUs, terminal: message.terminal });
    }
    if (pendingBuild?.commandId === message.id) pendingBuild = undefined;
    if (pendingCommand === message.id) {
      pendingCommand = undefined;
      el("feedback").textContent = message.terminal ? "对局已结束。" : "指令未执行。";
    }
    return;
  }
  if (!simulation || message.run.matchId !== run?.matchId) return;
  if (message.type === "held") {
    const request = simulation.hold;
    if (message.requestId !== request?.id) return;
    previousTime = request.realMs;
    simulation.hold = undefined;
    simulation.held = true;
    run = message.run;
    if (document.hidden || backgroundPauseRequested) {
      run.clock.paused = true;
      backgroundPauseRequested = false;
      save();
    }
    if (message.requestId === "restart") restart();
    else if (pendingTransaction?.id === message.requestId) {
      pendingTransaction.dueUs = run.clock.targetUs + 1;
      // The mandatory opening panel blocks Resume after a background pause.
      if (pendingTransaction.action.type === "choose-opening") run.clock.targetUs = pendingTransaction.dueUs;
    }
    return;
  }

  simulation.waitingForView = false;
  const previous = run;
  const next = message.run;
  if (next.clock.paused) backgroundPauseRequested = false;
  run = next;
  room?.publish(next);
  if (recoveryStartedMs !== undefined && message.realMs >= recoveryStartedMs &&
      (next.phase !== "running" || next.clock.targetUs - next.queue.nowUs < 1_000_000)) {
    recoveryStartedMs = undefined;
  }
  workerDrainMs = Math.max(workerDrainMs, message.maxSliceMs ?? 0);
  if (message.overBudgetSlices) overBudgetSlices.push(...message.overBudgetSlices);
  const resultsChanged = Object.keys(previous.commandResults).length !== Object.keys(next.commandResults).length;
  const replay = framePerformanceProbe()?.continuation;
  if (replay && message.nextRecordedInput !== undefined) {
    replay.next = message.nextRecordedInput;
    if (resultsChanged) for (let index = 0; index < replay.next; index++) {
      const { id } = replay.actions[index];
      if (Object.hasOwn(next.commandResults, id) && !Object.hasOwn(previous.commandResults, id)) {
        (replayOutcomes ??= {})[id] = next.commandResults[id];
      }
    }
  }
  pendingWorkerFeedback ??= previous.approach?.command.id;
  showCompleted(next);
  const constructionCount = (state: Match) => state.structures.filter(tower => tower.pending).length;
  if (previous.phase !== next.phase || previous.wave !== next.wave || previous.seasonRevision !== next.seasonRevision ||
      previous.activityScore !== next.activityScore || previous.clock.paused !== next.clock.paused || previous.clock.speed !== next.clock.speed ||
      resultsChanged || constructionCount(previous) !== constructionCount(next) || saveRequested) save();
}

function writable() {
  const context = el("field").dataset.contextStatus;
  return (!context || context === "ready") && (!!writer || online) && !busy && !simulation?.hold && compatibleMap() && run?.phase === "running";
}

function send(action: Action) {
  if (!writable() || !run || pendingTransaction) return;
  if (action.type === "buy-item" || action.type === "buy-special") {
    action = { ...action, towerId: action.towerId ?? commandUI.selectedBuyer() };
  }
  action = { ...action, queued: action.queued ?? commandUI.queuedInput() };
  tickClock();
  const id = crypto.randomUUID();
  if (room) {
    const command = { id, matchId: run.matchId, action };
    if (hosting) sendSimulation({ type: "command", realMs: previousTime, command });
    else room.submit(command);
    pendingCommand = id;
    el("feedback").textContent = "指令已排队。";
    return id;
  }
  if (action.type === "buy-special" && action.shop === "score" ||
      action.type === "choose-opening" || action.type === "buy-event-box" || action.type === "exchange-hero" ||
      action.type === "use-item" && run.inventory?.some(item => item.id === action.itemId && eventBoxes.has(item.itemId))) {
    pendingTransaction = { id, action, dueUs: run.clock.targetUs + 1 };
    if (simulation && !simulation.held) holdSimulation(id);
    el("feedback").textContent = action.type === "choose-opening" ? "正在保存英雄选择…" :
      run.clock.paused ? "指令已排队，继续后执行。" : "指令已排队。";
    return id;
  }
  if (simulation && !simulation.held) {
    sendSimulation({ type: "command", realMs: previousTime, command: { id, matchId: run.matchId, action } });
    pendingCommand = id;
    el("feedback").textContent = run.clock.paused ? "指令已排队，继续后执行。" : "指令已排队。";
    return id;
  }
}

function addButton(parent: HTMLElement, label: string, action: () => void, disabled = !writable(), iconId?: string) {
  const button = document.createElement("button");
  button.textContent = label;
  button.disabled = disabled;
  button.addEventListener("click", action);
  if (iconId) {
    button.dataset.icon = iconId;
    prependOriginalIcon(button, iconId);
  }
  parent.append(button);
  return button;
}

const appearance = el("worker-appearance");
const appearanceLabels: Record<AppearanceSlot, string> = {
  worker: "工人外观", circle: "能量圈外观", aura: "工人光环", wings: "工人羽翼", title: "工人称号", accent: "工人装饰",
};
const appearanceOptions = appearanceSlots.flatMap(slot => {
  const group = document.createElement("details");
  group.name = appearance.id;
  const summary = document.createElement("summary");
  summary.textContent = appearanceLabels[slot];
  const choices = document.createElement("div");
  choices.className = "appearance-options";
  choices.setAttribute("role", "group");
  choices.setAttribute("aria-label", appearanceLabels[slot]);
  group.append(summary, choices);
  appearance.append(group);
  return [undefined, ...appearanceChoices.filter(choice => choice.slot === slot)].map(choice => {
    const control = addButton(choices, choice?.name.replace(/（(?:工人|能量圈)）$/, "") ?? "默认",
      () => send({ type: "choose-appearance", slot, choice: choice?.id }), true, choice?.id === "S516" ? choice.unitId : choice?.id);
    control.value = choice?.id ?? "";
    if (!control.querySelector("img")) setCommandIcon(control, choice ? "info" : "retry");
    return { slot, choice, control };
  });
});

function cardName(id: string) {
  const card = cardTemplates.get(id);
  return card ? `${card.name} · ${card.rarity}` : id;
}

function placeCard(id: number, card: string) {
  clearPlacement();
  build = { key: String(id), label: cardName(card), action: { type: "build-card", cardId: id } };
  el("feedback").textContent = "";
}

function structureName(id: string) {
  return towerLevels.get(id)?.name ?? id;
}

let recycleConfirmation: { matchId: string; towerId: number; time: number } | undefined;

let lastSeasonView = "";
function showSeasonTasks() {
  const seasons = run?.seasons ?? profile.seasons;
  const key = JSON.stringify(seasons);
  if (lastSeasonView === key) return;
  lastSeasonView = key;
  const container = el("season-tasks");
  container.replaceChildren();
  for (const name of seasonNames) {
    const definition = seasonDefinitions[name];
    const progress = seasons?.[name];
    const section = document.createElement("section");
    const heading = document.createElement("h3");
    heading.textContent = `${seasonTitles[name]} · ${progress?.points ?? 0}/300`;
    section.append(heading);
    const tasks = document.createElement("ul");
    for (const [id, task] of Object.entries(definition.tasks)) {
      const row = document.createElement("li");
      row.textContent = `${task["1"].slice(1, -1)} · ${progress?.counts[Number(id)] ?? 0}/${task["4"]}`;
      row.title = task["2"];
      tasks.append(row);
    }
    section.append(tasks);
    for (const [node, reward] of Object.entries(definition.rewards)) {
      if (reward["1"] !== 2 || !("3" in reward) || !progress?.unlocks.includes(String(reward["3"]))) continue;
      const entry = document.createElement("p");
      entry.textContent = `已解锁 ${reward["2"].slice(1, -1)}`;
      section.append(entry);
    }
    container.append(section);
  }
}

const supportsOpenSelector = CSS.supports("selector(select:open)");
document.addEventListener("change", event => {
  if (event.target instanceof HTMLSelectElement && event.target.dataset.choiceKey &&
      (!supportsOpenSelector || !event.target.matches(":open"))) {
    event.target.blur();
  }
});

function showControls() {
  showSeasonTasks();
  const wolves = run?.summons?.filter(unit => unit.summon?.independent || unit.summon?.mobile) ?? [];
  const bears = run?.summons?.filter(unit => unit.bear) ?? [];
  const availableWolfTargets = wolves.map(unit => wolfTargets(run!, unit.id));
  const arrowTargets = new Map(run?.structures.flatMap(tower => {
    const targets = flameArrowTargets(run!, tower.id);
    return targets ? [[tower.id, targets] as const] : [];
  }));
  const goldTargets = run?.inventory?.some(item => item.itemId === "i256" && item.slot !== null && item.towerId === undefined)
    ? transmuteTargets(run) : undefined;
  const goldReady = !!run && run.queue.nowUs >= (run.transmuteReadyUs ?? 0);
  const challengeWait = Math.max(0, Math.ceil(((run?.challengeReadyUs ?? 0) - (run?.queue.nowUs ?? 0)) / 1_000_000));
  el("challenge-status").textContent = challengeWait > 0 ? `下次预约还需 ${challengeWait} 秒` : "";
  const challengeReady = challengeWait === 0;
  const talentReady = !!run?.talent && run.queue.nowUs >= Math.max(run.talent.readyUs, run.talent.busyUntilUs);
  const aimedSpells = new Map<string, { id: number; unitId?: string; templateId?: string }[]>();
  if (run) {
    for (const tower of run.structures) {
      for (const [slot, rank] of Object.entries(tower.hero?.ranks ?? {})) {
        const id = activeHeroSkill(tower, slot);
        if (!rank || !isCastableHeroSkill(id)) continue;
        const mode = heroSpellTargetMode(id);
        if (mode === "unit") aimedSpells.set(`${tower.id}/${id}`, heroSpellTargets(run, tower.id, id as HeroSpell));
        if (mode === "ally") aimedSpells.set(`${tower.id}/${id}`, heroAllySpellTargets(run, tower, id));
      }
    }
  }
  const equipmentTargets = new Map<number, ReturnType<typeof controlEquipmentTargets>>();
  if (run) {
    for (const item of run.inventory ?? []) {
      if (item.towerId !== undefined && item.slot !== null && isTargetedEquipment(item.itemId)) {
        equipmentTargets.set(item.id, controlEquipmentTargets(run, item.towerId, item.itemId));
      }
    }
  }
  const locked = !writable();
  const key = JSON.stringify([
    goldTargets?.map(enemy => enemy.id), goldReady, run?.talent, talentReady, challengeReady, run?.challengeShopOpen, run?.challengeStages, run?.challengeStock,
    run?.progression, run?.abyss?.phase, run?.abyss?.round, run?.abyss?.heroId, run?.extremeChallengeUsed,
    run?.knifeUpgradePurchased,run?.awakeningPurchases,run?.scepterStonePurchases,run?.workerHidden,run?.ownedChoiceClaims,run?.roulette && [run.roulette.tier,run.roulette.tokens,run.roulette.position,!!run.roulette.spin],run?.kills,run?.spentKills,run?.forgingPurchases,run?.forgingTokens,
    run?.waveRewardSlots, run?.overdraftOpen, run?.overdraftPoints, run?.mysteryShopOpen, run?.mysteryRefreshUsed, run?.mysteryRefreshTokens, run?.mysteryRefreshClaims, run?.mysteryStock, run?.matchId, run?.phase, run?.openingCard, run?.openingCandidates, run?.openingChoicesUnlocked, run?.inventory, run?.qualificationShopOpen, run?.cards, run?.books, run?.structures.map(({ id, x, y, templateId, pending, qualification, hero, flameArrows, swordRainToken, snow, scepterSwap, scepterWard, doomBorrowed, autoModes }) =>
      [id, x, y, templateId, pending, qualification, hero, flameArrows, swordRainToken, snow?.token, scepterSwap?.grant, scepterWard, doomBorrowed, autoModes, arrowTargets.get(id)?.map(enemy => enemy.id)]),
    bears.map(unit => [unit.id, unit.autoModes]),
    wolves.map((unit, index) => [unit.id, unit.wolfOrder?.type, availableWolfTargets[index].map(enemy => enemy.id)]),
    run?.workerSharing, run && run.queue.nowUs >= (run.workerBenefitReadyUs ?? 0),
    run?.snowDuration, run?.activityScore, run?.fragments, run?.blackWeights, run?.gold, run?.lumberMill,
    run?.mallHeroClaims, run?.scoreHeroClaimed, run && spendableScore(run), run?.wave, pendingTransaction?.id, run?.appearance, run && seasonNames.map(season=>run?.seasons?.[season].unlocks),
    locked, build?.key, wolfMoveId, scoutWard, pointSpell, artilleryTowerId,
    run?.structures.map(tower => [tower.id, tower.autoModes?.nativeSlow, tower.autoModes?.nativeBloodlust]),
    [...aimedSpells].map(([id, enemies]) => [id, enemies.map(enemy => enemy.id)]),
    [...equipmentTargets].map(([id, enemies]) => [id, enemies.map(enemy => enemy.id)]),
  ]);
  // Keep the native picker attached until selection or dismissal.
  if (lastControls === key || document.querySelector("aside select:focus") ||
      (supportsOpenSelector && document.querySelector("aside select:open"))) return;
  const selections = new Map<string, string>();
  for (const control of document.querySelectorAll<HTMLSelectElement>("select[data-choice-key]")) {
    if (control.selectedIndex >= 0) selections.set(control.dataset.choiceKey!, control.value);
  }
  lastControls = key;
  el("opening").hidden = !run || !canChooseOpening(run);
  const voucher = run?.inventory?.some(item=>item.itemId==="v099" && item.slot!==null && item.towerId===undefined);
  el("exchanges").hidden = !run?.qualificationShopOpen && !voucher;
  el("exchange-cost").textContent = voucher ? "消耗一张突破协助，每局限用一次。" : "每次消耗背包中前五张 R 卡，第15波开放。";
  el<HTMLButtonElement>("exchange").disabled = locked;
  el<HTMLButtonElement>("buy-ordinary").disabled = locked;
  el<HTMLSelectElement>("ordinary-goods").disabled = locked;

  const rewards = el("wave-rewards");
  rewards.replaceChildren();
  for (const [slot, reward] of waveRewards.entries()) {
    const status = run?.waveRewardSlots?.[slot] ?? 0;
    if (status === 1 || status === 2) {
      addButton(rewards, `第 ${reward.claimable} 波奖励 · ${items.get(reward.itemId)!.name}`,
        () => send({ type: "claim-wave", slot }), locked || status !== 2, reward.itemId);
    }
  }
  const overdraft = el<HTMLButtonElement>("overdraft");
  overdraft.hidden = !run?.overdraftOpen;
  overdraft.disabled = locked || (run?.overdraftPoints ?? 0) >= 20;
  overdraft.textContent = `透支 ${run?.overdraftPoints ?? 0}/20`;
  overdraft.onclick = () => send({ type: "overdraft" });
  el("mystery-shop").hidden = !run?.mysteryShopOpen;
  el("challenge-shop").hidden = !run?.challengeShopOpen && !(run?.mode?.mode === "extreme" && run.battleStage === "main");
  const mystery = el("mystery-stock");
  const challenge = el("challenge-stock");
  mystery.replaceChildren();
  challenge.replaceChildren();
  for (const [shop, panel, stock] of [
    ["mystery", mystery, run?.mysteryStock], ["challenge", challenge, run?.challengeStock],
  ] as const) {
    for (const [itemId, count] of Object.entries(stock ?? {})) {
      if (!count) continue;
      const fields = itemFields.get(itemId)!;
      const price = [fields.goldcost && `${fields.goldcost} 金`, fields.lumbercost && `${fields.lumbercost} 木`].filter(Boolean).join("、");
      addButton(panel, `${items.get(itemId)!.name} ×${count}${price ? " · " + price : ""}`,
        () => send({ type: "buy-special", shop, itemId }), locked, itemId);
    }
  }
  if (run?.mysteryShopOpen) {
    const remaining = Math.max(0, mysteryRefreshLimit(run) - run.mysteryRefreshUsed!);
    const tokens = run.mysteryRefreshTokens!;
    addButton(mystery, `${items.get("i399")!.name} · 普通 ${remaining} 次 · 令牌 ${tokens} 枚`,
      () => send({ type: "buy-special", shop: "mystery", itemId: "i399" }), locked || remaining + tokens === 0);
  }
  if (run?.mode?.mode === "extreme" && run.battleStage === "main") {
    addButton(challenge, '挑战毁灭守卫 · 每局一次', () => send({type:"reserve-challenge",unitId:"m409"}), locked || !!run.extremeChallengeUsed, "m409");
  }
  for (const template of challengeTemplates.filter(entry => run?.challengeShopOpen && entry.stage === (run?.challengeStages?.[entry.family] ?? 0))) {
    addButton(challenge, `预约${template.name} ${template.stage + 1} 阶`, () =>
      send({ type: "reserve-challenge", unitId: template.unitId }), locked || !challengeReady, template.unitId);
  }
  const talents = el("talents");
  const upgrades = el("hero-upgrade-stock");
  upgrades.replaceChildren();
  for (const id of ["i284","i285","i292","i297"] as const) {
    const crystal = id === "i284" || id === "i285";
    const price = id === "i284" ? 1300 : id === "i285" ? 80000 :
      100000 * 2 ** (id === "i292" ? run?.awakeningPurchases ?? 0 : run?.scepterStonePurchases ?? 0);
    addButton(upgrades,`${items.get(id)!.name} · ${price} 金`,()=>send({type:"buy-hero-upgrade",itemId:id}),
      locked || !!run?.workerHidden || crystal && !!run?.knifeUpgradePurchased || id === "i285" && (run?.wave ?? 0) < 36,id);
  }
  talents.closest<HTMLElement>("section")!.hidden = !!run?.battleStage && run.battleStage !== "main";
  talents.replaceChildren();
  const owned = el("owned-choice-stock");
  owned.replaceChildren();
  for (const kind of ["SR","divine","artifact"] as const) {
    const row = document.createElement("div");
    const select = document.createElement("select");
    const label = kind === "SR" ? "自选SR · 消耗1张SR" : kind === "divine" ? "自选天赋书 · 第11波 · 1500金" : "自选神器 · 第6波";
    select.setAttribute("aria-label",label);
    select.dataset.choiceKey = `owned/${kind}`;
    for (const id of choiceRewards.owned[kind]) select.add(new Option(kind === "SR" ? cardName(id) : items.get(id)!.name,id));
    row.append(select);
    addButton(row,run?.ownedChoiceClaims?.includes(kind) ? "已兑换" : label,()=>send({type:"claim-owned-choice",kind,resultId:select.value}),
      locked || !!run?.workerHidden || run?.battleStage!=="main" || !!run?.ownedChoiceClaims?.includes(kind) || (run?.wave??0)<(kind==="divine"?11:kind==="artifact"?6:0)).dataset.choice = kind;
    owned.append(row);
  }
  const roulette=run?.roulette;
  el("roulette-shop").hidden=!roulette;
  const wheel=el("roulette-stock");wheel.replaceChildren();
  if (roulette) {
    const status=document.createElement("p");
    status.textContent=`剩余 ${roulette.tokens} 次 · 奖励等级 ${Math.min(5,roulette.tier)}`;
    wheel.append(status);
    const rewards=document.createElement("ol");
    for (const [index,reward] of roulette.offers.entries()) {
      const row=document.createElement("li");
      row.textContent=reward.kind==="item" ? `${items.get(reward.itemId!)?.name ?? cardName(reward.itemId!)}${reward.amount>1?` ×${reward.amount}`:""}` :
        `${reward.kind==="gold"?"金币":reward.kind==="lumber"?"木材":"积分"} +${reward.amount}`;
      if (roulette.position===index+1) {row.style.fontWeight="bold";row.setAttribute("aria-current","true");}
      rewards.append(row);
    }
    wheel.append(rewards);
    addButton(wheel,roulette.spin?"转动中…":"转动",()=>send({type:"spin-roulette"}),locked || !!roulette.spin || roulette.tokens<1 || roulette.tier>5 || run?.battleStage!=="main");
  }
  const killStock=el("kill-reward-stock");killStock.replaceChildren();
  const killTokens=2*(run?.kills??0)-(run?.spentKills??0);
  const killStatus=document.createElement("p");killStatus.textContent=`可用杀敌数 ${killTokens}`;killStock.append(killStatus);
  const killLabels:Record<string,string>={i362:"2000金币",i363:"一级宝箱与钥匙",i364:"5000金币",i365:"二级宝箱与钥匙",i366:"三级宝箱与钥匙",i367:"四级宝箱与钥匙",i368:"随机完美妖刀",i753:"永恒闪电",i754:"力量宝石",i755:"敏捷宝石",i756:"智慧宝石",i757:"湮灭之眼",i758:"净魂之魄"};
  for (const [offer,price] of Object.entries(activities.killPrices)) addButton(killStock,`${killLabels[offer]} · ${price}杀敌`,()=>send({type:"buy-kill-reward",offer}),locked || !!run?.workerHidden || (run?.wave??0)<1 || killTokens<price,offer);
  const talent = run?.talent;
  const forging=el("forging-stock");forging.replaceChildren();
  const forgePrice=30000+5000*(run?.forgingPurchases??0);
  const forgeStatus=document.createElement("p");forgeStatus.textContent=`剩余 ${run?.forgingTokens??0} 次 · ${forgePrice}金币 · 第25波起每5波增加一次`;
  forging.append(forgeStatus);
  for (const [offer,reward] of Object.entries(activities.forging)) addButton(forging,items.get(reward)!.name,()=>send({type:"forge-equipment",offer}),locked || !!run?.workerHidden || !(run?.forgingTokens??0),reward);
  if (talent) {
    const name = talentChoices.find(entry => entry.id === talent.id)!.name;
    const status = document.createElement("span");
    status.textContent = `${name} Lv${talent.rank}`;
    talents.append(status);
    if (talentRules.get(talent.id)?.cooldown && !["W018","W020"].includes(talent.id)) {
      addButton(talents, "施放", () => send({ type: "cast-talent" }), locked || !talentReady);
    }
  } else {
    for (const { choice, name } of talentChoices) {
      addButton(talents, name, () => send({ type: "choose-talent", choice }));
    }
  }

  const choices = el("choices");
  choices.replaceChildren();
  for (const card of run?.openingCandidates ?? []) {
    const choice = addButton(choices, cardName(card), () => send({ type: "choose-opening", card }), locked || !!pendingTransaction, card);
    choice.dataset.rarity = cardTemplates.get(card)!.rarity;
  }

  const builds = el("builds");
  builds.replaceChildren();
  for (const tower of Object.keys(directBuilds) as Array<keyof typeof directBuilds>) {
    addButton(builds, `${workerTowers.get(tower)!.name} · ${directBuilds[tower].gold} 金`, () => {
      clearPlacement();
      build = { key: tower, label: workerTowers.get(tower)!.name, action: { type: "build-worker-tower", tower } };
      el("feedback").textContent = "";
    }, !writable(), tower).setAttribute("aria-pressed", String(build?.key === tower));
  }

  const draws = el("draws");
  draws.replaceChildren();
  for (const draw of Object.keys(drawNames) as Array<keyof typeof drawNames>) {
    const definition = configuration.cardRolls[draw];
    const button = addButton(draws, `${drawNames[draw]} · ${definition.gold} 金`, () => send({ type: "draw", draw }), locked, draw);
    button.title = definition.ranges.map(([min, max, rarity]) => `${rarity} ${Number(max) - Number(min) + 1}%`).join(" · ");
  }

  const weightStock = el("black-weight-stock");
  const selectedWeightCard = weightStock.querySelector("select")?.value;
  weightStock.replaceChildren();
  if (run) {
    const weights = run.blackWeights;
    const total = configuration.cardPools.SR.reduce((sum, card) => sum + weights[card], 0);
    const srPercent = configuration.cardRolls.i005.ranges.filter(range => range[2] === "SR")
      .reduce((sum, [min, max]) => sum + Number(max) - Number(min) + 1, 0);
    const select = document.createElement("select");
    select.setAttribute("aria-label", "提升黑卡权重的英雄");
    for (const card of configuration.cardPools.SR) select.append(new Option(cardName(card), card));
    if (selectedWeightCard) select.value = selectedWeightCard;
    select.disabled = locked;
    const status = document.createElement("span");
    const buy = addButton(weightStock, "提升权重", () => send({type:"buy-weight",card:select.value}));
    const updateWeight = () => {
      const weight = weights[select.value];
      const price = blackWeightPrice(weight);
      status.textContent = `权重 ${weight} · SR池内 ${(100 * weight / total).toFixed(2)}% · 黑卡总体 ${(srPercent * weight / total).toFixed(2)}%`;
      buy.textContent = `提升权重 · ${price} 金`;
      buy.disabled = locked || run!.gold < price;
    };
    select.onchange = updateWeight;
    weightStock.prepend(select, status);
    updateWeight();
  }

  const lumberMill = el("lumber-mill");
  lumberMill.replaceChildren();
  if (run?.lumberMill) {
    const mill = run.lumberMill;
    const status = document.createElement("span");
    status.textContent = `等级 ${Math.min(20, mill.research + 1)} · 每20秒 +${Math.floor(Math.min(20, mill.research + 1) * 1.5)} 木`;
    lumberMill.append(status);
    const price = 700 + 300 * mill.research;
    addButton(lumberMill, mill.research >= 20 ? "已完成研究" : mill.readyUs !== undefined ? "升级中…" : `升级 · ${price} 金`,
      () => send({type:"upgrade-lumber-mill"}), locked || mill.research >= 20 || mill.readyUs !== undefined || run.gold < price);
  }

  const prayer = el("prayer");
  prayer.replaceChildren();
  for (const book of prayerBooks) {
    addButton(prayer, `${book.name} · ${book.gold} 金`, () => send({ type: "buy-book", bookId: book.id }), locked, book.id);
  }

  const pack = el("books");
  pack.textContent = run?.books?.map(book =>
    `${prayerBooks.find(entry => entry.id === book.bookId)!.name} ×${book.charges}`).join(" · ") || "工人未持有经验道具。";

  function addItemTransfer(row: HTMLElement, itemId: number, name: string, from?: number) {
    const targets = document.createElement("select");
    targets.setAttribute("aria-label", `${name}的转交目标`);
    targets.dataset.choiceKey = `transfer/${itemId}`;
    if (from !== undefined) targets.append(new Option("工人", ""));
    if (from !== circleId) targets.append(new Option("能量圈", String(circleId)));
    for (const tower of [...(run?.structures ?? []), ...bears]) {
      if (tower.id === from || tower.pending) continue;
      targets.append(new Option(`${tower.bear ? "熊灵" : structureName(tower.templateId)} #${tower.id}`, String(tower.id)));
    }
    row.append(targets);
    addButton(row, "转交", () => send({
      type: "transfer-item", itemId, towerId: targets.value === "" ? undefined : Number(targets.value),
    }));
  }

  const benefits = el("worker-benefits");
  benefits.replaceChildren();
  if (run) {
    const share = addButton(benefits, run.workerSharing ? "关闭助手加成分享" : "开启助手加成分享",
      () => send({ type: "toggle-worker-sharing" }), locked);
    share.setAttribute("aria-pressed", String(Boolean(run.workerSharing)));
  }
  appearance.hidden = !run;
  for (const { slot, choice, control } of appearanceOptions) {
    const unlocked = !choice || appearanceUnlocked(choice, run?.seasons);
    control.disabled = locked || !unlocked;
    control.title = unlocked ? "" : "尚未解锁";
    control.setAttribute("aria-pressed", String(run?.appearance?.[slot] === choice?.id));
  }

  const eventShop = el("event-boxes");
  eventShop.replaceChildren();
  if (run) {
    for (const [offer, box] of eventBoxOffers) {
      addButton(eventShop, `${box.name} · ${eventBoxCost} 活动积分`,
        () => send({ type: "buy-event-box", offer }), locked || !!pendingTransaction || (run.activityScore ?? 0) < eventBoxCost, offer);
    }
    for (const tier of [1,2] as const) {
      const claimed = run.mysteryRefreshClaims?.includes(tier);
      const fragments = 40 * tier;
      const score = 150 * tier;
      const price = (run.fragments ?? 0) >= fragments ? `${fragments} 碎片` : `${score} 积分`;
      addButton(eventShop, `刷新次数 +1 · ${price}${claimed ? " · 已兑换" : ""}`,
        () => send({type:"buy-mystery-refresh",tier}), locked || !!run.workerHidden || !!claimed ||
          ((run.fragments ?? 0) < fragments && spendableScore(run) < score), tier === 1 ? "i360" : "i361");
    }
    addButton(eventShop, "20 碎片换100积分", () => send({type:"exchange-fragments"}),
      locked || !!run.workerHidden || (run.fragments ?? 0) < 20, "i850");
  }

  const heroExchange = el("hero-exchange");
  heroExchange.hidden = !heroExchangeOffers.size;
  const offers = el("hero-exchange-offers");
  offers.replaceChildren();
  if (run) for (const [offer, definition] of heroExchangeOffers) {
    const card = offer === "i546" ? run.weeklyHero ?? definition.card : definition.card;
    const blocked = definition.cost ? run.scoreHeroClaimed || spendableScore(run) < definition.cost :
      run.mallHeroClaims?.includes(offer) || (run.mallHeroClaims?.length ?? 0) >= mallHeroLimit(run.wave);
    const exchangeButton = addButton(offers, `${cardName(card)} · 1 张 SR${definition.cost ? ` ＋ ${definition.cost} 积分` : ""}`,
      () => send({ type: "exchange-hero", offer }), locked || !!blocked || !!pendingTransaction || !run.cards.some(card=>card.slot!==null && summonCards.get(card.card)?.itemFields.Level===13), card);
    exchangeButton.dataset.heroExchange = offer;
  }

  const inventory = el("worker-items");
  inventory.replaceChildren();
  if (run) for (const item of run.inventory?.filter(entry => entry.towerId === undefined) ?? []) {
    const name = (eventBoxes.get(item.itemId) ?? items.get(item.itemId))!.name + (item.charges > 1 ? ` ×${item.charges}` : "");
    const row = document.createElement("div");
    row.className = "controls";
    prependOriginalIcon(row, item.itemId);
    if (item.slot === null) {
      addButton(row, `拾取${name}`, () => send({ type: "pick-up-item", itemId: item.id }));
    } else {
      if (item.itemId === "i256") {
        const targets = document.createElement("select");
        targets.setAttribute("aria-label", "点金目标");
        targets.dataset.choiceKey = `use/${item.id}`;
        for (const enemy of goldTargets ?? []) targets.append(new Option(`${enemy.unitId} #${enemy.id}`, String(enemy.id)));
        row.append(targets);
        addButton(row, "使用点金手", () => send({ type: "use-item", itemId: item.id, targetId: Number(targets.value) }),
          locked || !goldReady || !goldTargets?.length).setAttribute("data-item-id", item.itemId);
      } else if (item.itemId === "i329") {
        const targets = document.createElement("select");
        targets.setAttribute("aria-label", "无尽魔石使用目标");
        targets.dataset.choiceKey = `use/${item.id}`;
        for (const sword of run.inventory!.filter(entry => ["i131","i133","i262"].includes(entry.itemId)))
          targets.append(new Option(`${items.get(sword.itemId)!.name} · ${sword.charges}/1400`, String(sword.id)));
        row.append(targets);
        addButton(row, "注入100魂魄", () => send({type:"use-item",itemId:item.id,targetId:Number(targets.value)}),locked || !targets.options.length);
      } else if (item.itemId === "i724") {
        const targets = document.createElement("select");
        targets.setAttribute("aria-label", "巨魔飞斧转化目标");
        targets.dataset.choiceKey = `use/${item.id}`;
        for (const unit of run.structures.filter(unit => unit.templateId === "n182" && !unit.pending))
          targets.append(new Option(`树魔狂战士 Max #${unit.id}`, String(unit.id)));
        row.append(targets);
        addButton(row, "转化为巨魔战将", () => send({ type: "use-item", itemId: item.id, targetId: Number(targets.value) }),
          locked || targets.options.length===0 || run.population+20>run.populationLimit).setAttribute("data-item-id", item.itemId);
      } else if (usableWorkerItem(item.itemId)) {
        addButton(row, `使用${name}`, () => send({ type: "use-item", itemId: item.id }))
          .setAttribute("data-item-id", item.itemId);
      } else {
        const label = document.createElement("span");
        label.textContent = name;
        row.append(label);
      }
      if (canMoveItem(item.itemId)) {
        addButton(row, `丢下${name}`, () => send({ type: "drop-item", itemId: item.id }));
        addItemTransfer(row, item.id, name);
      }
    }
    inventory.append(row);
  }

  const cards = el("cards");
  cards.replaceChildren();
  for (const card of [...run?.cards ?? []].sort((a, b) => (a.slot ?? 6) - (b.slot ?? 6))) {
    const control = addButton(cards, card.slot === null ? `拾取 ${cardName(card.card)}` : cardName(card.card), () => {
      if (card.slot === null) send({ type: "pick-up-card", cardId: card.id });
      else placeCard(card.id, card.card);
    }, locked, card.card);
    control.dataset.rarity = cardTemplates.get(card.card)!.rarity;
    control.setAttribute("aria-pressed", String(build?.key === String(card.id)));
    if (card.slot !== null) {
      if (!card.bound) addButton(cards, `丢下 ${cardName(card.card)}`, () => send({ type: "drop-card", cardId: card.id }));
      if (talent?.id === "W012" && card.slot !== 0) {
        addButton(cards, `${cardName(card.card)}放入第一格`, () => send({ type: "swap-worker-slots", from: card.slot!, to: 0 }));
      }
    }
  }

  function showEquipment(container: HTMLElement, towerId: number) {
    const entries = run?.inventory?.filter(item => item.towerId === towerId) ?? [];
    for (const item of entries) {
      const gear = document.createElement("div");
      const name = (eventBoxes.get(item.itemId) ?? items.get(item.itemId))!.name;
      gear.textContent = `${name}${item.charges > 1 ? " ×" + item.charges : ""} `;
      prependOriginalIcon(gear, item.itemId);
      if (towerId !== circleId && isActiveTowerEquipment(item.itemId) && item.slot !== null) {
        const label = "施放" + name;
        addButton(gear, label, () => send({ type: "cast-equipment", itemId: item.id, towerId }), locked);
      }
      const eligible = equipmentTargets.get(item.id);
      if (eligible) {
        const targets = document.createElement("select");
        targets.setAttribute("aria-label", name + "目标");
        targets.dataset.choiceKey = `equipment/${item.id}`;
        for (const enemy of eligible) targets.append(new Option(`${enemy.unitId} #${enemy.id}`, String(enemy.id)));
        gear.append(targets);
        addButton(gear, "施放" + name, () => send({ type: "cast-equipment", towerId, itemId: item.id, targetId: Number(targets.value) }),
          locked || !targets.options.length);
      }
      if (item.itemId === "i325" && towerId !== circleId) {
        const duration = document.createElement("select");
        duration.setAttribute("aria-label", "落雪引导时长");
        for (let seconds = 1; seconds <= 4; seconds++) duration.append(new Option(`${seconds}秒`, String(seconds)));
        duration.value = String(run?.snowDuration ?? 4);
        duration.onchange = () => send({ type: "set-snow-duration", seconds: Number(duration.value) });
        gear.append(duration);
        addButton(gear, "施放落雪", () => {
          clearPlacement();
          scoutWard = { itemId: item.id, towerId, mode: "snow" };
        }, locked);
      }
      if ((item.itemId === "i207" || item.itemId === "i230" || item.itemId === "i234" || item.itemId === "i236") && towerId !== circleId) {
        addButton(gear, "使用" + name, () => {
          clearPlacement();
          scoutWard = { itemId: item.id, towerId, mode: "teleport" };
        }, locked);
      }
      if (item.itemId === "i235" && run?.structures.some(tower => tower.id === towerId && tower.hero && !tower.pending)) {
        addButton(gear, "放置侦查守卫", () => {
          clearPlacement();
          scoutWard = { itemId: item.id, towerId, mode: "scout" };
        }, locked);
      }
      if (canMoveItem(item.itemId)) {
        addItemTransfer(gear, item.id, name, towerId);
        addButton(gear, "丢下", () => send({ type: "drop-item", itemId: item.id }));
      }
      container.append(gear);
    }
  }
  const circleItems = el("circle-items");
  circleItems.replaceChildren();
  if (run) {
    const title = document.createElement("h3");
    title.textContent = "能量圈背包";
    circleItems.append(title);
    showEquipment(circleItems, circleId);
  }

  const structures = el("structures");
  structures.replaceChildren();
  for (const tower of run?.structures.filter(unit=>!unit.abyssHidden) ?? []) {
    const row = document.createElement("div");
    const label = document.createElement("span");
    label.textContent = `${structureName(tower.templateId)} · ${tower.templateId}${tower.qualification ? " · " + tower.qualification : ""}`;
    row.append(label);
    if (run?.abyss?.phase==="preparing" && tower.hero && !tower.pending)
      addButton(row,"深渊出战",()=>send({type:"select-abyss-hero",towerId:tower.id}),locked);
    if (tower.pending) {
      addButton(row, "取消", () => send({ type: "cancel-construction", towerId: tower.id }));
    } else {
      showEquipment(row, tower.id);
      if (weapons[tower.templateId]?.some(weapon => weapon.kind === "artillery")) {
        addButton(row, "炮击地面", () => {
          clearPlacement();
          artilleryTowerId = tower.id;
          el("feedback").textContent = "选择炮击落点。";
        }, locked).setAttribute("aria-pressed", String(artilleryTowerId === tower.id));
        const targets = artilleryItems(run!, tower.id);
        if (targets.length) {
          const select = document.createElement("select");
          select.setAttribute("aria-label", "炮击物品目标");
          select.dataset.choiceKey = `artillery/${tower.id}`;
          for (const target of targets) {
            const name = "card" in target ? cardName(target.card) : (eventBoxes.get(target.itemId) ?? items.get(target.itemId))!.name;
            select.append(new Option(`${name} #${target.id}`, String(target.id)));
          }
          row.append(select);
          addButton(row, "炮击物品", () => {
            clearPlacement();
            send({ type: "attack-ground-item", towerId: tower.id, objectId: Number(select.value) });
          }, locked);
        }
      }
      if (talent?.id === "W018") {
        addButton(row, "神兵天降", () => send({ type: "cast-talent", towerId: tower.id }), locked || !talentReady);
      }
      if (talent?.id === "W020" && tower.hero) {
        addButton(row, "醍醐灌顶", () => send({type:"cast-talent",towerId:tower.id}), locked || !talentReady || tower.hero.level===30);
      }
      const upgrade = towerLevels.get(tower.templateId)?.upgrade;
      if (upgrade) addButton(row, `升级 · ${upgrade.gold} 金`, () => send({ type: "upgrade-tower", towerId: tower.id }));
      const activeMatch = run!;
      const hero = tower.hero;
      if (hero) {
        const stat = document.createElement("p");
        stat.textContent = `等级 ${hero.level} · 经验 ${hero.xp} · 技能点 ${hero.points}${hero.talentAttributes ? " · 天赋三围 +" + hero.talentAttributes : ""}${qualified(activeMatch, tower.id) ? " · 突破资格生效" : ""}`;
        if (hero.divineForm) stat.textContent += ` · 神能 ${hero.divineForm.id} · ${hero.divineForm.stars} 星`;
        row.append(stat);
        if (activeMatch.lifeDrains?.[tower.id]) addButton(row, "停止生命汲取", () => send({ type: "stop-tower-cast", towerId: tower.id }), locked);
        const skills = document.createElement("div");
        skills.className = "controls";
        for (const skill of learnableSkills(tower.templateId)) {
          const rank = hero.ranks[skill.skillId] ?? 0;
          const required = learningLevel(hero, tower.templateId, skill.skillId);
          const label = required === undefined ? `${skill.name} Lv${rank}` :
            `学习${skill.name} Lv${rank + 1}（需 ${required} 级）`;
          const learn = addButton(skills, label, () => send({ type: "learn-skill", towerId: tower.id, skillId: skill.skillId }),
            locked || hero.points < 1 || required === undefined || hero.level < required);
          prependOriginalIcon(learn, skill.skillId, true);
          if (rank) addHeroCast(activeHeroSkill(tower, skill.skillId), skill.name);
          if (rank && ["A091","A059"].includes(skill.skillId)) {
            const enabled = tower.autoModes?.[skill.skillId] === true;
            const toggle = addButton(skills, `${enabled ? "关闭" : "开启"}自动${skill.name}`,
              () => send({ type: "set-auto-mode", towerId: tower.id, key: skill.skillId, enabled: !enabled }), locked);
            toggle.setAttribute("aria-pressed", String(enabled));
          }
        }
        for (const id of tower.invoker?.slots ?? []) addHeroCast(id, invokerSkillNames[id]);
        if (hero.ranks.A225) for (const [attribute, name] of [["STR", "力量"], ["AGI", "敏捷"]] as const) {
          const active = tower.morphShift?.attribute === attribute;
          const toggle = addButton(skills, active ? `停止转${name}` : `转为${name}`,
            () => send({ type: "toggle-morph", towerId: tower.id, attribute }), locked);
          toggle.setAttribute("aria-pressed", String(active));
        }
        for (const { id, rank, name } of doomAbilities(tower)) {
          const text = `${name} Lv${rank}`;
          if (isCastableHeroSkill(id)) {
            addHeroCast(id, text);
            if (heroAutoCastOrder.some(automatic => automatic === id)) {
              const enabled = tower.autoModes?.[id] !== false;
              const toggle = addButton(skills, `${enabled ? "关闭" : "开启"}自动${name}`,
                () => send({ type: "set-auto-mode", towerId: tower.id, key: id, enabled: !enabled }), locked);
              toggle.setAttribute("aria-pressed", String(enabled));
            }
          } else {
            const label = document.createElement("span");
            label.textContent = text;
            skills.append(label);
          }
        }
        function addHeroCast(skillId: string, name: string) {
          if (!isCastableHeroSkill(skillId)) return;
          const mode = heroSpellTargetMode(skillId);
          if (mode === "point") {
            const label = ["A094","A303"].includes(skillId) && tower.scepterWard ? "强化群蛇守卫" : name;
            addButton(skills, `施放${label}`, () => {
              clearPlacement();
              pointSpell = { action: { type: "cast-hero", towerId: tower.id, skillId: skillId as HeroSpell }, label };
            }, locked, skillId);
          } else if (mode === "unit" || mode === "ally") {
            const targets = document.createElement("select");
            targets.setAttribute("aria-label", name + "目标");
            targets.dataset.choiceKey = `hero/${tower.id}/${skillId}`;
            for (const target of aimedSpells.get(`${tower.id}/${skillId}`) ?? []) {
              targets.append(new Option(`${target.templateId ? structureName(target.templateId) : target.unitId} #${target.id}`, String(target.id)));
            }
            skills.append(targets);
            addButton(skills, `施放${name}`, () => send({ type: "cast-hero", towerId: tower.id, skillId,
              targetId: Number(targets.value) }), locked || targets.options.length === 0, skillId);
          } else {
            addButton(skills, `施放${name}`, () => send({ type: "cast-hero", towerId: tower.id, skillId }), locked, skillId);
          }
        }
        if (hero.ranks.A350) addHeroCast("A350", "闪烁");
        if (hero.ranks.A345) stat.textContent += ` · 腐肉堆积 ${tower.fleshKills ?? 0}/1400`;
        if (tower.painStacks !== undefined) stat.textContent += ` · 痛苦 ${tower.painStacks} 层`;
        if (hero.ranks.A340) {
          addHeroCast("A340", "全部引爆");
          for (const [mineId, mine] of Object.entries(activeMatch.techiesMines ?? {})) {
            if (mine.towerId !== tower.id || mine.kind !== "remote") continue;
            addButton(skills, `引爆炸弹（${Math.round(mine.x)}, ${Math.round(mine.y)}）`, () =>
              send({ type: "detonate-mine", towerId: tower.id, mineId: Number(mineId) }), locked);
          }
        }
        if (hero.ranks.A106) {
          addButton(skills, "施放雷云", () => {
            clearPlacement();
            pointSpell = { action: { type: "cast-hero", towerId: tower.id, skillId: "A106" }, label: "雷云" };
          }, locked);
        }
        if (tower.scepterSwap) {
          const target = document.createElement("select");
          target.setAttribute("aria-label", "移形换位目标");
          target.dataset.choiceKey = `swap/${tower.id}`;
          for (const ally of [...activeMatch.structures, ...(activeMatch.summons ?? [])]) {
            if (ally !== tower && !ally.pending) target.append(new Option(`${structureName(ally.templateId)} #${ally.id}`, String(ally.id)));
          }
          target.append(new Option("自身", String(tower.id)), new Option("工人（无法换位）", "-1"),
            new Option("能量圈（无法换位）", String(circleId)));
          skills.append(target);
          addButton(skills, "移形换位", () => send({ type: "cast-scepter-swap", towerId: tower.id, targetId: Number(target.value) }),
            locked || target.options.length === 0);
        }
        if (heroSkins.some(skin=>skin.to===tower.templateId)) addButton(skills,"恢复默认皮肤",()=>send({type:"choose-skin",towerId:tower.id,choice:"default"}),locked);
        for (const skin of heroSkins.filter(skin => skin.from === heroSkinBase(tower.templateId))) {
          addButton(skills, "切换" + skin.name, () => send({ type: "choose-skin", towerId: tower.id, choice: skin.choice }), locked);
        }
        for (const book of activeMatch.books ?? []) {
          const name = prayerBooks.find(entry => entry.id === book.bookId)!.name;
          addButton(skills, `使用${name}`, () => send({ type: "use-book", itemId: book.id, towerId: tower.id }));
        }
        for (const book of activeMatch.inventory ?? []) {
          if (book.slot !== null && (isKnowledgeBook(book.itemId) || isDivineBook(book.itemId))) {
            addButton(skills, `使用${items.get(book.itemId)!.name} #${book.id}`,
              () => send({ type: "use-book", itemId: book.id, towerId: tower.id }), locked);
          }
        }
        row.append(skills);
      }
      const targets = arrowTargets.get(tower.id);
      if (targets) {
        const orb = attackOrb(tower)!;
        const enabled = tower.flameArrows ?? orb.defaultAuto;
        addButton(row, (enabled ? "关闭" : "开启") + orb.name, () => send({ type: "toggle-flame-arrows", towerId: tower.id }));
        const select = document.createElement("select");
        select.setAttribute("aria-label", orb.name + "目标");
        select.dataset.choiceKey = `orb/${tower.id}`;
        for (const enemy of targets) select.append(new Option(`${enemy.unitId} #${enemy.id}`, String(enemy.id)));
        row.append(select);
        addButton(row, "手动发射" + orb.name, () => send({ type: "cast-flame-arrow", towerId: tower.id, targetId: Number(select.value) }),
          locked || targets.length === 0);
      }
      if (tower.requiemFollowTimer !== undefined) addButton(row, "停止魂之挽歌", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.freezingFieldId !== undefined) addButton(row, "停止冰冻领域", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.snow) addButton(row, "停止落雪", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.spellWindup !== undefined) addButton(row, "取消施法", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.illuminateCharge) addButton(row, "释放冲击波", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.upheavalId !== undefined) addButton(row, "停止剧变", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.leashToken !== undefined) addButton(row, "停止枷锁", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      if (tower.swordRainToken !== undefined) {
        addButton(row, "停止黑暗剑雨", () => send({ type: "stop-tower-cast", towerId: tower.id }));
      }
      for (const spell of towerSpells.get(tower.templateId) ?? []) {
        const binding = towerLevels.get(tower.templateId)?.bindings.find(entry => entry.skillId === spell.id);
        if (!binding) continue;
        const cast = { type: "cast-tower" as const, towerId: tower.id, skillId: spell.id };
        if (pointTowerSpell(spell.id)) {
          addButton(row, "施放" + binding.name, () => {
            clearPlacement();
            pointSpell = { action: cast, label: binding.name };
          }, locked);
          continue;
        }
        if (spell.effect.kind !== "purge" && spell.effect.kind !== "slow" && spell.effect.kind !== "boulder" && spell.effect.kind !== "bloodlust") {
          addButton(row, "施放" + binding.name, () => send(cast));
          continue;
        }
        const targets = document.createElement("select");
        targets.setAttribute("aria-label", binding.name + "目标");
        targets.dataset.choiceKey = `spell/${tower.id}/${spell.id}`;
        const candidates = spell.effect.kind === "bloodlust" ? bloodlustTargets(activeMatch, tower, spell.effect.range) :
          towerSpellTargets(activeMatch, tower, spell.id);
        for (const candidate of candidates) {
          const name = "templateId" in candidate ? structureName(candidate.templateId) : candidate.unitId;
          targets.append(new Option(`${name} #${candidate.id}`, String(candidate.id)));
        }
        row.append(targets);
        addButton(row, "施放" + binding.name, () => send({ ...cast, targetId: Number(targets.value) }), locked || !targets.options.length);
        if (spell.effect.kind === "slow") addButton(row, tower.autoModes?.nativeSlow === false ? "开启自动减速" : "关闭自动减速",
          () => send({ type: "set-auto-mode", towerId: tower.id, key: "nativeSlow", enabled: tower.autoModes?.nativeSlow === false }), locked);
        if (spell.effect.kind === "bloodlust") addButton(row, tower.autoModes?.nativeBloodlust === false ? "开启自动嗜血" : "关闭自动嗜血",
          () => send({ type: "set-auto-mode", towerId: tower.id, key: "nativeBloodlust", enabled: tower.autoModes?.nativeBloodlust === false }), locked);
      }
      addButton(row, "回收", () => {
        if (hero) {
          const now = performance.now();
          if (recycleConfirmation?.matchId !== activeMatch.matchId ||
            recycleConfirmation.towerId !== tower.id || now - recycleConfirmation.time > 500) {
            recycleConfirmation = { matchId: activeMatch.matchId, towerId: tower.id, time: now };
            el("feedback").textContent = "请在 0.5 秒内再次点击回收。";
            return;
          }
        }
        recycleConfirmation = undefined;
        send({ type: "recycle-tower", towerId: tower.id });
      });
    }
    structures.append(row);
  }
  for (const bear of bears) {
    const row = document.createElement("div");
    row.dataset.bearId = String(bear.id);
    const label = document.createElement("span");
    label.textContent = `熊灵 Lv${Number(bear.templateId.slice(1)) - 254} #${bear.id}`;
    row.append(label);
    for (const ability of bearAbilities(bear)) {
      addButton(row, ability.name, () => send({ type: "cast-tower", towerId: bear.id, skillId: ability.id }), locked);
      if (ability.mana > 0) {
        const enabled = bear.autoModes?.[ability.id] !== false;
        const toggle = addButton(row, enabled ? "关闭自动咆哮" : "开启自动咆哮",
          () => send({ type: "set-auto-mode", towerId: bear.id, key: ability.id, enabled: !enabled }), locked);
        toggle.setAttribute("aria-pressed", String(enabled));
      }
    }
    for (const item of run!.inventory?.filter(entry => entry.towerId === bear.id && entry.slot !== null) ?? []) {
      const label = items.get(item.itemId)!.name;
      if (canMoveItem(item.itemId)) {
        addItemTransfer(row, item.id, label, bear.id);
        addButton(row, `丢下${label}`, () => send({ type: "drop-item", itemId: item.id }), locked);
      }
    }
    structures.append(row);
  }
  for (const [index, wolf] of wolves.entries()) {
    const row = document.createElement("div");
    row.dataset.wolfId = String(wolf.id);
    const label = document.createElement("span");
    const order = wolf.wolfOrder?.type;
    label.textContent = `灵兽 Lv${Number(wolf.templateId.slice(1)) - 102} #${wolf.id} · ${order === "move" ? "移动" : order === "attack" ? "追击" : "待命"}`;
    row.append(label);
    addButton(row, wolfMoveId === wolf.id ? "选取目的地" : "移动灵兽", () => {
      clearPlacement();
      wolfMoveId = wolf.id;
    }, locked);
    const select = document.createElement("select");
    select.setAttribute("aria-label", "灵兽攻击目标");
    select.dataset.choiceKey = `wolf/${wolf.id}`;
    const targets = availableWolfTargets[index];
    for (const enemy of targets) select.append(new Option(`${enemy.unitId} #${enemy.id}`, String(enemy.id)));
    row.append(select);
    addButton(row, "攻击目标", () => {
      wolfMoveId = undefined;
      send({ type: "attack-with-wolf", unitId: wolf.id, targetId: Number(select.value) });
    }, locked || targets.length === 0);
    addButton(row, "停止灵兽", () => {
      wolfMoveId = undefined;
      send({ type: "stop-wolf", unitId: wolf.id });
    }, locked);
    structures.append(row);
  }
  for (const control of document.querySelectorAll<HTMLSelectElement>("select[data-choice-key]")) {
    const value = selections.get(control.dataset.choiceKey!);
    if (value !== undefined && [...control.options].some(option => option.value === value)) control.value = value;
  }
}

const goodsSelect = el<HTMLSelectElement>("ordinary-goods");
const shopGroups = new Map<string, HTMLOptGroupElement>();
for (const entry of ordinaryGoods.values()) {
  if (Object.hasOwn(configuration.cardRolls, entry.id) || prayerBooks.some(book => book.id === entry.id)) continue;
  let group = shopGroups.get(entry.shop);
  if (!group) {
    group = document.createElement("optgroup");
    group.label = entry.shop;
    shopGroups.set(entry.shop, group);
    goodsSelect.append(group);
  }
  const price = [entry.gold && `${entry.gold} 金`, entry.lumber && `${entry.lumber} 木`].filter(Boolean).join("、");
  group.append(new Option(`${entry.name} · ${price}`, entry.id));
}
el("buy-ordinary").onclick = () => send({ type: "buy-item", itemId: goodsSelect.value });

const select = el<HTMLSelectElement>("qualification");
for (const chain of qualificationChains.values()) {
  select.add(new Option(`${chain.id} · ${cardName(chain.card)}`, chain.id));
}
el("exchange").onclick = () => send({ type: "exchange", qualification: select.value });

let draw: Awaited<ReturnType<typeof createM2Scene>> | undefined;
let showingContextRecovery = false;
function clearPlacement() {
  scoutWard = undefined;
  pointSpell = undefined;
  wolfMoveId = undefined;
  artilleryTowerId = undefined;
  build = undefined;
}
function cancelPlacement() {
  const choosingPoint = wolfMoveId !== undefined || scoutWard !== undefined || pointSpell !== undefined || artilleryTowerId !== undefined;
  clearPlacement();
  el("feedback").textContent = choosingPoint ? "已取消选择目的地。" : "已取消选塔。";
}
el("cancel-placement").onclick = cancelPlacement;
const orbitControl = el<HTMLButtonElement>("orbit-view");
orbitControl.onclick = () => {
  const active = orbitControl.getAttribute("aria-pressed") !== "true";
  orbitControl.setAttribute("aria-pressed", String(active));
  draw?.setOrbit(active);
};
el("reset-view").onclick = () => {
  orbitControl.setAttribute("aria-pressed", "false");
  draw?.setOrbit(false);
  draw?.resetView();
};
el("view-oblique").onclick = () => draw?.setView("oblique");
el("view-top").onclick = () => draw?.setView("top");
el("rotate-left").onclick = () => draw?.rotateView(-1);
el("rotate-right").onclick = () => draw?.rotateView(1);
el("zoom-in").onclick = () => draw?.zoomView(1.2);
el("zoom-out").onclick = () => draw?.zoomView(1 / 1.2);
setCommandIcon(el("pause"), "pause", "暂停");
setCommandIcon(el("view-oblique"), "oblique", "斜俯视");
setCommandIcon(el("view-top"), "overhead", "俯视");
setCommandIcon(el("rotate-left"), "rotate-left", "镜头向左旋转 45 度");
setCommandIcon(el("rotate-right"), "rotate-right", "镜头向右旋转 45 度");
setCommandIcon(el("zoom-in"), "zoom-in", "拉近镜头");
setCommandIcon(el("zoom-out"), "zoom-out", "拉远镜头");
setCommandIcon(el("reset-view"), "recenter", "复位视角");
setCommandIcon(el("cancel-placement"), "close", "取消放置");
setCommandIcon(el("cancel-save-wait"), "close", "取消等待");
setCommandIcon(el("retry-save"), "retry", "重试存档");
const difficulty = document.createElement("dialog");
difficulty.id = "difficulty";
difficulty.className = "command-group-dialog";
difficulty.setAttribute("aria-labelledby", "difficulty-title");
const difficultyTitle = document.createElement("h2");
difficultyTitle.id = "difficulty-title";
difficultyTitle.textContent = "选择难度";
const nextMode = document.createElement("select");
nextMode.setAttribute("aria-label", "难度");
nextMode.add(new Option("请选择难度", ""));
nextMode.options[0].disabled = true;
for (const [id,name] of Object.entries(gameModes)) {const option=document.createElement("option");option.value=id;option.textContent=name;nextMode.append(option);}

const nextLevelLabel=document.createElement("label");nextLevelLabel.textContent=" 层级 ";
const nextLevel=document.createElement("input");nextLevel.type="number";nextLevel.min="0";nextLevel.max="80";nextLevel.value="1";nextLevel.style.width="5em";nextLevelLabel.append(nextLevel);
const nextContinuationLabel=document.createElement("label");nextContinuationLabel.textContent=" 肉山之后 ";
const nextContinuation=document.createElement("select");
for (const [id,name] of [["endless","无尽"],["abyss","深渊"]]) {const option=document.createElement("option");option.value=id;option.textContent=name;nextContinuation.append(option);}
nextContinuationLabel.append(nextContinuation);
const extremeBenefit = document.createElement("span");
extremeBenefit.textContent = `永久碎片：力量、敏捷、智力各 ${extremeAttributeFragments}`;
const startMatch = document.createElement("button");
startMatch.textContent = "开始游戏";
const cancelMatch = document.createElement("button");
cancelMatch.textContent = "取消";
cancelMatch.onclick = () => difficulty.close();
difficulty.append(difficultyTitle, nextMode, nextLevelLabel, nextContinuationLabel, extremeBenefit, startMatch, cancelMatch);
document.body.append(difficulty);

function chooseDifficulty(growth: Progression, firstGame: boolean) {
  nextMode.value = "";
  nextLevel.value = "1";
  nextContinuation.value = "endless";
  cancelMatch.hidden = firstGame;
  difficulty.returnValue = "";
  difficulty.oncancel = event => {
    if (firstGame) event.preventDefault();
  };
  nextMode.onchange = () => updateModeControls(growth);
  startMatch.onclick = () => {
    updateModeControls(growth);
    difficulty.close("start");
  };
  updateModeControls(growth);
  return new Promise<boolean>(resolve => {
    difficulty.onclose = () => resolve(difficulty.returnValue === "start");
    difficulty.showModal();
  });
}

function updateModeControls(growth: Progression) {
  const extremeLevel = Math.min(80, growth.extremeCleared + 1);
  startMatch.disabled = !nextMode.value;
  const eliteOption=nextMode.querySelector<HTMLOptionElement>('option[value="elite"]')!;
  eliteOption.disabled = extremeLevel < 50;
  eliteOption.textContent=extremeLevel < 50 ? "精锐（需要极限50）" : "精锐";
  if (nextMode.value === "elite" && extremeLevel < 50) nextMode.value = "extreme";
  nextLevelLabel.hidden=nextMode.value!=="extreme" && nextMode.value!=="elite";
  extremeBenefit.hidden = nextMode.value !== "extreme";
  nextLevel.min=nextMode.value==="elite"?"1":String(extremeLevel);
  nextLevel.max=nextMode.value==="elite"?String(Math.min(9,growth.eliteCleared+1)):String(extremeLevel);
  nextLevel.disabled=nextMode.value==="extreme";
  nextLevel.value=String(Math.max(Number(nextLevel.min),Math.min(Number(nextLevel.max),Number(nextLevel.value))));
  nextContinuationLabel.hidden=nextMode.value!=="nightmare";
}
function selectedMode(): ModeSelection {
  const mode=nextMode.value as GameMode;
  return {mode,level:mode==="extreme" || mode==="elite"?Number(nextLevel.value):1,
    continuation:mode==="hard" || mode==="fast"?"endless":mode==="hell"?"abyss":mode==="nightmare"?nextContinuation.value as "endless"|"abyss":"finish"};
}
const music = new Audio();
music.preload = "none";
music.loop = true;
music.volume = .3;
music.src = battleMusicUrl;
const musicControl = el<HTMLButtonElement>("battle-music");
let musicEnabled = false;
let musicCue = "";
function syncBattleMusic() {
  if (!musicEnabled) { music.pause(); return; }
  const abyss = run?.abyss;
  let track: 0 | 1 | 2 = 1;
  let cycle = 0;
  if (abyss?.musicStartedUs !== undefined) {
    track = abyss.phase === "preparing" ? 1 : abyss.phase === "intermission" ? 0 : 2;
    if (run!.phase !== "running") track = 0;
    const elapsedUs = run!.queue.nowUs - abyss.musicStartedUs;
    const periodUs = (abyss.phase === "preparing" ? 160 : 120) * 1e6;
    cycle = Math.floor(elapsedUs / periodUs);
    if (elapsedUs % periodUs < 2e6) track = 0;
  }
  const cue = `${run?.matchId}:${abyss?.musicStartedUs}:${track}:${cycle}`;
  if (cue === musicCue) return;
  musicCue = cue;
  music.pause();
  if (track === 0) return;
  music.src = track === 2 ? abyssBattleMusicUrl : battleMusicUrl;
  void music.play().catch(() => {
    if (music.error) musicControl.textContent = "背景音乐加载失败，点按重试";
  });
}
musicControl.onclick = () => {
  if (music.error) { musicEnabled = true; music.load(); }
  else musicEnabled = !musicEnabled;
  musicControl.textContent = musicEnabled ? "静音背景音乐" : "开启背景音乐";
  musicControl.setAttribute("aria-pressed", String(musicEnabled));
  musicCue = "";
  syncBattleMusic();
};
const commandUI = createCommandUI({ match: () => compatibleMap() && (!(hosting || invite) || startupComplete) ? run : undefined, scene: () => draw, send, writable, placeCard,
  refreshManagement: showControls, cancel: clearPlacement, placing: () => !!build || !!pointSpell || !!scoutWard || wolfMoveId !== undefined || artilleryTowerId !== undefined });
const failureDialog = document.createElement("dialog");
failureDialog.className = "failure-dialog";
failureDialog.setAttribute("aria-labelledby", "failure-title");
failureDialog.setAttribute("aria-describedby", "failure-details");
failureDialog.innerHTML = '<p class="failure-kicker">本局结束</p><h2 id="failure-title">防线失守</h2><p id="failure-details"></p><div class="failure-actions"><button type="button" id="failure-restart" disabled>重新挑战</button><button type="button" id="failure-inspect">查看战场</button></div>';
document.body.append(failureDialog);
const failureDetails = document.createElement("button");
failureDetails.textContent = "失败详情";
failureDetails.hidden = true;
el("restart").after(failureDetails);
failureDetails.onclick = () => failureDialog.showModal();
const failureRestart = failureDialog.querySelector<HTMLButtonElement>("#failure-restart")!;
failureRestart.onclick = () => el<HTMLButtonElement>("restart").click();
failureDialog.querySelector<HTMLButtonElement>("#failure-inspect")!.onclick = () => failureDialog.close();
let failureMatch: string | undefined;
function showFailure(state: Match) {
  failureDetails.hidden = state.phase !== "failed";
  if (state.phase !== "failed") {
    if (failureDialog.open) failureDialog.close();
    failureMatch = undefined;
    return;
  }
  if (failureMatch === state.matchId) return;
  failureMatch = state.matchId;
  for (const dialog of document.querySelectorAll<HTMLDialogElement>("dialog[open]")) if (dialog !== failureDialog) dialog.close();
  const stage = state.battleStage === "endless" ? `无尽第 ${state.endlessWave} 波` :
    state.abyss ? `深渊第 ${state.abyss.round} 关` : `第 ${state.wave} 波`;
  failureDialog.querySelector("#failure-details")!.textContent =
    `${stage} · 圈内 ${state.result?.points ?? containmentPoints(state)} / ${containmentLimit(state)} 容怪点\n` +
    `怪物数量超过容纳上限。\n本局击杀 ${state.kills ?? 0} · 结算积分 +${state.killScore ?? 0}`;
  failureDialog.showModal();
}
function loadScene() {
  return createM2Scene(el<HTMLCanvasElement>("field"), point => {
  if (artilleryTowerId !== undefined && writable()) {
    const towerId = artilleryTowerId;
    artilleryTowerId = undefined;
    send({ type: "attack-ground", towerId, point });
    return;
  }
  if (pointSpell && writable()) {
    const { action } = pointSpell;
    pointSpell = undefined;
    send({ ...action, point });
    return;
  }
  if (scoutWard && writable()) {
    const { mode, itemId, towerId } = scoutWard;
    send({ type: mode === "scout" ? "place-scout-ward" : "cast-equipment", itemId, towerId, point });
    scoutWard = undefined;
    return;
  }
  if (wolfMoveId !== undefined && writable()) {
    const unitId = wolfMoveId;
    wolfMoveId = undefined;
    send({ type: "move-wolf", unitId, point });
    return;
  }
  if (!build || !run || !writable()) return;
  if (pendingBuild) {
    el("feedback").textContent = run.clock.paused ? "已暂停，点击「继续」执行建造。" : "工人正在执行建造指令，请稍候。";
    return;
  }
  const result = inspectBuildPlacement(run, { ...build.action, point });
  if (!result.ok) { el("feedback").textContent = rejection[result.reason] + "，请重新选位置。"; return; }
  const commandId = send({ ...build.action, point });
  if (commandId) pendingBuild = { commandId, key: build.key };
}, message => {
  const approach = run?.approach?.command.action.type;
  const workerStatus = approach === "pick-up-card" ? "工人正在前往拾取塔卡。" :
    approach === "pick-up-item" ? "工人正在前往拾取物品。" :
    approach === "transfer-item" ? "工人正在前往交接物品。" :
    approach ? "工人正在前往建造位置，到达后开始施工。" : undefined;
  const status = !compatibleMap() && run ? "旧地图存档已保留，请点击重开进入新地图。" :
    workerStatus ?? message;
  if (el("placement-status").textContent !== status) el("placement-status").textContent = status;
}, view => {
  el("view-oblique").setAttribute("aria-pressed", String(view.preset === "oblique"));
  el("view-top").setAttribute("aria-pressed", String(view.preset === "top"));
  const label = { oblique: "斜俯视", top: "俯视", custom: "自由视角" }[view.preset];
  el("camera-status").textContent = `${label} · 朝向 ${view.yaw}° · ${Math.round(view.zoom * 100)}%`;
}, compatibleMap() ? run : undefined).then(render => {
  draw = render;
  document.querySelectorAll<HTMLButtonElement>(".camera-panel button").forEach(button => { button.disabled = false; });
});
}

function tickClock() {
  const now = performance.now();
  if (run && (writer || hosting && online) && !busy && compatibleMap()) {
    if (simulation?.held) creditTime(run, now - previousTime);
    else if (simulation && !simulation.hold) {
      if (!run.clock.paused && now - previousTime >= 2_000) recoveryStartedMs = now;
      const busyScene = run.clock.speed === 4 && run.enemies.length + run.structures.length + (run.summons?.length ?? 0) >= 100;
      const capture = !simulation.waitingForView && (!busyScene || now - simulation.lastViewMs >= 28);
      if (capture) {
        simulation.waitingForView = true;
        simulation.lastViewMs = now;
      }
      const probe = framePerformanceProbe();
      const actions = probe?.continuation?.actions;
      const continuation = actions !== simulation.continuation ? actions : undefined;
      simulation.continuation = actions;
      sendSimulation({ type: "observe", realMs: now, capture, measure: !!probe, continuation });
    }
  }
  previousTime = now;
}

function createMatch(initialProfile = profile) {
  const value = new URLSearchParams(location.search).get("seed");
  const requested = value === null || !/^\d+$/.test(value) ? NaN : Number(value);
  const seed = requested >= 0 && requested <= 0xffffffff ? requested : crypto.getRandomValues(new Uint32Array(1))[0];
  const match = newMatch(crypto.randomUUID(), seed, initialProfile.seasons ?? emptySeasons(),selectedMode(),initialProfile.progression ?? newProgression());
  match.weeklyHero = weeklyHero(Date.now());
  match.startingScore = initialProfile.score;
  match.activityScore = initialProfile.activityScore ?? 0;
  match.fragments = initialProfile.fragments ?? 0;
  if (initialProfile.appearance) match.appearance = { ...initialProfile.appearance };
  const starter = match.inventory!.find(item => item.itemId === "i004")!;
  enqueue(match, { id: `${match.matchId}:starter`, matchId: match.matchId,
    action: { type: "use-item", itemId: starter.id } });
  match.clock.targetUs++;
  while (drain(match, 1000) === "pending") {}
  return match;
}

function restore(checkpoint: Saved | undefined) {
  if (!checkpoint) return;
  head = { revision: checkpoint.revision, activeMatchId: checkpoint.activeMatchId };
  if (run?.matchId !== checkpoint.run.matchId) {
    pendingCommand = undefined;
    pendingWorkerFeedback = undefined;
    performanceStops.clear();
    rejectedStops.length = 0;
    pendingTransaction = undefined;
    saveRequested = false;
    restartRequested = false;
    pendingBuild = undefined;
    pointSpell = undefined;
    scoutWard = undefined;
    artilleryTowerId = undefined;
  }
  run = checkpoint.run;
  profile = { ...checkpoint.profile, score: checkpoint.profile.score - matchScore(run) };
  run.startingScore ??= profile.score;
  run.seasons ??= structuredClone(profile.seasons ?? emptySeasons());
  if (compatibleMap()) restoreHeroState(run, false);
}

function matchScore(match: Match) {
  return (match.seasonScore ?? 0) + (match.eventScore ?? 0) + (match.killScore ?? 0) - (match.spentScore ?? 0);
}

function checkpointProfile(match: Match): Profile {
  return { ...profile, progression: match.progression ?? profile.progression, seasons: match.seasons, appearance: match.appearance, score: profile.score + matchScore(match),
    activityScore: match.activityScore ?? 0, fragments: match.fragments ?? 0,
    enabledSkins: [...new Set([...(profile.enabledSkins ?? []), firelordSkin.unlock])] };
}

let queuedSave = false;
let saveRequested = false;
function save() {
  if (framePerformanceProbe()?.autosave === false) return;
  if (!writer || !run || !compatibleMap()) return;
  saveRequested = true;
  if (queuedSave || eventInProgress(run)) return;
  queuedSave = true;
  jobs = jobs.then(async () => {
    queuedSave = false;
    if (!writer || !run || busy || !compatibleMap() || eventInProgress(run)) return;
    saveRequested = false;
    lastSave = performance.now();
    head = await writer.commit(head, checkpointProfile(run), run);
    el("save").textContent = `已保存 · 修订 ${head.revision}`;
  }).catch(handleStorageError);
}

function handleStorageError(error: unknown) {
  el("save").textContent = error instanceof Error ? error.message : "存档失败，稍后可重试。";
  if (error instanceof StaleM3Checkpoint) releaseWriter?.();
}

el("pause").onclick = () => {
  if (invite) return;
  if (!writable() || !run) return;
  tickClock();
  if (simulation && !simulation.held) {
    sendSimulation({ type: "clock", realMs: previousTime, key: "paused" });
  } else {
    run.clock.paused = !run.clock.paused;
    save();
  }
};
el("speed").onclick = () => {
  if (invite) return;
  if (!writable() || !run) return;
  tickClock();
  if (simulation && !simulation.held) {
    sendSimulation({ type: "clock", realMs: previousTime, key: "speed" });
  } else {
    run.clock.speed = run.clock.speed === 1 ? 4 : 1;
    save();
  }
};
let restartRequested = false;
el("restart").onclick = async () => {
  if (!writer || !head || busy || restartRequested || simulation?.hold || (run?.phase === "running" && !confirm("重新开局会替换当前对局。确定重开？"))) return;
  if (!await chooseDifficulty(run?.progression ?? profile.progression ?? newProgression(), false)) return;
  restartRequested = true;
  tickClock();
  if (simulation && !simulation.held) holdSimulation("restart");
  else restart();
};

function restart() {
  restartRequested = false;
  tickClock();
  busy = true;
  void jobs.then(async () => {
    if (!writer || !head || !run) return;
    const latestProfile = checkpointProfile(run);
    const fresh = createMatch(latestProfile);
    head = await writer.restart(head, latestProfile, fresh);
    profile = latestProfile;
    run = fresh;
    saveRequested = false;
    build = undefined;
    wolfMoveId = undefined;
    pointSpell = undefined;
    scoutWard = undefined;
    artilleryTowerId = undefined;
    pendingCommand = undefined;
    pendingWorkerFeedback = undefined;
    performanceStops.clear();
    rejectedStops.length = 0;
    pendingTransaction = undefined;
    pendingBuild = undefined;
    recycleConfirmation = undefined;
    el("feedback").textContent = "已重开。";
    el("save").textContent = `已保存 · 修订 ${head.revision}`;
  }).catch(handleStorageError).finally(() => {
    previousTime = performance.now();
    busy = false;
    startSimulation();
  });
}

const cancelSaveWait = el<HTMLButtonElement>("cancel-save-wait");
const retrySave = el<HTMLButtonElement>("retry-save");
el("loading-cancel").onclick = () => cancelSaveWait.click();

async function openProfile() {
  const wait = new AbortController();
  retrySave.hidden = true;
  cancelSaveWait.onclick = () => wait.abort();
  const abortOnPageHide = () => wait.abort();
  window.addEventListener("pagehide", abortOnPageHide, { once: true });
  try {
    const snapshot = await store.read();
    restore(snapshot);
    cancelSaveWait.hidden = false;
    el("loading-cancel").hidden = false;
    loadingStage("正在等待档案写入权限");
    el("loading-detail").textContent = "如果其他标签页正在运行游戏，请先关闭它。";
    el("save").textContent = "正在等待档案写入权限。";
    await store.withWriter(async session => {
      restore(session.checkpoint);
      if (!session.checkpoint) {
        const created = await withM2Archive(validProfile, async (archived, source) => {
          const inherited: Profile = archived ?? { claims: [], ...startSeasons() };
          const initial: Profile = {
            ...inherited,
            seasons: inherited.seasons ?? emptySeasons(),
            activityScore: inherited.activityScore ?? 0,
            fragments: inherited.fragments ?? 0,
            openGiftNum: inherited.openGiftNum ?? 0,
          };
          loadingScreen.setAttribute("aria-busy", "false");
          const dismiss = () => difficulty.close();
          wait.signal.addEventListener("abort", dismiss, { once: true });
          await chooseDifficulty(initial.progression ?? newProgression(), true);
          wait.signal.removeEventListener("abort", dismiss);
          wait.signal.throwIfAborted();
          const fresh = createMatch(initial);
          const committed = await session.commit(undefined, initial, fresh, source);
          return { initial, fresh, committed };
        }, () => {
          el("save").textContent = "请关闭旧版游戏标签页后重试。";
        }, wait.signal);
        profile = created.initial;
        run = created.fresh;
        head = created.committed;
      }
      cancelSaveWait.hidden = true;
      el("loading-cancel").hidden = true;
      el("save").textContent = "正在加载当前战场。";
      try {
        loadingStage("正在加载战场和战斗程序");
        await Promise.all([draw ? undefined : loadScene(), prepareSimulation()]);
        loadingStage("正在准备对局");
        if (run && compatibleMap()) await draw!.preloadMatch(run);
      } catch (error) {
        loadingError("战场资源加载失败", error);
        el("save").textContent = "战场未载入，对局尚未开始。";
        return;
      }
      if (wait.signal.aborted) return;
      el("field").dataset.ready = "true";
      writer = session;
      previousTime = performance.now();
      startSimulation();
      startupComplete = true;
      window.clearTimeout(slowStartup);
      loadingScreen.hidden = true;
      loadingScreen.setAttribute("aria-busy", "false");
      el("save").textContent = `已载入 · 修订 ${head!.revision}`;
      await new Promise<void>(resolve => {
        releaseWriter = () => {
          window.removeEventListener("pagehide", releaseWriter!);
          writer = undefined;
          simulation?.worker.terminate();
          simulation = undefined;
          releaseWriter = undefined;
          resolve();
        };
        window.addEventListener("pagehide", releaseWriter, { once: true });
      });
    }, wait.signal);
  } catch (error) {
    if (wait.signal.aborted) {
      el("save").textContent = "已取消等待。";
      loadingError("已取消等待", "重新加载可再次进入游戏。");
    } else {
      handleStorageError(error);
      loadingError("档案读取失败", el("save").textContent);
    }
    retrySave.hidden = false;
  } finally {
    cancelSaveWait.hidden = true;
    el("loading-cancel").hidden = true;
    window.removeEventListener("pagehide", abortOnPageHide);
  }
}
retrySave.onclick = () => void openProfile();
const multiplayer = document.createElement("button");
multiplayer.id = "multiplayer";
multiplayer.textContent = hosting || invite ? "退出房间" : "双人合作";
multiplayer.onclick = () => {
  if (room) {
    if (confirm(hosting ? "退出将结束双方的对局，确定退出？" : "确定退出房间？")) room.leave();
    return;
  }
  location.hash = "host";
  location.reload();
};
document.querySelector(".command-tools")!.insertBefore(multiplayer, el("mobile-menu"));
if (!hosting && !invite) {
  const createRoom = document.createElement("button");
  createRoom.textContent = "创建双人房间";
  createRoom.onclick = () => multiplayer.click();
  cancelMatch.before(createRoom);
  void openProfile();
} else {
  void startRoom().catch(error => loadingError("联机加载失败", error));
}

async function startRoom() {
  clearTimeout(slowStartup);
  loadingStage("双人合作");
  el("loading-detail").textContent = "本局独立进行，保留单人存档。";
  const { openRoom } = await import("./m2-room.ts");
  const code = invite ?? crypto.randomUUID().replaceAll("-", "").slice(0, 24);
  if (hosting) {
    if (!await chooseDifficulty(newProgression(), false)) {
      location.replace(location.pathname + location.search);
      location.reload();
      return;
    }
    const host = createMatch({claims: [], ...startSeasons()});
    pairPlayers(host, createMatch({claims: [], ...startSeasons()}));
    run = host;
    await Promise.all([loadScene(), prepareSimulation()]);
    await draw!.preloadMatch(host);
  }
  async function loadGuest(state: Match) {
    await loadScene();
    await draw!.preloadMatch(state);
    room!.loaded();
  }
  room = openRoom(code, run, state => {
    const first = !run;
    pendingWorkerFeedback ??= run?.approach?.command.id;
    run = state;
    if (first) void loadGuest(state).catch(error => loadingError("战场加载失败", error));
    else showCompleted(state);
  }, command => {
    if (!validPlayerCommand(command) || command.matchId !== run!.matchId) return;
    tickClock();
    sendSimulation({type:"command", realMs:previousTime, command:{...command, seat:1}});
  }, connected => {
    if (online && !connected && hosting) {
      const realMs = performance.now();
      sendSimulation({ type:"clock", realMs, key:"paused", paused:true });
      sendSimulation({ type:"observe", realMs, capture:true, measure:false });
    }
    online = connected;
    if (!online) return;
    if (hosting && !startupComplete) startSimulation();
    else if (hosting && run?.clock.paused) el("feedback").textContent = "队友已重连，点击继续。";
    startupComplete = true;
    previousTime = performance.now();
    loadingScreen.hidden = true;
    el("field").dataset.ready = "true";
    el("field").dataset.coop = hosting ? "host" : "guest";
    el("save").textContent = hosting ? "双人合作 · 房主" : "双人合作 · 队友";
  });
}

window.addEventListener("pageshow", event => {
  if (event.persisted) location.reload();
});

let animationFrame: number | undefined;

function scheduleFrame() {
  if (animationFrame !== undefined) cancelAnimationFrame(animationFrame);
  animationFrame = undefined;
  if (!document.hidden) animationFrame = requestAnimationFrame(frame);
}

function pauseInBackground() {
  backgroundPauseRequested = true;
  const now = performance.now();
  if (run && (writer || hosting && online) && compatibleMap()) {
    if (simulation && !simulation.held) {
      sendSimulation({ type: "clock", realMs: now, key: "paused", paused: true });
      sendSimulation({ type: "observe", realMs: now, capture: true, measure: false });
    } else {
      run.clock.paused = true;
      save();
    }
  }
  previousTime = now;
  scheduleFrame();
}

function advanceTransaction(current: Match, transaction: NonNullable<typeof pendingTransaction>) {
  if (!transaction.draft) {
    const draft = structuredClone(current);
    draft.clock.targetUs = transaction.dueUs - 1;
    enqueue(draft, { id: transaction.id, matchId: draft.matchId, action: transaction.action });
    transaction.draft = draft;
  }
  const draft = transaction.draft;
  draft.clock = { ...current.clock, targetUs: transaction.dueUs };
  const deadline = performance.now() + 6;
  const result = drain(draft, 32_000, () => performance.now() >= deadline ||
    !eventInProgress(draft) && Object.hasOwn(draft.commandResults, transaction.id));
  if (eventInProgress(draft) || result === "pending" && !Object.hasOwn(draft.commandResults, transaction.id)) return;
  const outcome = draft.commandResults[transaction.id];
  if (draft.phase === "running") draft.clock.targetUs = current.clock.targetUs;
  pendingTransaction = undefined;
  if (outcome?.ok === false) {
    run = draft;
    el("feedback").textContent = rejection[outcome.reason];
    startSimulation();
    return;
  }
  busy = true;
  const session = writer!;
  jobs = jobs.then(async () => {
    head = await session.commit(head, checkpointProfile(draft), draft);
    run = draft;
    lastSave = performance.now();
    el("save").textContent = `已保存 · 修订 ${head.revision}`;
    const reward = outcome?.eventReward;
    if (reward) {
      el("feedback").textContent = `获得 ${reward.amount} ${reward.currency === "score" ? "积分" : "碎片"}`;
    } else if (outcome) {
      const droppedOpeningCard = transaction.action.type === "choose-opening" &&
        draft.cards.some(card => card.id === outcome.createdId && card.slot === null);
      el("feedback").textContent = droppedOpeningCard ? "工人背包已满，塔卡掉在工人脚边。" : "操作已执行。";
    }
  }).catch(error => {
    el("feedback").textContent = "存档失败，请重新操作。";
    handleStorageError(error);
  }).finally(() => {
    previousTime = performance.now();
    busy = false;
    startSimulation();
  });
}

type FramePerformance = {
  phase: Match["phase"];
  atUs: number;
  backlogUs: number;
  queuedEvents: number;
  entities: number;
  drainMs: number;
  renderMs: number;
  controlMs: number;
  commandUiMs: number;
  frameMs: number;
  presentedAt?: number;
  overBudgetSlices?: OverBudgetSlice[];
  queuedStops?: { id: string; scheduledUs: number; ok?: boolean }[];
  rejectedStops?: { id: string; atUs: number; terminal: boolean }[];
  recordedOutcomes?: Record<string, Match["commandResults"][string]>;
};

type PerformanceContinuation = {
  actions: { id: string; atUs: number; action: Action }[];
  next: number;
};

const performanceStops = new Map<string, number>();
const rejectedStops: NonNullable<FramePerformance["rejectedStops"]> = [];

function framePerformanceProbe() {
  return (globalThis as typeof globalThis & {
    __td3FramePerformance?: ((sample: FramePerformance) => void) & { autosave?: boolean; continuation?: PerformanceContinuation };
  }).__td3FramePerformance;
}

function showCompleted(state: Match) {
  const results = state.commandResults;
  const completed = [...new Set([pendingWorkerFeedback, pendingBuild?.commandId, pendingCommand])].filter(
    (id): id is string => id !== undefined && Object.hasOwn(results, id));
  if (completed.length) {
    const outcomes = completed.map(id => results[id]);
    el("feedback").textContent = outcomes.map(outcome => {
      if (!outcome.ok) return rejection[outcome.reason];
      if (outcome.saleGold !== undefined) return `出售获得 ${outcome.saleGold} 金币`;
      if (outcome.weightMultiplier) {
        weightEffectView.update(undefined, performance.now());
        weightEffect = outcome.weightMultiplier > 1 ? { id: `buy-weight-x${outcome.weightMultiplier}` } : undefined;
        return outcome.weightMultiplier > 1 ? `权重已提升（${outcome.weightMultiplier}倍）` : "权重已提升。";
      }
      const result = outcome.divineBook;
      if (result === "ineligible") return "目标的神能形态不符合条件，道具已返还。";
      if (result === "max-stars") return "神能已达十星，道具已返还。";
      if (result === "failed") return "神能升星失败，已消耗充能。";
      return result ? `神能 ${result.id} · ${result.stars} 星` : "操作已执行。";
    }).join(" ");
    if (pendingBuild && completed.includes(pendingBuild.commandId)) {
      if (state.commandResults[pendingBuild.commandId].ok && pendingBuild.key === build?.key) build = undefined;
      pendingBuild = undefined;
    }
    if (pendingCommand && completed.includes(pendingCommand)) pendingCommand = undefined;
    if (pendingWorkerFeedback && completed.includes(pendingWorkerFeedback)) pendingWorkerFeedback = undefined;
  }
}

function frame() {
  if (document.hidden) { scheduleFrame(); return; }
  const performanceFlag = framePerformanceProbe();
  const frameStarted = performanceFlag ? performance.now() : 0;
  tickClock();
  syncBattleMusic();
  const effectTime = performance.now();
  weightEffectView.update(weightEffect?.id, effectTime);
  if (weightEffect && weightEffectContainer.dataset.portraitStatus === "animated") {
    weightEffect.startedMs ??= effectTime;
    if (effectTime - weightEffect.startedMs >= 1000) weightEffect = undefined;
  }
  if (writer && run && !busy && compatibleMap()) {
    if (simulation?.held && pendingTransaction && pendingTransaction.dueUs <= run.clock.targetUs) {
      advanceTransaction(run, pendingTransaction);
    } else if (!simulation?.hold && run.phase === "running" &&
        performance.now() - lastSave >= configuration.persistence.autosaveRealSeconds * 1000) save();
  }
  const drainMs = workerDrainMs;
  workerDrainMs = 0;
  const recordedOutcomes = replayOutcomes;
  replayOutcomes = undefined;
  const queuedStops: FramePerformance["queuedStops"] = [];
  if (performanceFlag && run) {
    for (const [id, scheduledUs] of performanceStops) {
      const ok = run.commandResults[id]?.ok;
      queuedStops.push({ id, scheduledUs, ok });
      if (ok !== undefined || run.phase !== "running") performanceStops.delete(id);
    }
  }
  if (run) {
    if (startupComplete) showFailure(run);
    const seconds = Math.floor(run.queue.nowUs / 1_000_000);
    const timer = `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
    const result = run.phase === "failed" ? " · 容怪超限" : run.result?.reason === "boss-killed" ? " · 已击杀肉山" :
      run.phase === "won" ? " · 超时结算" : recoveryStartedMs === undefined ? "" : " · 正在补算";
    showText(el("gold-count"), `${run.gold} 金`);
    showText(el("wood-count"), `${run.lumber} 木`);
    showText(el("population-count"), `人口 ${run.population}/${run.populationLimit}`);
    showText(el("score-count"), `积分 ${spendableScore(run)}${run.killScore ? `（结算 +${run.killScore}）` : ""}`);
    el("wave").title = run.partner ? gameModes[run.mode!.mode] + " · 双人合作" : run.rulesMode === "team-one" ? `${gameModes[run.mode?.mode ?? "normal"]} · 团队模式 · 1 名玩家 · 容怪上限 70` : `${gameModes[run.mode?.mode ?? "normal"]} · 个人模式 · 容怪上限 100`;
    showText(el("event-balance"), `${run.activityScore ?? 0} 活动积分 · ${run.fragments ?? 0} 碎片`);
    showText(el("wave"), run.partner && !run.partner.openingCard && run.openingCard ? "等待队友选择英雄" : run.wave === 0
      ? `${timer} · 首波将在 ${Math.max(0, Math.ceil((modeWave(0,run.mode).startUs - run.queue.nowUs) / 1_000_000))} 秒后出怪`
      : `${timer} · ${run.abyss?`深渊第 ${run.abyss.round} 关${run.abyss.round===4?` · 巨龙 ${run.abyss.dragonLayer} 层`:""} · ${run.abyss.phase==="preparing"?"选择出战英雄":"剩余"} ${Math.max(0,Math.ceil((run.abyss.deadlineUs-run.queue.nowUs)/1e6))} 秒`:run.battleStage==="endless"?`无尽第 ${run.endlessWave} 波`:`第 ${run.wave}/55 波`} · 容怪 ${containmentPoints(run)}/${containmentLimit(run)} · 击杀 ${run.kills ?? 0}${result}`);
    const latestHit = run.recentHits?.at(-1);
    const hitStatus = el("last-hit");
    hitStatus.hidden = latestHit === undefined;
    if (latestHit) {
      const source = [...run.structures, ...(run.summons ?? [])].find(tower => tower.id === latestHit.casterId);
      showText(hitStatus, `${source ? structureName(source.templateId) : latestHit.sourceTemplate ?? "己方塔"} 命中 · ${Math.round(latestHit.amount * 10) / 10} 伤害`);
    }
    const boss = run.enemies.find(enemy => enemy.unitId === "mBOS");
    showText(el("boss"), boss && run.bossDeadlineUs !== null
      ? `肉山 ${Math.ceil(boss.hp).toLocaleString("zh-CN")} 生命 · 剩余 ${Math.ceil((run.bossDeadlineUs - run.queue.nowUs) / 1_000_000)} 秒` : "");
    const benefit = run.lastWorkerBenefit;
    const label = el("worker-benefit-result");
    showText(label, benefit && run.queue.nowUs - benefit.atUs < 8_000_000 ?
      `${benefit.source === "J006" ? "自动发放福利" : "领取福利"} · +${benefit.amount} 金` : "");
    const pauseButton = el("pause");
    const pauseLabel = run.clock.paused ? "继续" : "暂停";
    if (pauseButton.textContent !== pauseLabel) {
      showText(pauseButton, pauseLabel);
      setCommandIcon(pauseButton, run.clock.paused ? "play" : "pause", pauseLabel);
    }
    showText(el("speed"), `${run.clock.speed}×`);
  }
  const selectedBuild = build?.action;
  if (selectedBuild?.type === "build-card" &&
      !run?.cards.some(card => card.id === selectedBuild.cardId && card.slot !== null)) build = undefined;
  if (pointSpell && !run?.structures.some(tower => {
    const action = pointSpell!.action;
    return tower.id === action.towerId && !tower.pending && (action.type === "cast-hero" ? tower.hero?.ranks[action.skillId] :
      towerSpells.get(tower.templateId)?.some(spell => spell.id === action.skillId));
  })) pointSpell = undefined;
  if (scoutWard && (!run?.inventory?.some(item => item.id === scoutWard?.itemId && item.towerId === scoutWard?.towerId && item.slot !== null) ||
    !run.structures.some(tower => tower.id === scoutWard?.towerId && !tower.pending))) scoutWard = undefined;
  const graphicsUnavailable = Boolean(el("field").dataset.contextStatus && el("field").dataset.contextStatus !== "ready");
  if ((!graphicsUnavailable && !writable()) || !run?.summons?.some(unit => unit.id === wolfMoveId && (unit.summon?.independent || unit.summon?.mobile))) wolfMoveId = undefined;
  if ((!graphicsUnavailable && !writable()) || !run?.structures.some(tower => tower.id === artilleryTowerId && !tower.pending)) artilleryTowerId = undefined;
  const controlStarted = performanceFlag ? performance.now() : 0;
  const locked = !writable();
  el<HTMLButtonElement>("pause").disabled = locked || !!invite;
  el<HTMLButtonElement>("speed").disabled = locked || !!invite;
  el<HTMLButtonElement>("restart").disabled = !writer || busy || graphicsUnavailable;
  failureRestart.hidden = !!room;
  failureRestart.disabled = !writer || busy || !!simulation?.hold || restartRequested || graphicsUnavailable;
  if (commandUI.managementVisible()) showControls();
  const controlMs = performanceFlag ? performance.now() - controlStarted : 0;
  const choosingPoint = wolfMoveId !== undefined || Boolean(pointSpell) || Boolean(scoutWard) || artilleryTowerId !== undefined;
  el("cancel-placement").hidden = !build && !choosingPoint;
  const cancelLabel = choosingPoint ? "取消选择" : "取消放置";
  if (el("cancel-placement").textContent !== cancelLabel) {
    showText(el("cancel-placement"), cancelLabel);
    setCommandIcon(el("cancel-placement"), "close", cancelLabel);
  }
  el("field").classList.toggle("placing", !!build || choosingPoint);
  const renderStarted = performanceFlag ? performance.now() : 0;
  const presented = paintBattlefield();
  const renderMs = performanceFlag ? performance.now() - renderStarted : 0;
  const commandStarted = performanceFlag ? performance.now() : 0;
  commandUI.update(compatibleMap() ? run : undefined);
  if (performanceFlag && run) recordFrame(performanceFlag, run, {
    drainMs, renderMs, controlMs, commandUiMs: performance.now() - commandStarted, frameMs: performance.now() - frameStarted,
    overBudgetSlices: overBudgetSlices.length ? overBudgetSlices.splice(0) : undefined,
    presentedAt: presented ? renderStarted : undefined, queuedStops, rejectedStops: rejectedStops.splice(0), recordedOutcomes,
  });
  scheduleFrame();
}

function paintBattlefield() {
  if (document.hidden || !draw || recoveryStartedMs !== undefined) return false;
  const context = el("field").dataset.contextStatus;
  if (context && context !== "ready") {
    showingContextRecovery = true;
    el("asset-status").hidden = false;
    el("asset-detail").textContent = context === "error" ? "画面恢复失败，请重试。" :
      context === "restoring" ? "正在恢复画面…" : "画面暂时不可用，正在等待恢复。";
    el("asset-retry").hidden = context !== "error";
    return false;
  }
  if (showingContextRecovery) {
    showingContextRecovery = false;
    el("asset-status").hidden = true;
  }
  if (startupComplete && el("field").dataset.assetError) {
    el("asset-status").hidden = false;
    el("asset-detail").textContent = "部分单位外观加载失败，请检查网络后重试。";
    el("asset-retry").hidden = false;
  }
  const view = invite && room && run ? room.display(run) : run;
  draw(compatibleMap() ? view : undefined, writable() ? build : undefined, wolfMoveId,
    artilleryTowerId !== undefined ? "炮击地面 · 选择落点" : pointSpell ? `${pointSpell.label} · 选择施法地点` :
    scoutWard?.mode === "scout" ? "侦查守卫 · 选择英雄 500 范围内的位置" :
    scoutWard?.mode === "snow" ? "落雪 · 选择施法地点" :
    scoutWard?.mode === "teleport" ? "传送 · 选择落点" : undefined);
  return true;
}

function recordFrame(report: (sample: FramePerformance) => void, state: Match,
                     metrics: Omit<FramePerformance, "phase" | "atUs" | "backlogUs" | "queuedEvents" | "entities">) {
  const enemyCarriers = state.queue.pending.filter(({ payload }) => payload.type === "untouchable-carrier-expire").length;
  report({ ...metrics, phase: state.phase, atUs: state.queue.nowUs, backlogUs: state.clock.targetUs - state.queue.nowUs,
    queuedEvents: state.queue.pending.length, entities: state.structures.length + state.enemies.length +
      (state.summons?.length ?? 0) + (state.detectors?.length ?? 0) + enemyCarriers });
}
document.addEventListener("visibilitychange", () => {
  if (document.hidden) pauseInBackground();
  else { previousTime = performance.now(); scheduleFrame(); }
});
document.addEventListener("freeze", pauseInBackground);
document.addEventListener("resume", scheduleFrame);
scheduleFrame();
