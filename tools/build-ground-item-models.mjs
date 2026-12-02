import assert from 'node:assert/strict';
import { readFile, writeFile } from 'node:fs/promises';
import { items, cardTemplates } from '../src/game/m2/content.ts';
import { eventBoxes } from '../src/game/m2/event-boxes.ts';
import source from '../reference/map-6.25/units_itemdata.json' with { type: 'json' };
import manifest from '../src/assets/m2/models.json' with { type: 'json' };

const [asset] = Object.entries(manifest).find(([, model]) => model.libraryName === 'dragonsoulchest');
const modelBindings = JSON.parse(await readFile(new URL('../src/assets/m2/bindings.json', import.meta.url)));
const rows = new Map(source.map(row => [row.itemID, row]));
const ids = [...new Set([...items.keys(), ...cardTemplates.keys(), ...eventBoxes.keys()])].sort();
const bindings = Object.fromEntries(ids.map(id => {
  const row = rows.get(id);
  assert.ok(row?.file && typeof row.scale === 'number', id);
  const key = `ground-${id}`;
  modelBindings[key] ??= { asset, original: row.file, size: .5 * row.scale };
  return [id, { asset: modelBindings[key].asset, original: row.file, size: .5 * row.scale }];
}));
await writeFile(new URL('../src/assets/m2/bindings.json', import.meta.url), JSON.stringify(modelBindings, null, 2) + '\n');
await writeFile(new URL('../src/assets/m2/ground-items.json', import.meta.url),
  JSON.stringify({ asset, items: bindings }, null, 2) + '\n');
console.log(`Registered ${ids.length} ground item and card models`);
