import timing from "../v17/fast-wave-timing.json" with { type: "json" };
import { waves } from "./waves.ts";
import { mapObjects } from "../v17/catalog.ts";
import { secondsToMicroseconds as us } from "../event-queue.ts";

export const gameModes = {
  normal: "普通", hard: "困难", nightmare: "噩梦", hell: "地狱",
  fast: "疾速", extreme: "极限", elite: "精锐",
} as const;
export type GameMode = keyof typeof gameModes;
export type ModeSelection = { mode: GameMode; level: number; continuation: "finish" | "endless" | "abyss" };
export const normalMode: ModeSelection = { mode: "normal", level: 1, continuation: "finish" };

export function difficultyFactor(selection: ModeSelection) {
  switch (selection.mode) {
    case "normal": return 1.2;
    case "hard": return 1.62;
    case "nightmare": return 2.5;
    case "hell": return 2.6;
    case "fast": return 2;
    case "extreme": return 2.5 + selection.level;
    case "elite": return 12.5 * (1 + (selection.level - 1) * .2);
  }
}

// Fast mode changes the source countdown and spawn tables, not the game clock.
const fastStarts: number[] = [];
let start = us(5);
for (let index=0;index<54;index++) {
  start += us(timing.Fast_time_of_space[index]+timing.Fast_time_of_delay_show[index]);
  fastStarts.push(start);
}
// The final reward wave retains its 40-second window, 10-second delay and 20-second lifetime.
const fastBossStart=fastStarts[52]+us(40+18+32+20+10+60);

export function modeWave(index: number, selection: ModeSelection = normalMode) {
  const baseline=waves[index],source=mapObjects.units[baseline.unitId],factor=difficultyFactor(selection);
  const finalBoss=index===54;
  const extraArmor=selection.mode==="extreme" ? Math.min(80,selection.level) : selection.mode==="elite" ? selection.level : 0;
  const armor=(Number(source.def ?? 0)-(finalBoss?390*factor:0))*(1+extraArmor*.05);
  const fast=selection.mode==="fast";
  const startUs=fast?(finalBoss?fastBossStart:fastStarts[index]):baseline.startUs;
  return {...baseline,startUs,
    hp:(Number(source.HP)-(finalBoss?1_800_000:0))*factor,
    mana:Number(source.manaN ?? 0)*factor,armor:extraArmor?Math.floor(armor):armor,
    abilities:extraArmor?[...baseline.abilities,"N172"]:baseline.abilities,
    windowUs:fast && !finalBoss?us(timing.Fast_time_of_show[index]):baseline.windowUs,
    intervalUs:fast && !finalBoss?us(timing.Fast_time_of_show_rate[index]):baseline.intervalUs,
    welfareUs:baseline.welfareUs===null?null:startUs+(fast?us(timing.Fast_time_of_show[index]+10):(baseline.welfareUs-baseline.startUs)),
    deadlineUs:baseline.deadlineUs===null?null:startUs+(baseline.deadlineUs-baseline.startUs),
  };
}

export function endlessDamageFactor(wave: number) {
  const percent=wave<=300?100-.3*wave:wave<=320?10-.25*(wave-300):wave<=340?5-.15*(wave-320):wave<=360?2-.06*(wave-340):.8-.01*(wave-360);
  return Math.max(.02,percent)/100;
}
