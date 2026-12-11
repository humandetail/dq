import source from "../v17/seasons.json" with { type: "json" };

export type Season = keyof typeof source;
export type SeasonProgress = { counts: Partial<Record<number, number>>; points: number; nodes: number[]; unlocks: string[] };
export type Seasons = Record<Season, SeasonProgress>;

export const seasonNames = ["spring", "summer", "autumn", "winter", "springWar", "summerWar"] as const;
export const seasonTitles: Record<Season, string> = {spring:"春季本",summer:"夏季本",autumn:"秋季任务",winter:"冬季任务",springWar:"春季战令",summerWar:"夏季战令"};
type SeasonDefinition = {
  tasks: Record<string, {"1":string;"2":string;"3":number;"4":number;"5":number;"6":number}>;
  rewards: Record<string, {"1":number;"2":string;"3"?:number|string;"4"?:number}>;
};
export const seasonDefinitions = source as Record<Season, SeasonDefinition>;

export function emptySeasons(): Seasons {
  return Object.fromEntries(seasonNames.map((name): [Season, SeasonProgress] => [name, {counts:{},points:0,nodes:[],unlocks:[]}])) as Seasons;
}

export function creditSeason(seasons: Seasons, season: Season, id: number, amount: number) {
  if (amount <= 0) return 0;
  const definitions = seasonDefinitions[season];
  const task = definitions.tasks[String(id) as keyof typeof definitions.tasks];
  if (!task) return 0;
  const progress = seasons[season];
  const previous = progress.counts[id] ?? 0;
  if (previous >= task["4"]) return 0;
  progress.counts[id] = Math.min(task["4"], task["6"] === 1 ? amount : previous + amount);
  if (progress.counts[id] < task["4"]) return 0;
  const oldPoints = progress.points;
  progress.points += task["5"];
  let score = 0;
  for (let node = Math.floor(oldPoints / 10) + 1; node <= Math.floor(progress.points / 10); node++) {
    if (progress.nodes.includes(node)) continue;
    const rewards = definitions.rewards;
    const reward = rewards[String(node) as keyof typeof rewards];
    if (!reward || reward["1"] === 0) continue;
    progress.nodes.push(node);
    if (reward["1"] === 1 && "3" in reward && typeof reward["3"] === "number") score += reward["3"];
    if (reward["1"] === 2 && "3" in reward && typeof reward["3"] === "string") progress.unlocks.push(reward["3"]);
  }
  return score;
}

export function startSeasons() {
  const seasons = emptySeasons();
  const score = creditSeason(seasons, "spring", 7, 666) + creditSeason(seasons, "summer", 7, 666);
  return { seasons, score };
}
