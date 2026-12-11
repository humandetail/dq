// Preserve the map's lightning definitions and resolve their original BLPs.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { crc32, deflateSync } from 'node:zlib';
import { decodeBLP, getBLPImageData } from 'war3-model';

const source = 'reference/map-17.2.6/files';
const output = 'src/assets/m2/lightning';
mkdirSync(output, { recursive: true });
const rows = new Map();
let x = 0, y = 0;
for (const line of readFileSync(`${source}/splats/lightningdata.slk`, 'latin1').split(/\r?\n/)) {
  if (!line.startsWith('C;')) continue;
  for (const field of line.match(/(?:[^;"\n]|"(?:[^"]|"")*")+/g).slice(1)) {
    if (field.startsWith('X')) x = Number(field.slice(1));
    else if (field.startsWith('Y')) y = Number(field.slice(1));
    else if (field.startsWith('K')) {
      if (!rows.has(y)) rows.set(y, {});
      rows.get(y)[x] = field[1] === '"' ? field.slice(2, -1).replaceAll('""', '"') : Number(field.slice(1));
    }
  }
}
function chunk(type, data) {
  const bytes = Buffer.alloc(data.length + 12);
  bytes.writeUInt32BE(data.length); bytes.write(type, 4); data.copy(bytes, 8);
  bytes.writeUInt32BE(crc32(bytes.subarray(4, -4)), bytes.length - 4);
  return bytes;
}
const result = {}, header = rows.get(1);
for (const [index, values] of rows) {
  if (index === 1) continue;
  const entry = Object.fromEntries(Object.entries(values).map(([column, value]) => [header[column], value]));
  const original = `${entry.Dir}/${entry.file}`.replaceAll('\\', '/').replaceAll('//', '/').toLowerCase();
  const path = [`${source}/${original}`, `reference/warcraft-client/files/${original}`].find(existsSync);
  if (!path) throw Error(`Missing lightning texture: ${original}`);
  const bytes = readFileSync(path), sha256 = createHash('sha256').update(bytes).digest('hex');
  const filename = `${sha256.slice(0, 20)}.png`;
  if (!existsSync(`${output}/${filename}`)) {
    const pixels = getBLPImageData(decodeBLP(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)), 0);
    const scanlines = Buffer.alloc((pixels.width * 4 + 1) * pixels.height);
    for (let row = 0; row < pixels.height; row++)
      scanlines.set(pixels.data.subarray(row * pixels.width * 4, (row + 1) * pixels.width * 4), row * (pixels.width * 4 + 1) + 1);
    const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(pixels.width); ihdr.writeUInt32BE(pixels.height, 4); ihdr[8] = 8; ihdr[9] = 6;
    writeFileSync(`${output}/${filename}`, Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),
      chunk('IHDR', ihdr), chunk('IDAT', deflateSync(scanlines)), chunk('IEND', Buffer.alloc(0))]));
  }
  result[entry.Name] = { ...entry, original, source: path, sha256, texture: filename };
}
writeFileSync(`${output}/index.json`, JSON.stringify(result, null, 2) + '\n');
console.log(JSON.stringify({ definitions: Object.keys(result).length, textures: new Set(Object.values(result).map(row => row.texture)).size }));
