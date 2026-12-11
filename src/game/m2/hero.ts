import experience from "../../../docs/rules/experience-sharing.json" with { type: "json" };
import baseline from "../../../docs/rules/web-baseline.json" with { type: "json" };
import type { DivineForm } from "./divine.ts";
import { towerLevels } from "./content.ts";
import heroSkins from "../v17/hero-skins.json" with { type: "json" };

export const heroThresholds = baseline.rules.B02.tables1To30.cumulativeHeroLevelThresholds;
const maxLevel = heroThresholds.length;
const attributes = ["STR", "AGI", "INT"] as const;

export type Hero = {
  masteryLevel?: number;
  skinAttributeBonus?: number;
  skinStrengthBonus?: number;
  skinManaPenalty?: number;
  awakening?: "STR" | "AGI" | "INT" | "attack";
  scepterStone?: true;
  mapBenefitsApplied?: true;
  extremeFragmentsApplied?: true;
  penetrationAgility?: number;
  centaurStrengthGranted?: number;
  morphTrainingGranted?: number;
  ownedGrowthBonus?: number;
  level: number;
  xp: number;
  points: number;
  ranks: Record<string, number>;
  paid: string[];
  talentAttributes?: number;
  divineForm?: DivineForm;
  growthBonus?: { attack: number; modelScale: number; learnedIn?: string };
  natural: Record<typeof attributes[number], number>;
};

function natural(templateId: string, level: number) {
  const growth = towerLevels.get(templateId)?.growth?.fields;
  if (!growth) throw new Error(`Missing hero growth data: ${templateId}`);
  return {
    STR: growth.STR.selectedValue + (level - 1) * growth.STRplus.selectedValue,
    AGI: growth.AGI.selectedValue + (level - 1) * growth.AGIplus.selectedValue,
    INT: growth.INT.selectedValue + (level - 1) * growth.INTplus.selectedValue,
  };
}

export function newHero(templateId: string): Hero | undefined {
  if (!towerLevels.get(templateId)?.growth) return;
  return { level: 1, xp: 0, points: 1, ranks: {}, paid: [], penetrationAgility: 0, centaurStrengthGranted: 0, morphTrainingGranted: 0, natural: natural(templateId, 1) };
}

const formSkillAliases: Record<string, Readonly<Record<string, string>>> = {
  G335: { A373: "A388" }, E037: { A373: "A388" },
  G333: { A341: "A386" },
  G330: { A334: "A357", A335: "A358", A336: "A359" },
  G114: { A318: "A330", A319: "A331" },
  G035: { A005: "A099" },
  G043: { A005: "A097" },
  G055: { A049: "A130" },
  G049: { A061: "A119", A062: "A121", A063: "A118" },
  G054: { A061: "A128" },
  G057: { A112: "A142" },
  G058: { A112: "A143" },
  G066: { A071: "A184" },
  G073: { A070: "A210", A071: "A211" },
  G077: { A010: "A239" },
  G089: { A260: "A263" },
  G093: { A265: "A273", A267: "A274" },
  G094: { A269: "A276" },
  E023: { A010: "A239" }, E024: { A010: "A239" }, E025: { A010: "A239" },
  E026: { A010: "A239" }, E027: { A010: "A239" }, E028: { A010: "A239" },
};

for (const skin of heroSkins) formSkillAliases[skin.to] ??= skin.skills as Readonly<Record<string,string>>;
for (const id of ["E029","E030","E031","E032","E033","E034"]) formSkillAliases[id]={A167:"A308",A169:"A309"};

export function learnableSkills(templateId: string) {
  const template = towerLevels.get(templateId);
  if (!template?.growth) return [];
  return template.growth.heroAbilList.flatMap(id => {
    const skill = template.bindings.find(entry => entry.skillId === id && entry.requiredHeroLevels);
    const alias = skill && formSkillAliases[templateId]?.[skill.skillId];
    return skill ? [alias ? { ...skill, skillId: alias } : skill] : [];
  });
}

export function learningLevel(hero: Hero, templateId: string, skillId: string) {
  return learnableSkills(templateId).find(skill => skill.skillId === skillId)
    ?.requiredHeroLevels?.[hero.ranks[skillId] ?? 0];
}

