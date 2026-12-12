import { directSaleShops } from "./shops.ts";
import progression from "../../../docs/rules/hero-progression.json" with { type: "json" };
import summon from "../../../docs/rules/summon-and-delivery.json" with { type: "json" };
import economy from "../../../docs/rules/economy-data.json" with { type: "json" };
import m2Configuration from "../../../docs/m2-configuration.json" with { type: "json" };
import itemIndex from "../../../docs/m2-item-index.json" with { type: "json" };
import runtimeItems from "../v17/items.json" with { type: "json" };
import runtimeItemFields from "../v17/item-fields.json" with { type: "json" };
import runtimeItemLifecycle from "../v17/item-lifecycle.json" with { type: "json" };
import qualifications from "../../../docs/rules/qualification-lifecycle.json" with { type: "json" };
import towerLifecycle from "../../../docs/rules/tower-lifecycle.json" with { type: "json" };
import skillSources from "../../../docs/rules/skill-source-coverage.json" with { type: "json" };
import skillReadiness from "../../../docs/rules/skill-readiness-review.json" with { type: "json" };
import skins from "../../../docs/rules/skin-and-transformation.json" with { type: "json" };
import runtimeChestPools from "../v17/chest-pools.json" with { type: "json" };
import sessions from "../../../docs/rules/session-and-task-state.json" with { type: "json" };
import { cardPools, mapObjects, objectName } from "../v17/catalog.ts";
import heroExchanges from "../v17/hero-exchanges.json" with { type: "json" };
import heroSkins from "../v17/hero-skins.json" with { type: "json" };

export const configuration = {
  ...m2Configuration,
  cardPools,
  // 17.2.6 ItemOpenCard uses strict comparisons against a 1–100 roll.
  cardRolls: {
    i001: { gold: 1000, ranges: [[1, 79, "N"], [80, 100, "R"]] },
    i002: { gold: 2500, ranges: [[1, 4, "SR"], [5, 79, "R"], [80, 100, "N"]] },
    i003: { gold: 5000, ranges: [[1, 3, "SSR"], [4, 41, "SR"], [42, 100, "R"]] },
    i005: { gold: 13000, ranges: [[1, 6, "SSR"], [7, 100, "SR"]] },
  },
  openingChoiceOrder: cardPools.SR.filter(id => !["i571", "i577"].includes(id)),
  chestOverrides: {
    ...m2Configuration.chestOverrides,
    i404: { ...m2Configuration.chestOverrides.i404, entries: m2Configuration.chestOverrides.i404.originalEntries },
  },
  deferredSeasonTasks: {
    spring: [], summer: [],
  } as Record<"spring" | "summer", number[]>,

};
export const contentVersion = "m2-core-30";
export const previousContentVersions = ["m2-core-2", "m2-core-3", "m2-core-4", "m2-core-5", "m2-core-6", "m2-core-7", "m2-core-8", "m2-core-9", "m2-core-10", "m2-core-11", "m2-core-12", "m2-core-13", "m2-core-14", "m2-core-15", "m2-core-16", "m2-core-17", "m2-core-18", "m2-core-19", "m2-core-20", "m2-core-21", "m2-core-22", "m2-core-23", "m2-core-24", "m2-core-25", "m2-core-26", "m2-core-27", "m2-core-28", "m2-core-29"] as const;
export const saveFormatVersion = 2;

type CardObject = { itemId: string; abilityId: string; targetUnitId: string;
  itemFields: { HP: number | null; Level: number | null; uses: number | null; droppable: number | null } };
