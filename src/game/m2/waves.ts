import waveSource from "../../../docs/rules/waves-data.json" with { type: "json" };
import boundaries from "../../../docs/rules/web-wave-boundaries.json" with { type: "json" };
import pathing from "../../../docs/rules/pathing-and-placement.json" with { type: "json" };
import { secondsToMicroseconds as us } from "../event-queue.ts";
import { mapObjects } from "../v17/catalog.ts";

export const gameStartUs = us(5);
const multiplier = waveSource.difficultyHpAndManaMultipliers[1];
const mobility = new Map(pathing.mainMnnnAndEndlessMobilityObjects.map(row => [row.unitId, row]));
export const enemyTemplateAbilities = (id: string) => mapObjects.units[id]?.abilList
  ? String(mapObjects.units[id].abilList).split(",") : [];

export const waves = waveSource.waves.map(wave => {
  const boundary = boundaries.mainline[wave.wave - 1];
  if (wave.wave < 55 && boundary?.unitId !== wave.unitId) throw new Error(`Missing wave ${wave.wave} boundary`);
  const finalBoss = wave.wave === 55;
  const unit = mapObjects.units[wave.unitId];
  return {
    number: wave.wave,
    unitId: wave.unitId,
    startUs: gameStartUs + us(wave.startsAfterGameStartSeconds),
    windowUs: boundary?.spawnWindowMicroseconds ?? 0,
    intervalUs: boundary?.spawnIntervalMicroseconds ?? 0,
    unitsPerBatch: boundary?.unitsPerBatchPerActivePortal ?? 1,
    batches: boundary?.webBatchesPerActivePortal ?? 1,
    welfareUs: wave.welfareStartOffsetSeconds === null || wave.welfareStartOffsetSeconds === undefined ?
      null : gameStartUs + us(wave.startsAfterGameStartSeconds + wave.welfareStartOffsetSeconds),
    deadlineUs: wave.timeLimitSeconds === undefined ?
      null : gameStartUs + us(wave.startsAfterGameStartSeconds + wave.timeLimitSeconds),
    hp: (finalBoss ? Number(unit.HP) - 3 * 600_000 : Number(unit.HP)) * multiplier,
    armor: finalBoss ? Number(unit.def) - 390 * multiplier : Number(unit.def ?? 0),
    mana: Number(unit.manaN ?? 0) * multiplier,
    speed: Number(unit.spd),
    radius: Number(unit.collision),
    layer: finalBoss || unit.movetp === "fly" ? "fly" as const : "ground" as const,
    points: Number(unit.points),
    abilities: enemyTemplateAbilities(wave.unitId),
  };
});

export const welfareTemplates = ["m999", "m998"].map(unitId => {
  const { data, balance } = mobility.get(unitId)!;
  return {
    unitId,
    radius: balance.record.collision,
    speed: balance.record.spd,
    points: 1,
    layer: data.record.movetp === "fly" ? "fly" as const : "ground" as const,
  };
});
