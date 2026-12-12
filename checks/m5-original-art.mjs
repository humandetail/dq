// Run with the local 17.2.6 map and Warcraft client extraction indexes.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { mapObjects } from '../src/game/v17/catalog.ts';
import bindings from '../src/assets/m2/bindings.json' with { type: 'json' };
import models from '../src/assets/m2/models.json' with { type: 'json' };
import ground from '../src/assets/m2/ground-items.json' with { type: 'json' };
import icons from '../src/assets/original-icons/index.json' with { type: 'json' };

const files = {};
for (const source of ['warcraft-client', 'map-17.2.6']) {
  const index = JSON.parse(readFileSync(`reference/${source}/index.json`, 'utf8'));
  Object.assign(files, index.files);
}
const missing = new Map();
const images = new Set();
let matchedIcons = 0;
for (const group of [mapObjects.units, mapObjects.items, mapObjects.abilities]) {
  for (const [id, object] of Object.entries(group)) {
    for (const [field, value] of Object.entries(object.profile)) {
      if (!/^(art|researchart|buffart)$/i.test(field)) continue;
      const path = value.split(',')[0].trim().toLowerCase().replaceAll('\\', '/');
      if (!path || path === '_') continue;
      const button = path.startsWith('btn') ? path : 'btn' + path;
      const source = files[path] ?? files[path.replace(/\.tga$/, '.blp')] ??
        files[path + '.blp'] ?? files[`replaceabletextures/commandbuttons/${button}.blp`];
      if (!source) {
        missing.set(id, path);
        continue;
      }
      const kind = field.toLowerCase() === 'researchart' ? 'learn' : 'default';
      const filename = icons[id]?.[kind];
      assert.equal(filename, 'wc3-' + source.sha256.slice(0, 20) + '.png', id + '.' + field);
      images.add(filename);
      matchedIcons++;
    }
  }
}
for (const filename of images) {
  const bytes = readFileSync(`src/assets/original-icons/${filename}`);
  assert.equal(bytes.toString('ascii', 1, 4), 'PNG', filename);
}
const exceptions = new Map([['R631', 'g573.blp'], ['S516', 'qiongmei.blp']]);
for (let i = 511; i <= 522; i++) exceptions.set('J' + i, 'itemicon/2102.blp');
assert.deepEqual(missing, exceptions);

// These files require MDL conversion, a tileset texture, or a documented
// particle/attachment repair in tools/import-original-assets.mjs.
const converted = new Set(['H001', 'mw04', 'mw14', 'G115', 'q074']);
const checked = new Set();
let units = 0;
for (const [id, unit] of Object.entries(mapObjects.units)) {
  if (!bindings[id]) continue;
  const {asset, original} = bindings[id];
  const path = unit.file.toLowerCase().replaceAll('\\', '/').replace(/\.md[lx]$/, '');
  assert.equal(original.toLowerCase().replaceAll('\\', '/').replace(/\.md[lx]$/, ''), path, id);
  const source = files[path + '.mdx'] ?? files[path + '.mdl'];
  if (id === 'g016') {
    assert.equal(source, undefined);
    assert.equal(asset, bindings.w001.asset);
    continue;
  }
  const model = models[asset];
  if (!converted.has(id)) assert.equal(model.mdxSha256, source.sha256, id);
  units++;
  if (checked.has(asset)) continue;
  checked.add(asset);
  const bytes = readFileSync(`src/assets/m2/${asset}/model.mdx`);
  assert.equal(createHash('sha256').update(bytes).digest('hex'), model.mdxSha256, asset);
  for (const [name, child] of Object.entries(model.dependencies ?? {})) {
    const key = name.toLowerCase().replaceAll('\\', '/').replace(/\.mdl$/, '.mdx');
    assert.equal(models[child].mdxSha256, files[key].sha256, name);
  }
  for (const [name, texture] of Object.entries(model.textures)) {
    const key = name.toLowerCase().replaceAll('\\', '/');
    if (key.endsWith('.tga') && texture.file.endsWith('.png')) continue;
    assert.equal(texture.sha256, files[key].sha256, id + ' ' + name);
  }
}
for (const [id, entry] of Object.entries(ground.items)) {
  const source = mapObjects.items[id].file.toLowerCase().replaceAll('\\', '/').replace(/\.mdl$/, '.mdx');
  assert.equal(models[entry.asset].mdxSha256, files[source].sha256, id);
  assert.equal(entry.asset, bindings['ground-' + id].asset, id);
}
console.log({ groundModels: Object.keys(ground.items).length, matchedIcons, iconFiles: images.size, missingIcons: missing.size, units, converted: converted.size, uniqueModels: checked.size });