const cardCatalog = new Map<string, CardObject>(summon.cards.map(card => [card.itemId, card]));
const historicalCards = new Map(cardCatalog);
const versionedCards = [...mapObjects.cards, ...["i544", "i906", ...heroExchanges.map(offer => offer.card)].map(id => ({
  id, unitId: String(mapObjects.abilities[String(mapObjects.items[id].abilList)].UnitID1).split(",")[0],
}))];
for (const card of versionedCards) {
  const item = mapObjects.items[card.id];
  cardCatalog.set(card.id, {
    itemId: card.id, abilityId: String(item.abilList), targetUnitId: card.unitId,
    itemFields: { HP: item.HP === undefined ? null : Number(item.HP), Level: item.Level === undefined ? null : Number(item.Level),
      uses: item.uses === undefined ? null : Number(item.uses), droppable: item.droppable === undefined ? null : Number(item.droppable) },
  });
}
const exchangeOnlyCards = { SR: ["i906"], SSR: ["i544", "i550", ...heroExchanges.map(offer => offer.card)] };

const targetedCards: Record<string, string> = {
  i701: "c001", i706: "c002", i707: "c004", i710: "c003",
  i651: "c005", i652: "c006", i653: "c007", i654: "c008", i655: "c009",
  i656: "c010", i657: "c011", i658: "c012", i659: "c013",
};

const { directBuilds, upgradeEdges } = towerLifecycle.factsAndChoices;
export { directBuilds };
const upgrades = new Map(Object.entries(upgradeEdges).map(([edge, cost]) => {
  const [from, to] = edge.split("->");
  return [from, { to, ...cost }];
}));

type GrowthFields = Record<"STR" | "AGI" | "INT" | "STRplus" | "AGIplus" | "INTplus",
  { sourceValue: number | null; selectedValue: number; basis: string }>;
const heroGrowth = new Map<string, { unitId: string; heroAbilList: string[]; fields: GrowthFields }>();
const learning = new Map(progression.learningRequirements.map(record => [record.abilityId, record]));
for (const [id, ability] of Object.entries(mapObjects.abilities)) {
  const cap = Number(ability.levels);
  const firstLevel = Number(ability.reqLevel ?? 1);
  const skip = Number(ability.levelSkip ?? 3);
  learning.set(id, { ...progression.learningRequirements[0], abilityId: id, cap,
    requiredHeroLevels: Array.from({ length: cap }, (_, rank) => firstLevel + rank * skip) });
}
for (const [id, unit] of Object.entries(mapObjects.units)) {
  if (unit.heroAbilList) heroGrowth.set(id, {
    unitId: id, heroAbilList: String(unit.heroAbilList).split(","),
    fields: Object.fromEntries(["STR", "AGI", "INT", "STRplus", "AGIplus", "INTplus"].map(field => {
      const tinyZero = ["H021", "G059"].includes(id) && ["AGI", "AGIplus"].includes(field);
      return [field, { sourceValue: tinyZero ? null : Number(unit[field]), selectedValue: tinyZero ? 0 : Number(unit[field]),
        basis: tinyZero ? "Q24 retained zero for Tiny/firelord AGI" : "17.2.6 explicit object field" }];
    })) as GrowthFields,
  });
}
export const summonCards = new Map([...cardCatalog.values()]
  .filter(card => Object.values(configuration.cardPools).some(pool => pool.includes(card.itemId)) ||
    Object.values(exchangeOnlyCards).some(pool => pool.includes(card.itemId)) ||
    Object.values(targetedCards).includes(card.itemId))
  .map(card => [card.itemId, card]));
const readiness = new Map(Object.entries(skillReadiness.skills));
const bindings = new Map<string, { skillId: string; name: string; origin: string; levelCap: string; rules: string[]; requiredHeroLevels?: number[] }[]>();
for (const skill of skillSources.skills) {
  const rules = readiness.get(skill.id)?.rules ?? [];
  for (const { towerId, skillName, origin, levelCap } of skill.workbookOccurrences) {
    const bound = bindings.get(towerId) ?? [];
    bound.push({ skillId: skill.id, name: skillName, origin, levelCap, rules,
      requiredHeroLevels: origin === "学习技能" ? learning.get(skill.id)?.requiredHeroLevels : undefined });
    bindings.set(towerId, bound);
  }
}

