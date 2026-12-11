import source from "./objects.json" with { type: "json" };

export type MapObject = {
  profile: Record<string, string>;
  [field: string]: string | number | Record<string, string>;
};

// The build script validates binary overrides and referenced card targets once.
export const mapObjects = source as unknown as {
  version: string;
  sourceSha256: string;
  units: Record<string, MapObject>;
  items: Record<string, MapObject>;
  abilities: Record<string, MapObject>;
  cards: { id: string; rarity: string; unitId: string; name: string }[];
};

export const mapVersion = mapObjects.version;
export const cardPools = Object.fromEntries(["N", "R", "SR", "SSR"].map(rarity =>
  [rarity, mapObjects.cards.filter(card => card.rarity === rarity).map(card => card.id)]));

export const legacyCardIds: Readonly<Record<string, string>> = {
  i501: "i615", i505: "i612",
  i601: "i651", i602: "i652", i603: "i653", i604: "i654", i605: "i655",
  i606: "i656", i607: "i657", i608: "i658", i609: "i659",
};

export function objectName(object: MapObject) {
  return object.profile.Name.replace(/\|c[0-9a-fA-F]{8}|\|r/g, "").split("|n")[0].replace(/^"|"$/g, "");
}
