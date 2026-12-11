import source from "../v17/appearances.json" with { type: "json" };
import { seasonNames, seasonDefinitions, type Seasons } from "./seasons.ts";

export const appearanceSlots = ["worker", "circle", "aura", "wings", "title", "accent"] as const;
export type AppearanceSlot = typeof appearanceSlots[number];
export type Appearance = Partial<Record<AppearanceSlot, string>>;

type AppearanceChoice = {id:string;name:string;effectId:string;unitId?:string;slot:AppearanceSlot;unlockTech:string;
  models:{id:string;original:string;attachment:"origin"|"chest"|"overhead"}[]};
const seasonalUnlocks = new Set(seasonNames.flatMap(season=>Object.values(seasonDefinitions[season].rewards)
  .filter(reward=>reward["1"]===2).map(reward=>String(reward["3"]))));
export const appearanceChoices = (source as AppearanceChoice[]).map(entry=>({...entry,
  unlock:seasonalUnlocks.has(entry.unlockTech)?entry.unlockTech:undefined}));

export function appearanceUnlocked(choice: typeof appearanceChoices[number], seasons: Seasons | undefined) {
  return !choice.unlock || !!seasons && seasonNames.some(season=>seasons[season].unlocks.includes(choice.unlock!));
}

export function appearanceChoice(slot: AppearanceSlot, id: string | undefined) {
  return appearanceChoices.find(choice => choice.slot === slot && choice.id === id);
}