const towerObjects = new Map<string, { id: string; name: string; fields: Record<string, { value: number }> }>();
for (const [id, unit] of Object.entries(mapObjects.units)) {
  const fields = Object.fromEntries(Object.entries(unit).flatMap(([field, value]) =>
    typeof value === "number" ? [[field, { value }]] : []));
  towerObjects.set(id, { id, name: unit.profile.Name ? objectName(unit) : id, fields });
  const learned = String(unit.heroAbilList ?? "").split(",");
  const abilities = [...new Set([...learned, ...String(unit.abilList ?? "").split(",")])]
    .filter(skill => /^(?:[ANP]\d{3}|T000|T101)$/.test(skill));
  bindings.set(id, abilities.map(skillId => ({
    skillId, name: mapObjects.abilities[skillId]?.profile.Name ? objectName(mapObjects.abilities[skillId]) : skillId,
    origin: learned.includes(skillId) ? "学习技能" : "自带技能",
    levelCap: String(mapObjects.abilities[skillId]?.levels ?? 1), rules: ["17.2.6"],
    requiredHeroLevels: learned.includes(skillId) ? learning.get(skillId)!.requiredHeroLevels : undefined,
  })));
}

function towerLine(root: string) {
  const levels = [];
  for (let id: string | undefined = root; id !== undefined; id = upgrades.get(id)?.to) {
    const template = towerObjects.get(id);
    if (!template) throw new Error(`Missing M2 tower object ${id}`);
    levels.push({
      id, name: template.name, fields: template.fields, growth: heroGrowth.get(id),
      upgrade: upgrades.get(id), bindings: bindings.get(id) ?? [],
    });
  }
  const forms = skins.mappings.filter(form => form.sourceUnits.some(id => id === root)).map(form => ({
    id: form.targetUnit,
    sourceUnits: form.sourceUnits,
    unlock: form.unlockTech,
    transformation: form.effect,
    helper: form.anegHelper,
    growth: form.targetUnit === null ? undefined : heroGrowth.get(form.targetUnit),
    bindings: form.targetUnit === null ? [] : bindings.get(form.targetUnit) ?? [],
  }));
  return { root, name: levels[0].name.replace(/(?:Lv\d+)?<[^>]+>$/, ""), levels, forms };
}

function cardEntries(pools: Record<string, string[]>, catalog = cardCatalog) {
  return Object.entries(pools).flatMap(([rarity, pool]) => pool.map(id => {
    const card = catalog.get(id)!;
    return [id, { id, rarity, targetedCard: targetedCards[id], ...towerLine(card.targetUnitId) }] as const;
  }));
}

export const m2Cards = new Map(cardEntries(m2Configuration.cardPools, historicalCards));
export const cards = new Map(cardEntries(configuration.cardPools));
export const workerTowers = new Map(Object.keys(directBuilds).map(id => [id, towerLine(id)]));
export const footprintTowers = new Set([
  ...[...workerTowers.values()].flatMap(line => line.levels.map(level => level.id)),
  "n156", "n157", "n158",
]);
export const openingChoices = configuration.openingChoiceOrder;
export const towerRadius = 72;
export const towerLevels = new Map([...cards.values(), ...workerTowers.values()]
  .flatMap(line => line.levels.map(level => [level.id, level] as const)));
