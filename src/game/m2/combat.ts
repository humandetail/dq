import source from "./weapons.json" with { type: "json" };
import rules from "../../../docs/rules/web-baseline.json" with { type: "json" };
import itemAttributes from "../../../docs/rules/item-attributes.json" with { type: "json" };
import attackSpeeds from "../../../docs/rules/item-attack-speed-batch-01.json" with { type: "json" };
import type { Hero } from "./hero.ts";
import items from "../../../docs/rules/item-flat-attack.json" with { type: "json" };
import balances from "../../../reference/map-6.25/units_unitbalance.json" with { type: "json" };
import units from "../../../reference/map-6.25/units_unitdata.json" with { type: "json" };
import type { Point } from "./map.ts";
import { mapObjects } from "../v17/catalog.ts";
import weaponChanges from "../v17/weapon-changes.json" with { type: "json" };

export type Weapon = {
  slot: number;
  kind: string;
  speed: number;
  homing: boolean;
  attackType: string;
  targets: string[];
  acquire: number;
  min: number;
  max: number;
  buffer: number;
  cooldown: number;
  windup: number;
  backswing: number;
  base: number;
  dice: number;
  sides: number;
  splash?: number[][];
  splashTargets?: string[];
};

export type WeaponPhase = {
  workUs: number;
  recordedUs: number;
  dueUs: number;
  timerId: number;
};

export type WeaponTiming = {
  version: 1;
  slot: number;
  rawRate: number;
  cycleUs: number;
  pointUs: number;
  recoveryUs: number;
  cooldown?: WeaponPhase;
  windup?: WeaponPhase;
  backswing?: WeaponPhase;
};

export function weaponPhaseDelay(workUs: number, rate: number) {
  return workUs > 0 ? Math.max(1, Math.round(workUs / rate)) : 0;
}

export function weaponScheduleRate(rawRate: number) {
  return Math.min(5, Math.max(.2, rawRate));
}

