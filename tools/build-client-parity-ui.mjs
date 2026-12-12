// Rebuild only the current enemy names and the client command icons.
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { crc32, deflateSync } from 'node:zlib';
import { decodeBLP, getBLPImageData } from 'war3-model';

const json = path => JSON.parse(readFileSync(path, 'utf8'));
const source = 'reference/map-6.25';
const names = new Map();
for (const filename of readdirSync(source).filter(name => name.endsWith('unitstrings.txt'))) {
  let id;
  for (const line of readFileSync(`${source}/${filename}`, 'utf8').split(/\r?\n/)) {
    if (line.startsWith('[')) id = line.slice(1, -1);
    else if (line.startsWith('Name=')) names.set(id, line.slice(5));
  }
}
for (const row of json(`${source}/war3map.w3u.json`)) {
  const id = row.new.includes('\0') ? row.old : row.new;
  for (const mod of row.mods) if (mod.key === 'unam') names.set(id, mod.value);
}
const ids = [...new Set([...json('docs/rules/waves-data.json').waves.map(row => row.unitId),
  'm998', 'm999', ...Object.keys(json('docs/rules/enemy-ability-coverage.json').templates)])].sort();
const visibleNames = Object.fromEntries(ids.map(id => {
  if (!names.has(id)) throw new Error(`Missing original unit name: ${id}`);
  return [id, names.get(id).replace(/\|c[0-9a-f]{8}|\|r/gi, '')];
}));
writeFileSync('src/game/m2/original-unit-names.json', JSON.stringify(visibleNames, null, 2) + '\n');

function chunk(type, data) {
  const bytes = Buffer.alloc(data.length + 12);
  bytes.writeUInt32BE(data.length);
  bytes.write(type, 4);
  data.copy(bytes, 8);
  bytes.writeUInt32BE(crc32(bytes.subarray(4, -4)), bytes.length - 4);
  return bytes;
}
const client = process.argv[2] ?? 'reference/warcraft-client';
const icons = {};
// units/commandfunc.txt resolves these Art keys through UI/war3skins.txt.
const commands = {
  move: 'Move', attack: 'Attack', stop: 'Stop', hold: 'HoldPosition', patrol: 'Patrol',
  build: 'BasicStruct', cancel: 'Cancel', learn: 'Skillz',
  // Web navigation has no native command. Use client art for these entry points.
  shop: 'Marketplace', codex: 'SpellBookBLS', combine: 'Forge',
};
for (const [id, name] of Object.entries(commands)) {
  const original = `replaceabletextures/commandbuttons/btn${name.toLowerCase()}.blp`;
  const bytes = readFileSync(`${client}/files/${original}`);
  const { width, height, data } = getBLPImageData(decodeBLP(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)), 0);
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 6;
  const scanlines = Buffer.alloc((width * 4 + 1) * height);
  for (let y = 0; y < height; y++) scanlines.set(data.subarray(y * width * 4, (y + 1) * width * 4), y * (width * 4 + 1) + 1);
  const destination = `src/assets/original-map/ui/command-${id}.png`;
  writeFileSync(destination, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', header), chunk('IDAT', deflateSync(scanlines)), chunk('IEND', Buffer.alloc(0))]));
  icons[id] = { original, sha256: createHash('sha256').update(bytes).digest('hex'), destination };
}
writeFileSync('docs/client-parity-ui-resources.json', JSON.stringify({
  nameSources: ['reference/map-6.25/*unitstrings.txt', 'reference/map-6.25/war3map.w3u.json'],
  nameScope: 'mainline, welfare and runtime enemy ability templates', nameCount: ids.length,
  commandSources: ['units/commandfunc.txt', 'ui/war3skins.txt'], icons,
}, null, 2) + '\n');
console.log(`${ids.length} original names and ${Object.keys(icons).length} command icons rebuilt.`);