// Q20 opens the only skin of the selected M2 hero lines, f005.
export const firelordSkin = { choice: "S212", unlock: "k157", from: "H021", to: "G059" } as const;
export const firelordSkillSlots: Readonly<Record<string, string>> = { A067: "A148", A068: "A149" };
// Stage new heroes and their permanent forms for controlled verification.
for (const id of ["H022", "G066", "G073", "H024", "G036", "H010", "G046", "H017", "G032", "G033", "G067", "H033", "G057", "G058", "H031", "G048", "H008", "G047", "H059", "G079", "H004", "G039", "H011", "G051", "G063", "H042", "G061", "H036", "E016", "H009", "G044", "H006", "G037", "H013", "G040", "G041", "H007", "G052", "H019", "G012", "G049", "G054", "H001", "G053", "H016", "G074", "H002", "G035", "G043", "H052", "G076", "H020", "G022", "H040", "G068", "H025", "G042", "H026", "G069", "H028", "G056", "H030", "G060", "H035", "H039", "G064", "H045", "G070", "H048", "H041", "G072", "H055", "H051", "G080"]) towerLevels.set(id, towerLine(id).levels[0]);
for (const id of ["H014", "G038", "G050", "H015", "G055", "H037", "G062", "H050", "G071", "H057"]) towerLevels.set(id, towerLine(id).levels[0]);
export const dragonForms = [
  ["E001", "E002", "E003", "E004", "E005", "E006"],
  ["E023", "E024", "E025", "E026", "E027", "E028"],
] as const;
for (const id of ["H003", "G077", ...dragonForms.flat()]) towerLevels.set(id, towerLine(id).levels[0]);
towerLevels.set("H034", towerLine("H034").levels[0]);
towerLevels.set("H023", towerLine("H023").levels[0]);
export const alchemistForms = ["E010", "E011", "E012", "E013", "E014", "E015"] as const;
for (const id of ["H032", ...alchemistForms]) towerLevels.set(id, towerLine(id).levels[0]);
export const lycanForms = ["E017", "E018", "E019", "E020", "E021", "E022"] as const;
export const winterLycanForms = ["E029", "E030", "E031", "E032", "E033", "E034"] as const;
export const lycanFormRanks = new Map<string, number>([lycanForms,winterLycanForms].flatMap(forms=>forms.map((id,index)=>[id,index+1] as const)));
for (const id of ["H043", ...lycanForms, ...winterLycanForms]) towerLevels.set(id, towerLine(id).levels[0]);
towerLevels.set("H047", towerLine("H047").levels[0]);
for (const id of ["H049", "H053", "H054", "H058", "G075", "H061"]) towerLevels.set(id, towerLine(id).levels[0]);
for (const id of ["H046", "G065"]) towerLevels.set(id, towerLine(id).levels[0]);
towerLevels.set("H056", towerLine("H056").levels[0]);
for (const id of ["H064", "G088", "G084", "G113", "G089", "G093", "G094", "G102", "G108", "G109", "G110", "G114", "G117", "G274", "G275", "G341", "G330", "G333", "G328", "H080", "E035", "G337", "G331", "G335", "E036", "E037", "G332", "G340"]) towerLevels.set(id, towerLine(id).levels[0]);
for (const id of ["H060", "G078"]) towerLevels.set(id, towerLine(id).levels[0]);
for (const id of [...heroSkins.flatMap(skin=>[skin.from,skin.to]),"b239","b240"]) if (!towerLevels.has(id)) towerLevels.set(id,towerLine(id).levels[0]);
export const beastmasterHawks = ["b162", "b163", "b164", "b165", "b166", "b167"] as const;
export const beastmasterBoars = ["b168", "b169", "b170", "b171", "b172", "b173"] as const;
const firelord = towerLine(firelordSkin.to).levels[0];
towerLevels.set(firelord.id, {
  ...firelord,
  growth: firelord.growth && {
    ...firelord.growth,
    heroAbilList: firelord.growth.heroAbilList.map(id => firelordSkillSlots[id] ?? id),
  },
  bindings: firelord.bindings.map(binding => ({
    ...binding, skillId: firelordSkillSlots[binding.skillId] ?? binding.skillId,
  })),
});
export const cardTemplates = new Map([...cards.values(), ...cardEntries(exchangeOnlyCards).map(([, card]) => card)]
  .flatMap(card => card.targetedCard ? [[card.id, card], [card.targetedCard, card]] : [[card.id, card]]));
export const rarityPools = new Map(Object.entries(configuration.cardPools));

export function blackWeightPrice(weight: number) {
  return Math.floor((500 + (weight - 100) * 8) * .95);
}


