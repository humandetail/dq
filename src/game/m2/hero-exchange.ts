import target from "../../../docs/m3-configuration.json" with { type: "json" };
import { cardTemplates } from "./content.ts";

const { mall, score } = target.heroExchanges;
export const mallHeroLimit = (wave: number) => wave < 36 ? mall.sharedLimit : wave < 41 ? mall.sharedLimitFromWave36 : mall.sharedLimitFromWave41;

const offers = new Map([
  ...Object.entries(mall.offers).map(([id, offer]) => [id, { card: offer.card, cost: 0 }] as const),
  ...Object.entries(score.offers).map(([id, offer]) => [id, { card: offer.card, cost: offer.score }] as const),
  ["i544", { card: "i544", cost: 100 }],
]);
export const heroExchangeOffers = new Map([...offers].filter(([, offer]) => cardTemplates.has(offer.card)));

// The platform normally supplies WeekSSR. Local games advance on Mondays at UTC+8.
export const weeklyHeroes = ["i507", "i511", "i512", "i509", "i503", "i510", "i501",
  "i508", "i504", "i506", "i502", "i505", "i513", "i514"];

export function weeklyHero(now: number) {
  const weeks = Math.floor((now - Date.UTC(1970, 0, 4, 16)) / 604800000);
  return weeklyHeroes[weeks % weeklyHeroes.length];
}
