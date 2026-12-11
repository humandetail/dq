import challengeFamilies from "../v17/challenges.json" with { type: "json" };
import { mapObjects } from "../v17/catalog.ts";
import waveSource from "../../../docs/rules/waves-data.json" with { type: "json" };

const multiplier = waveSource.difficultyHpAndManaMultipliers[1];
export const challengeFamilyCount = challengeFamilies.length;
export const challengeGoods = challengeFamilies.map(family => family.rewardItem);
export const challengeTemplates = challengeFamilies.flatMap(({ name, unitIds, count, interval, rewardItem }, family) =>
  unitIds.map((unitId, stage) => {
    const unit = mapObjects.units[unitId];
    return {
      unitId, name, family, stage, count, interval, rewardItem,
      points: Number(unit.points), abilities: String(unit.abilList ?? "").split(",").filter(Boolean),
      hp: Number(unit.HP) * multiplier, mana: Number(unit.manaN ?? 0) * multiplier,
      armor: Number(unit.def ?? 0), radius: Number(unit.collision), speed: Number(unit.spd),
      layer: unit.movetp === "fly" ? "fly" as const : "ground" as const,
    };
  }));

export const mysteryWaves = [21, 26, 31, 36, 41, 46, 51, 52, 53, 54];
const mysteryGroups = [
  { weight: 25, ids: ["i305"] },
  { weight: 50, ids: ["i311", "i235"] },
  { weight: 60, ids: ["i321"] },
  { weight: 70, ids: ["i315", "i414"] },
  { weight: 100, ids: ["i456", "i458", "i460"] },
  { weight: 140, ids: ["i303", "i317", "i323", "i324", "i331", "i333"] },
];

export function drawMysteryStock(random: () => number, endless = false) {
  if (endless) return Object.fromEntries(["i305", "i311", "i321", "i303", "i317", "i323", "i324", "i315", "i331", "i333"]
    .map(id => [id, id === "i321" ? 2 : 1]));
  const stock: Record<string, number> = {};
  for (let draw = 0; draw < 7; draw++) {
    let weight = Math.floor(random() * 445);
    const { ids } = mysteryGroups.find(group => (weight -= group.weight) < 0)!;
    const item = ids[Math.floor(random() * ids.length)];
    stock[item] = Math.min(4, (stock[item] ?? 0) + 1);
  }
  return stock;
}
