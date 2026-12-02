import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { crc32, deflateSync } from 'node:zlib';
import { decodeBLP, getBLPImageData } from 'war3-model';

const json = path => JSON.parse(readFileSync(path, 'utf8'));
const sourceFile = 'reference/map-6.25/units_unitui.json';
const movementFile = 'reference/map-6.25/units_unitdata.json';
const overridesFile = 'reference/map-6.25/war3map.w3u.json';
const movement = new Map(json(movementFile).map(row => [row.unitID, row]));
const rows = new Map(json(sourceFile).map(row => [row.unitUIID, { ...movement.get(row.unitUIID), ...row }]));
// Original UnitMetaData.slk IDs, not guessed object field names.
const fields = { umdl: 'file', usca: 'modelScale', ussc: 'scale', ushu: 'unitShadow',
  ushh: 'shadowH', ushw: 'shadowW', ushx: 'shadowX', ushy: 'shadowY', ushb: 'buildingShadow', umvh: 'moveHeight', umvt: 'movetp' };
for (const unit of json(overridesFile)) {
  const id = unit.new.includes('\0') ? unit.old : unit.new;
  const row = { ...rows.get(unit.old), ...rows.get(id) };
  for (const mod of unit.mods) if (fields[mod.key]) row[fields[mod.key]] = mod.value;
  rows.set(id, row);
}
const bindings = json('src/assets/m2/bindings.json');
const manifest = json('src/assets/m2/models.json');
const client = process.argv[2] ?? 'reference/warcraft-client';
const normalize = path => path?.replaceAll('\\', '/').toLowerCase().replace(/\.(mdx|mdl)$/, '');
const visuals = {}, missingOriginal = [], sameBytesAliases = [];
for (const id of Object.keys(json('src/assets/m2/portraits.json'))) {
  const row = rows.get(id);
  if (!row) continue;
  const sourcePath = normalize(row.file), imported = normalize(manifest[bindings[id].asset].original);
  let matches = sourcePath && imported && (sourcePath === imported || !sourcePath.includes('/') && imported.endsWith('/' + sourcePath));
  // LadyVashj and HeroNagaSeawitch are byte-identical originals, deduplicated by the importer.
  const nativeFile = `${client}/files/${sourcePath}.mdx`;
  if (!matches && existsSync(nativeFile) && createHash('sha256').update(readFileSync(nativeFile)).digest('hex') === manifest[bindings[id].asset].mdxSha256) {
    matches = true;
    sameBytesAliases.push({ id, source: sourcePath, imported });
  }
  const entry = visuals[id] = {};
  if (matches && row.modelScale !== undefined) entry.modelScale = row.modelScale;
  else missingOriginal.push(id);
  if (matches && ['fly', 'hover'].includes(row.movetp) && row.moveHeight !== undefined) {
    entry.flyHeight = row.moveHeight;
    entry.movement = row.movetp;
  }
  if (row.scale !== undefined) entry.selectionScale = row.scale;
  if (['Shadow', 'ShadowFlyer'].includes(row.unitShadow)) {
    for (const field of ['shadowW', 'shadowH', 'shadowX', 'shadowY'])
      if (row[field] === undefined) throw new Error(`Missing ${field} for original shadow ${id}`);
    entry.shadow = { type: row.unitShadow, width: row.shadowW, height: row.shadowH, x: row.shadowX, y: row.shadowY };
  }
  if (row.buildingShadow && row.buildingShadow !== '_') entry.buildingShadow = row.buildingShadow;
}
writeFileSync('src/assets/m2/unit-visuals.json', JSON.stringify(visuals, null, 2) + '\n');

function chunk(type, data) {
  const bytes = Buffer.alloc(data.length + 12);
  bytes.writeUInt32BE(data.length); bytes.write(type, 4); data.copy(bytes, 8);
  bytes.writeUInt32BE(crc32(bytes.subarray(4, -4)), bytes.length - 4);
  return bytes;
}
const shadows = {};
for (const type of new Set(Object.values(visuals).flatMap(entry => entry.shadow ? [entry.shadow.type] : []))) {
  const original = `replaceabletextures/shadows/${type.toLowerCase()}.blp`;
  const bytes = readFileSync(`${client}/files/${original}`);
  const { width, height, data } = getBLPImageData(decodeBLP(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)), 0);
  const header = Buffer.alloc(13); header.writeUInt32BE(width); header.writeUInt32BE(height, 4); header[8] = 8; header[9] = 6;
  const scanlines = Buffer.alloc((width * 4 + 1) * height);
  for (let row = 0; row < height; row++) scanlines.set(data.subarray(row * width * 4, (row + 1) * width * 4), row * (width * 4 + 1) + 1);
  const destination = `src/assets/original-map/terrain/${type.toLowerCase()}.png`;
  writeFileSync(destination, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', header),
    chunk('IDAT', deflateSync(scanlines)), chunk('IEND', Buffer.alloc(0))]));
  shadows[type] = { original, sha256: createHash('sha256').update(bytes).digest('hex'), destination };
}
writeFileSync('docs/client-parity-unit-visuals.json', JSON.stringify({
  sources: Object.fromEntries([sourceFile, movementFile, overridesFile].map(path => [path, createHash('sha256').update(readFileSync(path)).digest('hex')])),
  unitCount: Object.keys(visuals).length, nativeScaleCount: Object.values(visuals).filter(row => row.modelScale !== undefined).length,
  unmatchedOriginals: missingOriginal, sameBytesAliases, shadows,
}, null, 2) + '\n');
console.log(`Unit visuals: ${Object.keys(visuals).length}; native model scales: ${Object.values(visuals).filter(row => row.modelScale !== undefined).length}; shadows: ${Object.keys(shadows).length}`);
