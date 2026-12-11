// Structural packaging gate; behavioral acceptance remains separate.
import assert from "node:assert/strict";
import { readFile, access } from "node:fs/promises";
import { mapObjects } from "../src/game/v17/catalog.ts";
import { cards, cardTemplates, items, recipes, openingChoices, workerTowers, ordinaryGoods,
  qualificationChains } from "../src/game/m2/content.ts";
import { weapons } from "../src/game/m2/combat.ts";
import bindings from "../src/assets/m2/bindings.json" with { type: "json" };
import models from "../src/assets/m2/models.json" with { type: "json" };
import ground from "../src/assets/m2/ground-items.json" with { type: "json" };
import portraits from "../src/assets/m2/portraits.json" with { type: "json" };
import { m3ContentVersion, m3ConfigVersion } from "../src/game/m2/m3-version.ts";

assert.equal(m3ContentVersion, "td3-17.2.6");
assert.equal(mapObjects.version, "17.2.6");
assert.equal(cards.size, 110);
assert.deepEqual([...cards.keys()].sort(), mapObjects.cards.map(card => card.id).sort());
for (const source of mapObjects.cards) {
  const card = cards.get(source.id);
  assert.equal(card.root, source.unitId, source.id);
  assert.equal(card.rarity, source.rarity, source.id);
  const ability = String(mapObjects.items[source.id].abilList);
  assert.equal(String(mapObjects.abilities[ability].UnitID1).split(",")[0], card.root, source.id);
}
assert.equal(new Set(openingChoices).size, 67);
for (const id of openingChoices) assert.equal(cards.get(id).rarity, "SR", id);
assert.equal(qualificationChains.size, 13);
for (const chain of qualificationChains.values()) {
  assert.equal(cardTemplates.get(chain.targetedCard).id, chain.card, chain.id);
  assert.equal(cards.get(chain.card).levels.at(-1).id, chain.requireUnit, chain.id);
}

// Compare against the retained original script, including duplicate components.
const script = await readFile("reference/map-17.2.6/files/scripts/model/item.lua", "utf8");
const block = script.match(/local itemComList\s*=\s*\{([\s\S]*?)\r?\n\}/)[1];
const originalRecipes = block.split(/\r?\n/).map(line =>
  [...line.matchAll(/GetId\(['"](\w{4})['"]\)/g)].map(match => match[1])).filter(row => row.length);
assert.equal(originalRecipes.length, 96);
assert.deepEqual([...recipes], originalRecipes.map(([id, ...materials]) => [id, materials]));
for (const [id, materials] of recipes) {
  assert.ok(items.has(id), id);
  for (const material of materials) assert.ok(items.has(material), `${id}: ${material}`);
}
for (const id of ordinaryGoods.keys()) assert.ok(mapObjects.items[id] && items.has(id), id);

const assets = new Set();
for (const line of [...cards.values(), ...workerTowers.values()]) for (const level of line.levels) {
  assert.ok(weapons[level.id], `${level.id}: weapon`);
  assert.ok(bindings[level.id] && models[bindings[level.id].asset], `${level.id}: model`);
  assets.add(bindings[level.id].asset);
  for (const binding of level.bindings)
    assert.ok(mapObjects.abilities[binding.skillId], `${level.id}: ${binding.skillId}`);
}
const cardAndWorkerAssets = assets.size;
for (const [id, binding] of Object.entries(bindings)) {
  assert.ok(models[binding.asset], `${id}: ${binding.asset}`);
  assets.add(binding.asset);
}
for (const entry of [...Object.values(ground.items), ...Object.values(portraits)]) {
  assert.ok(models[entry.asset], entry.asset);
  assets.add(entry.asset);
}
assert.ok(models[ground.asset], ground.asset);
assets.add(ground.asset);
for (const asset of assets) for (const child of Object.values(models[asset].dependencies ?? {})) {
  assert.ok(models[child], `${asset}: ${child}`);
  assets.add(child);
}
await Promise.all([...assets].flatMap(asset => [
  access(`src/assets/m2/${asset}/model.mdx`),
  ...Object.values(models[asset].textures).map(texture => access(`src/assets/m2/${asset}/${texture.file}`)),
]));
console.log(JSON.stringify({ contentVersion: m3ContentVersion, configurationVersion: m3ConfigVersion,
  structuralCheck: "passed", runtimeBehaviorTested: false,
  counts: { cards: cards.size, openingChoices: openingChoices.length, qualifications: qualificationChains.size,
    items: items.size, recipes: recipes.size, cardAndWorkerAssets, runtimeModels: assets.size },
  sources: ["src/game/v17/objects.json", "reference/map-17.2.6/files/scripts/model/item.lua"],
  deferredMissingResources: "docs/m3-asset-substitutions.md" }, null, 2));