export const weapons: Record<string, Weapon[]> = { ...source };
for (const base of [122, 132]) for (let rank = 0; rank < 6; rank++) {
  weapons["b" + (base + rank)] = [{
    slot: 1, kind: "missile", speed: 900, homing: true, attackType: "pierce",
    targets: ["ground", "structure", "debris", "air", "item", "ward"], acquire: 800, max: 800, min: 0, buffer: 0,
    cooldown: [1.5, 1.5, 1.4, 1.4, 1.3, 1.2][rank], windup: .3, backswing: .7,
    base: [40, 70, 100, 130, 160, 200][rank], dice: 0, sides: 0,
  }];
}
for (const [id, unit] of Object.entries(mapObjects.units)) {
  const slots: Weapon[] = [];
  for (const slot of [1, 2]) {
    if (!(Number(unit.weapsOn) & (1 << (slot - 1)))) continue;
    const prior = weapons[id]?.find(weapon => weapon.slot === slot);
    const speed = String(unit.profile.Missilespeed ?? "0").split(",");
    const homing = String(unit.profile.MissileHoming ?? "0").split(",");
    const updated: Weapon = {
      ...prior, slot, kind: String(unit[`weapTp${slot}`]),
      speed: Number(speed[Math.min(slot - 1, speed.length - 1)]),
      homing: Number(homing[Math.min(slot - 1, homing.length - 1)]) === 1,
      attackType: String(unit[`atkType${slot}`]),
      targets: String(unit[`targs${slot}`]).split(","),
      acquire: Number(unit.acquire), min: Number(unit.minRange ?? 0), max: Number(unit[`rangeN${slot}`]),
      buffer: Number(unit[`RngBuff${slot}`] ?? 0), cooldown: Number(unit[`cool${slot}`]),
      windup: Number(unit[`dmgpt${slot}`]), backswing: Number(unit[`backSw${slot}`]),
      base: Number(unit[`dmgplus${slot}`] ?? 0), dice: Number(unit[`dice${slot}`] ?? 0),
      sides: Number(unit[`sides${slot}`] ?? 0),
    };
    if (prior) {
      const changed = new Set((weaponChanges as Record<string, string[]>)[id] ?? []);
      const fields: Record<string, keyof Weapon> = {
        [`weapTp${slot}`]: "kind", [`atkType${slot}`]: "attackType", [`targs${slot}`]: "targets",
        acquire: "acquire", minRange: "min", [`rangeN${slot}`]: "max", [`RngBuff${slot}`]: "buffer",
        [`cool${slot}`]: "cooldown", [`dmgpt${slot}`]: "windup", [`backSw${slot}`]: "backswing",
        [`dmgplus${slot}`]: "base", [`dice${slot}`]: "dice", [`sides${slot}`]: "sides",
      };
      const patch = Object.fromEntries(Object.entries(fields).filter(([field]) => changed.has(field))
        .map(([, field]) => [field, updated[field]]));
      slots.push({ ...prior, ...patch });
    } else slots.push(updated);
  }
  if (slots.length) weapons[id] = slots;
}
export const criticalMultipliers = new Map([
  ["n165", 1.5], ["n166", 1.9], ["n167", 2.8], ["n191", 1.5], ["n192", 1.9], ["n193", 2.3], ["n194", 8],
  ...[1.2, 1.4, 1.6, 1.8, 2, 2.3, 2.6].map((multiple, index) => ["n" + (221 + index), multiple] as const),
]);
export const blademasterCriticalChance = [20, 24, 28, 32, 36, 40];
export const blademasterCriticalMultiplier = [2.3, 2.6, 2.9, 3.2, 3.5, 3.8];
export const wraithCriticalChance = [10, 12, 14, 16, 18, 21];
export const wraithCriticalMultiplier = [1.5, 2, 2.5, 3, 4.5, 5];
export const coupCriticalChance = 15;
export const coupCriticalMultiplier = [15, 20, 25, 30, 35, 40];
export const equipmentAttackSpeed = new Map(attackSpeeds.items.map(row => [row.id, row.webPct / 100]));
const equipmentAttributes = new Map(itemAttributes.items.map(row => [row.id, row.webStats]));
equipmentAttributes.set("i267", [0, 100, 0]);
equipmentAttributes.set("i322", [150, 150, 150]);
equipmentAttackSpeed.set("i306", .65);
equipmentAttributes.set("i301", [0, 0, 0]);
equipmentAttributes.set("i330", [120, 0, 0]);
equipmentAttributes.set("i332", [0, 0, 0]);
equipmentAttributes.set("i337", [80, 80, 80]);
equipmentAttributes.set("i800", [40, 40, 40]);
equipmentAttributes.set("i341", [60,60,60]);
equipmentAttributes.set("i343", [0,120,0]);
equipmentAttributes.set("i344", [0,0,200]);
equipmentAttributes.set("i345", [0,0,100]);
for (const id of ["i334","i453"]) {
  equipmentAttributes.set(id,[80,80,80]);
  equipmentAttackSpeed.set(id,.5);
}
for (const id of ["i007","i454"]) equipmentAttackSpeed.set(id,-.5);
for (const id of ["i008","i455"]) equipmentAttributes.set(id,[100,0,0]);
equipmentAttackSpeed.set("i343",.6);
equipmentAttackSpeed.set("i345",.5);
for (const id of ["i350","i351"]) {
  equipmentAttributes.set(id,[100,100,0]);
  equipmentAttackSpeed.set(id,.6);
}
for (const id of ["i352","i353"]) equipmentAttributes.set(id,[0,0,200]);
for (const id of ["i354","i355","i356"]) equipmentAttributes.set(id,[120,120,120]);
equipmentAttackSpeed.set("i330", -.3);
equipmentAttackSpeed.set("i332", .5);
export function effectiveAttributes(hero: Hero, items: string[]) {
  const growth = 10 * ((hero.ranks.T000 ?? 0) + (hero.ranks.T101 ?? 0)) + (hero.talentAttributes ?? 0);
  const result = { STR: hero.natural.STR + growth, AGI: hero.natural.AGI + growth, INT: hero.natural.INT + growth };
  for (const itemId of items) {
    const contribution = equipmentAttributes.get(itemId);
    if (!contribution) continue;
    result.STR += contribution[0];
    result.AGI += contribution[1];
    result.INT += contribution[2];
  }
  return result;
}

