import { mapObjects, objectName } from "../v17/catalog.ts";
import eliteRewards from "../v17/elite-rewards.json" with { type: "json" };

export { eliteRewards };
// Free permanent NUMITEM01–03 holdings, as decided for the Web version.
export const extremeAttributeFragments = 20;
export const masteryCosts = [100, 200, 300, 400, 500, 600, 700, 800, 900, 1000];
export const masteryAttributes = [0, 5, 10, 15, 20, 20, 20, 25, 30, 35, 35];

export type Progression = {
  masteryPool: number;
  heroMastery: Record<string, number>;
  extremeCleared: number;
  extremeBossKills: number;
  eliteCleared: number;
  eliteItems: number[];
  elitePity: Record<number, number>;
  endlessBest: number;
  abyssBest: number;
  firePortrait: boolean;
};

export function newProgression(): Progression {
  // Q18/Q19 remove the platform level gate; the native one-time level-five gift remains.
  return { masteryPool: 2000, heroMastery: {}, extremeCleared: 0, extremeBossKills: 0,
    eliteCleared: 0, eliteItems: [], elitePity: {}, endlessBest: 0, abyssBest: 0, firePortrait: false };
}

export function masteryId(templateId: string) {
  const raw = mapObjects.units[templateId]?.profile.Ubertip;
  return raw && /^\d+$/.test(raw) && Number(raw) > 0 ? `H${String(Number(raw)).padStart(3, "0")}` : undefined;
}

export const masteryHeroes = [...new Set([...mapObjects.cards.map(card => masteryId(card.unitId)), "H080"])]
  .filter((id): id is string => !!id && !!mapObjects.units[id]?.heroAbilList)
  .map(id => ({ id, name: objectName(mapObjects.units[id]) }));

export function masteryProgress(points: number) {
  let level = 0;
  while (level < masteryCosts.length && points >= masteryCosts[level]) {
    points -= masteryCosts[level++];
  }
  return { level, points, required: masteryCosts[level] ?? 0 };
}

export function trainMastery(progression: Progression, id: string) {
  const current = progression.heroMastery[id] ?? 0;
  const progress = masteryProgress(current);
  if (progress.level === 10 || progression.masteryPool === 0) return false;
  const amount = Math.min(progression.masteryPool, progress.required - progress.points);
  progression.masteryPool -= amount;
  progression.heroMastery[id] = current + amount;
  return true;
}

const eliteKeys = ["attr[1]", "attr[2]", "attr[3]", "atk", "atk_speed", "atk_crit", "atk_crit_dmg",
  "mag_crit", "mag_crit_dmg", "dmg_phy_pro", "dmg_mag_pro", "dmg_rea_pro", "pene_phy", "pene_mag",
  "summoned.atk_crit", "summoned.atk_pro", "summoned.atk_speed"] as const;
export type EliteBonuses = Record<typeof eliteKeys[number], number>;

export function eliteBonuses(owned: number[]): EliteBonuses {
  const bonuses = Object.fromEntries(eliteKeys.map(key => [key, 0])) as EliteBonuses;
  for (const reward of eliteRewards) {
    if (!owned.includes(reward.id)) continue;
    for (const [key, value] of Object.entries(reward.stats)) bonuses[key as keyof EliteBonuses] += Number(value);
  }
  return bonuses;
}
