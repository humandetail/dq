import type { Action, Match } from "./match.ts";
import { map } from "./map.ts";

// Only the active player's personal fields are exposed to the existing rules.
// Towers, equipped gear, enemies, timer queue and entity IDs stay in one world.
const personal = [
  "worker", "workerHidden", "welfareGoldClaimed", "killScore", "forgedSwords", "approach", "workerSharing", "workerBenefitReadyUs", "lastWorkerBenefit",
  "workerWeakUntilUs", "circlePoint", "circleReadyUs", "circleWeakUntilUs", "saleReadyUs",
  "gold", "lumber", "lumberMill", "population", "populationLimit", "playerOrders", "unitStances",
  "cards", "books", "openingCard", "openingCandidates", "openingChoicesUnlocked", "waveRewardSlots",
  "talent", "luckLevel", "blackWeights", "bookRestock", "shopRestock", "kills", "spentKills",
  "itemRewardClaims", "ownedChoiceClaims", "transmuteReadyUs",
  "forgingTokens", "forgingPurchases", "chestReadyUs", "openedChests", "knifeUpgradePurchased",
  "awakeningPurchases", "scepterStonePurchases", "snowDuration",
  "activityScore", "fragments", "eventScore", "spentScore", "scoreHeroClaimed", "scoreShopClaimed",
  "mallHeroClaims", "eventBoxReadyUs", "appearance", "progression", "seasons", "seasonScore",
] as const satisfies readonly (keyof Match)[];

export type Partner = Pick<Match, typeof personal[number] | "inventory">;

function copyFields<K extends keyof Partner>(to: Partner, from: Partner, key: K) {
  to[key] = from[key];
}

function playerFields(state: Match) {
  const player = {} as Partner;
  for (const key of personal) copyFields(player, state, key);
  player.inventory = state.inventory!.filter(item => !item.towerId);
  return player;
}

export function pairPlayers(host: Match, guest: Match) {
  guest.worker = { x: host.worker.x + 96, y: host.worker.y };
  guest.circlePoint = { x: map.energyCircle.x + 96, y: map.energyCircle.y };
  for (const item of guest.inventory!) {
    item.id = host.nextId++;
    item.point = { ...(item.towerId === 0 ? guest.circlePoint : guest.worker) };
  }
  for (const card of guest.cards) card.id = host.nextId++;
  for (const book of guest.books ?? []) book.id = host.nextId++;
  host.seat = 0;
  host.partner = playerFields(guest);
}

export function swapPlayer(state: Match) {
  const other = state.partner!;
  state.partner = playerFields(state);
  for (const key of personal) copyFields(state, other, key);
  state.inventory = [...other.inventory!, ...state.inventory!.filter(item => item.towerId)];
  state.seat = state.seat === 0 ? 1 : 0;
}

export function guestView(state: Match) {
  const view = { ...state };
  swapPlayer(view);
  return view;
}

export function seatOf(state: Match, id: number | undefined): 0 | 1 {
  if (!id || id < 0) return state.seat ?? 0;
  const unit = state.summons?.find(unit => unit.id === id);
  const owner = unit?.summon?.ownerId ?? id;
  return state.structures.find(tower => tower.id === owner)?.seat ?? 0;
}

export function ownsOrder(state: Match, action: Action) {
  if ("towerId" in action && action.towerId && seatOf(state, action.towerId) !== state.seat) return false;
  if ("unitId" in action && typeof action.unitId === "number" && seatOf(state, action.unitId) !== state.seat) return false;
  if ("itemId" in action && typeof action.itemId === "number") {
    const item = state.inventory!.find(entry => entry.id === action.itemId);
    if (item?.towerId && seatOf(state, item.towerId) !== state.seat) return false;
  }
  if (action.type === "use-item" && action.targetId && state.structures.some(t => t.id === action.targetId))
    return seatOf(state, action.targetId) === state.seat;
  return true;
}