export function learnHeroSkill(hero: Hero, templateId: string, skillId: string) {
  const required = learningLevel(hero, templateId, skillId);
  if (required === undefined || hero.points < 1 || hero.level < required) return false;
  hero.points--;
  hero.ranks[skillId] = (hero.ranks[skillId] ?? 0) + 1;
  hero.paid.push(skillId);
  if (skillId === "A285") hero.natural.STR += 20;
  if (skillId === "A286") hero.natural.AGI += 20;
  if (skillId === "A287") hero.natural.INT += 20;
  if (skillId === "A345") hero.natural.STR += hero.ranks.A345 === 1 ? 50 : 30;
  if (skillId === "A312") hero.natural.AGI += 100;
  if (skillId === "A026") {
    hero.natural.AGI += 20;
    hero.penetrationAgility = (hero.penetrationAgility ?? 0) + 20;
  }
  if (skillId === "A072") hero.natural.AGI += 50;
  if (skillId === "A088") {
    hero.natural.STR += 25;
    hero.centaurStrengthGranted = (hero.centaurStrengthGranted ?? 0) + 25;
  }
  if (skillId === "A400") hero.natural.AGI += 50;
  if (skillId === "A225") {
    const gained = 15 * hero.ranks.A225;
    hero.natural.STR += gained;
    hero.natural.AGI += gained;
    hero.morphTrainingGranted = (hero.morphTrainingGranted ?? 0) + gained;
  }
  if (skillId === "P000") hero.divineForm ??= { id: "P200", stars: 1 };
  if (skillId === "A069") {
    const rank = hero.ranks[skillId];
    hero.growthBonus = { attack: (hero.growthBonus?.attack ?? 0) + (rank === 1 ? 90 : 110), modelScale: growthScale(rank), learnedIn: templateId };
  }
  return true;
}

function growthScale(rank: number) {
  return (5 + 2 * rank) / 10;
}

export function restoreHeroGrowth(hero: Hero, templateId: string) {
  if (hero.morphTrainingGranted === undefined) {
    const rank = hero.ranks.A225 ?? 0;
    const learnedRanks = rank * (rank + 1) / 2;
    hero.natural.STR += 5 * learnedRanks;
    hero.natural.AGI += 5 * learnedRanks;
    hero.morphTrainingGranted = 15 * learnedRanks;
  }
  if (hero.centaurStrengthGranted === undefined) {
    hero.centaurStrengthGranted = 25 * (hero.ranks.A088 ?? 0);
    hero.natural.STR += hero.centaurStrengthGranted;
  }
  if (hero.penetrationAgility === undefined) {
    hero.penetrationAgility = 20 * (hero.ranks.A026 ?? 0);
    hero.natural.AGI += hero.penetrationAgility;
  }
  const growth = hero.level > 1 ? hero.level * 3 : 0;
  for (const attribute of attributes) hero.natural[attribute] += growth - (hero.ownedGrowthBonus ?? 0);
  hero.ownedGrowthBonus = growth;
  const rank = hero.ranks.A069 ?? 0;
  if (!hero.growthBonus && rank > 0) {
    hero.growthBonus = { attack: 90 + 110 * (rank - 1), modelScale: growthScale(rank) };
  }
  if (rank > 0 && hero.growthBonus?.attack === 90 * rank) hero.growthBonus.attack = 90 + 110 * (rank - 1);
  if (hero.growthBonus) hero.growthBonus.learnedIn ??= templateId;
}

export function heroModelScale(hero: Hero | undefined, templateId: string) {
  return hero?.growthBonus ? hero.growthBonus.modelScale * ((hero.growthBonus.learnedIn ?? templateId) === "G059" ? 1.6 : 1) : 1;
}

export function addHeroExperience(hero: Hero, templateId: string, amount: number, hasQualification: () => boolean, onLevel?: () => void, beforeQualification?: () => void) {
  if (!Number.isSafeInteger(amount) || amount < 1 || hero.level === maxLevel) return;
  const growth = towerLevels.get(templateId)!.growth!.fields;
  hero.xp = Math.min(hero.xp + amount, heroThresholds[maxLevel - 1]);
  while (hero.level < maxLevel && heroThresholds[hero.level] <= hero.xp) {
    hero.level++;
    hero.points++;
    for (const attribute of attributes) hero.natural[attribute] += growth[`${attribute}plus`].selectedValue;
    beforeQualification?.();
    if (hero.level <= 20 || hasQualification()) {
      onLevel?.();
      continue;
    }
    const lost = hero.level - 20;
    hero.level = 20;
    hero.xp = heroThresholds[19];
    for (const attribute of attributes) hero.natural[attribute] -= lost * growth[`${attribute}plus`].selectedValue;
    const spentToRemove = Math.max(0, lost - hero.points);
    hero.points = Math.max(0, hero.points - lost);
    for (let index = 0; index < spentToRemove; index++) {
      const skill = hero.paid.pop();
      if (skill === undefined) break;
      hero.ranks[skill] = Math.max(0, (hero.ranks[skill] ?? 0) - 1);
    }
    onLevel?.();
    break;
  }
}

export function bookExperience(book: "i127" | "i128" | "i312" | "i313" | "i314", level: number) {
  if (level >= maxLevel) return 0;
  if (book === "i127") return 1400;
  if (book === "i312") return 2000;
  if (book === "i313") return 20000;
  return experience.variableBookAward.levels1To29[level - 1].scriptAmount;
}