export const flatAttack = new Map(items.items.map(row => [row.id, row.webFlatAttack]));
flatAttack.set("i340",233);
flatAttack.set("i342",800);
export const unitBalance = new Map(balances.map(row => [row.unitBalanceID, row]));
export const unitTargetType = new Map(units.map(row => [row.unitID, row.targType]));
export const unitMovementType = new Map(units.map(row => [row.unitID, row.movetp]));
for (const [id, unit] of Object.entries(mapObjects.units)) {
  unitBalance.set(id, unit as unknown as typeof balances[number]);
  unitTargetType.set(id, unit.targType as string | undefined);
  unitMovementType.set(id, unit.movetp as string | undefined);
}
export type WeaponShot = {
  towerId: number;
  sourceTemplate: string;
  targetId?: number;
  objectId?: number;
  weapon: Weapon;
  raw: number;
  point: Point;
  destination: Point;
  summon?: { id: number; point?: Point; banner: boolean; skillId?: string; illusion?: true; output?: number; criticalRank?: number; trueHit?: number;
    contract?: { red?: number; green: number; blue: number; baseAttack: number } };
  orbBonus?: number;
  frost?: number;
  heroFrostRank?: number;
  arcaneOrbPaid?: true;
  impetusPaid?: true;
  artilleryMiss?: boolean;
  artilleryCritical?: { multiplier: number; sureHit: boolean; fixedBonus: number };
  corrosion?: number;
  attackEquipment?: string[];
  secondary?: true;
  bounce?: { remaining: number; visited: number[] };
  wraithCritRank?: number;
  coupCritRank?: number;
  doomCritRank?: number;
  blademasterCritRank?: number;
  moonGlaiveRank?: number;
  fixedHitBonus?: number;
  divineCritical?: { chance: number; multiple: number };
};

const { positiveArmorCoefficient, negativeArmorExponentialBase } = rules.rules.B01;
const attackVsUnarmored: Record<string, number> = { chaos: 1, hero: 1.4, magic: 0.8, normal: 1.2, pierce: 1.1 };

function negativeArmorCorrection(armor: number) {
  if (armor <= -20) return 1.71;
  if (armor <= -15) return 1.61 + (-15 - armor) * 0.02;
  if (armor <= -9) return 1.43 + (-9 - armor) * 0.03;
  if (armor <= -5) return 1.27 + (-5 - armor) * 0.04;
  if (armor <= -2) return 1.12 + (-2 - armor) * 0.05;
  return 1 - armor * 0.06;
}

export function physicalDamage(raw: number, attackType: string, armor: number, welfare: boolean) {
  const armorFactor = armor >= 0
    ? 1 / (1 + positiveArmorCoefficient * armor)
    : (2 - negativeArmorExponentialBase ** -armor) / (welfare ? 1 : negativeArmorCorrection(armor));
  // The currently configured mainline and challenge templates all use NONE.
  return raw * attackVsUnarmored[attackType] * armorFactor;
}

export function killExperience(unitId: string) {
  const level = unitBalance.get(unitId)?.level;
  if (!level) return 0;
  const table = rules.rules.B02.tables1To30.normalUnitBaseKillXP;
  let amount = table[Math.min(table.length, level) - 1];
  for (let current = table.length + 1; current <= level; current++) amount = Math.floor(amount * 7 / 5 + 2 * current);
  return amount;
}

export function welfareGold(wave: number, damage: number, mode: "team-one" | "personal" = "personal") {
  if (mode === "team-one") {
    const growth = (wave / 5 - 1) ** 2;
    const large = 140000 + 260000 * growth;
    const small = 2000 + 2000 * growth;
    return damage > 0 ? Math.floor(((1 - large / (large + damage)) * wave * 2000 +
      (1 - small / (small + damage)) * wave * 200) * 1.2) : 0;
  }
  if (damage <= 0) return 0;
  const rate = [0.55, 0.50, 0.45, 0.40, 0.34, 0.28, 0.22, 0.16, 0.12, 0.08, 0.04][Math.min(10, Math.floor((wave - 1) / 5))];
  const scale = 1000 + 2000 * (wave / 5 - 1) ** 2;
  let gold = Math.floor(damage / 23 * rate) + (1 - scale / (scale + damage)) * wave * 180;
  for (const [cap, fraction] of [[50_000, 0.6], [100_000, 0.3], [150_000, 0.1], [200_000, 0.03], [300_000, 0.01]]) {
    if (gold > cap) gold = cap + (gold - cap) * fraction;
  }
  return Math.floor(gold * 1.2);
}