export const qualificationChains = new Map(qualifications.qualifications.map(({ id, requireUnit }) => {
  const provider = [...cards.values()].find(card => card.levels.at(-1)?.id === requireUnit);
  if (!provider?.targetedCard) throw new Error(`Missing M2 provider for ${id}: ${requireUnit}`);
  return [id, { id, requireUnit, card: provider.id, targetedCard: provider.targetedCard, levels: provider.levels }];
}));

export const m2Items = new Map(itemIndex.items.map(item => [item.id, item]));
export const items = new Map(runtimeItems.map(item => [item.id, item]));
export const recipes = new Map(runtimeItems.filter(item => item.materialsInSourceOrder)
  .sort((a, b) => a.recipeIndex! - b.recipeIndex!)
  .map(item => [item.id, item.materialsInSourceOrder!] as const));
export const itemFields = new Map(Object.entries(runtimeItemFields));
export const pawnGold = new Map(runtimeItems.flatMap(item =>
  item.objectGold === null ? [] : [[item.id, item.objectGold] as const]));
export const itemChargeInheritance = new Set(runtimeItemLifecycle.inheritance);
export const itemExclusions = runtimeItemLifecycle.exclusions;
export const itemChargeStacks = new Set(runtimeItemLifecycle.stackMerge);

export const chestPools = new Map(Object.entries(runtimeChestPools));

export const seasonTasks = {
  spring: Object.entries(sessions.seasonalTasks.spring.tasks)
    .filter(([id]) => !configuration.deferredSeasonTasks.spring.includes(Number(id))),
  summer: Object.entries(sessions.seasonalTasks.summer.tasks)
    .filter(([id]) => !configuration.deferredSeasonTasks.summer.includes(Number(id))),
};

export const openingResources = {
  gold: Number(sessions.initialResources.source[0][3]),
  populationLimit: Number(sessions.initialResources.source[1][2]),
  lumber: sessions.initialResources.webStartingLumber,
};

export const recycleRate = towerLifecycle.factsAndChoices.recycle.rate;

export const prayerBooks = (["i127", "i128"] as const).map(id => {
  const item = items.get(id)!;
  const source = economy.items.find(row => row.id === id)!.fields;
  return {
    id, name: item.name, gold: source.goldcost!.value, stock: source.stockMax!.value,
    replenishSeconds: source.stockRegen!.value, charges: source.uses!.value,
  };
});

export const chestKeys = new Map([["i411", "i401"], ["i412", "i402"], ["i413", "i403"], ["i414", "i404"]]);

export const lumberVouchers = new Map([["i261", 100], ["i423", 500]]);
export const waveRewards = [
  { shown: 1, claimable: 5, itemId: "i402" },
  { shown: 5, claimable: 15, itemId: "i002" },
  { shown: 15, claimable: 25, itemId: "i178" },
  { shown: 25, claimable: 35, itemId: "i258" },
  { shown: 35, claimable: 45, itemId: "i278" },
];

export const shopGoods = new Map(runtimeItems.flatMap(item => {
  const shop = directSaleShops.get(item.id) ?? item.sourceAcquisitionText.split("、")[0];
  if (!directSaleShops.has(item.id) && !/^(饰品店|武器铺|制作书|成品商店|杂货铺|祈祷神庙)/.test(shop)) return [];
  const fields = itemFields.get(item.id)!;
  if (!fields.stockMax || (!fields.stockRegen && !lumberVouchers.has(item.id)) || (item.objectGold === null && item.objectLumber === null)) return [];
  return [[item.id, {
    id: item.id, name: item.name, shop, gold: item.objectGold ?? 0, lumber: item.objectLumber ?? 0,
    stock: fields.stockMax, replenishSeconds: fields.stockRegen ?? 0,
  }] as const];
}));

// The legacy catalog excludes goods specific to the map vendors.
export const ordinaryGoods = new Map([...shopGoods].filter(([id]) => !directSaleShops.has(id)));
