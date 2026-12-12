import type { Match } from "./match.ts";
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

// 17.2.6 scripts/war3map.lua, model/challengeshop.lua and model/skill.lua.
// Co-located units are pages of one shop. i400 is the page-turn command.
const placements: [string, number, number, ...string[]][] = [
  ["w002", 0, 0],
  ["w003", -550, -50], ["w004", -550, -350],
  ["w005", 195, -550], ["w006", -195, -550],
  ["w007", -540, 400], ["w008", -195, 400], ["w009", 195, 400],
  ["w010", 550, 400], ["w011", 550, -50], ["w012", 550, -350],
  ["w103", 940, 430, "w104", "w108"], ["w117", 940, 50, "w118", "w119"],
  ["w115", 940, -330, "w116"],
  ["w013", -900, -200, "w017", "w022"], ["w021", -900, 150],
  ["w018", 0, -900], ["w014", 350, 4400], ["w028", -1450, 4400],
  ["w030", -950, 4400], ["w031", -4350, -1020],
  ["w101", 0, -4400, "w102", "w124"], ["w105", 500, -4400], ["w125", 860, -4400],
  ["w120", 1000, 4400], ["w015", 1050, 4400],
  ["w106", 4760, 0, "w215"], ["w107", 4400, 0, "w214"],
  ["w111", -4400, 100], ["w131", -4400, 700], ["w134", -4400, 1300],
];

export const shops = placements.map(([id, x, y, ...pages]) => ({
  id, x, y,
  name: mapObjects.units[id].profile.Name.replace(/（54波后消失）/, "") +
    (id === "w105" ? "一" : id === "w125" ? "二" : ""),
  pages: [id, ...pages].map(page => (mapObjects.units[page].profile.Sellitems || "")
    .split(",").filter(item => item && item !== "i400")),
}));
export type Shop = typeof shops[number];

export function shopVisible(shop: Shop, state: Match) {
  if (state.workerHidden) return false;
  if (shop.id === "w015") return state.battleStage === "abyss";
  if (shop.id === "w120" && state.battleStage === "abyss") return false;
  if (shop.id === "w028" || shop.id === "w030") return state.wave >= 1;
  if (shop.id === "w018") return state.wave < 11 || state.challengeShopOpen ||
    state.mode?.mode === "extreme" && state.battleStage === "main";
  return true;
}

// These shops sell finished equipment and two scrolls whose acquisition text
// describes only their crafting or mystery-pool route.
export const directSaleShops = new Map<string, string>();
for (const shop of shops) {
  if (["w012", "w103", "w115", "w117"].includes(shop.id)) {
    for (const id of shop.pages.flat()) directSaleShops.set(id, shop.name);
  }
}

// Jifen_Shop_Arr in scripts/model/item.lua maps the paid voucher to the delivered scroll.
export const scoreShop = new Map([
  ["i430", "i305"], ["i431", "i311"], ["i432", "i321"], ["i433", "i303"], ["i434", "i317"],
  ["i435", "i323"], ["i436", "i324"], ["i437", "i315"], ["i438", "i331"], ["i439", "i333"],
].map(([voucher, reward]) => [voucher, { reward, gold: Number(mapObjects.items[voucher].goldcost) }]));
export const scoreShopCost = 150;

export function shopUnlockWave(id: string, state: Match) {
  if (id === "w018" && !state.challengeShopOpen && state.mode?.mode !== "extreme") return 11;
  if (id === "w014" && !state.mysteryShopOpen) return 21;
  if (id === "w030" && state.wave < 25) return 25;
  if (id === "w101" && !state.qualificationShopOpen &&
      !state.inventory?.some(item => item.itemId === "v099" && item.slot !== null && item.towerId === undefined)) return 15;
  if (id === "w120" && state.wave < 35) return 35;
}
