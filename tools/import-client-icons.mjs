// Resolve map object icon fields against map imports first, then the client.
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, extname } from 'node:path';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { crc32, deflateSync } from 'node:zlib';
import { decodeBLP, getBLPImageData } from 'war3-model';
const client = process.argv[3] ?? 'reference/warcraft-client';
const option = name => process.argv.find(argument => argument.startsWith(`--${name}=`))?.slice(name.length + 3);
const map = option('source-root') ?? join(process.argv[2], '原始路径');
const selectedIds = option('only')?.split(',');
const reportPath = option('report') ?? 'docs/warcraft-client-icons.json';
const root = 'src/assets/original-icons';
const json = path => JSON.parse(readFileSync(path, 'utf8'));
const index = json(`${root}/index.json`);
const files = new Map();
for (const path of Object.keys(json(`${client}/index.json`).files)) {
  if (!path.startsWith('locales/')) files.set(path.toLowerCase(), join(client, 'files', path));
}
for (const path of readdirSync(map, { recursive: true, withFileTypes: true }).filter(p => p.isFile())) {
  const full = join(path.parentPath, path.name);
  files.set(full.slice(map.length + 1).toLowerCase(), full);
}
const objects = new Map();
if (option("catalog")) {
  const catalog = json(option("catalog"));
  for (const group of ["units", "items", "abilities"]) {
    for (const [id, value] of Object.entries(catalog[group])) {
      objects.set(id, Object.fromEntries(Object.entries(value.profile).map(([key, text]) => [key.toLowerCase(), String(text)])));
    }
  }
}
if (!option("catalog")) {
for (const name of readdirSync('reference/map-6.25').filter(name => name.endsWith('strings.txt'))) {
  let current;
  for (const line of readFileSync(`reference/map-6.25/${name}`, 'utf8').split(/\r?\n/)) {
    const section = /^\[(.+)\]$/.exec(line);
    if (section) { current = section[1]; if (!objects.has(current)) objects.set(current, {}); }
    const pair = /^(Art|ResearchArt|Buffart)=(.*)$/i.exec(line);
    if (current && pair) objects.get(current)[pair[1].toLowerCase()] = pair[2];
  }
}
for (const [name, keys] of [['w3u', { uico: 'art' }], ['w3t', { iico: 'art' }], ['w3a', { aart: 'art', arar: 'researchart' }]]) {
  for (const row of json(`reference/map-6.25/war3map.${name}.json`)) {
    const id = row.new.includes('\0') ? row.old : row.new;
    const object = { ...objects.get(row.old), ...objects.get(id) };
    for (const mod of row.mods) if (keys[mod.key]) object[keys[mod.key]] = mod.value;
    objects.set(id, object);
  }
}
}
function chunk(type, data) {
  const out = Buffer.alloc(data.length + 12); out.writeUInt32BE(data.length); out.write(type, 4); data.copy(out, 8);
  out.writeUInt32BE(crc32(out.subarray(4, -4)), out.length - 4); return out;
}
const converted = new Map(), report = [];
for (const [id, object] of objects) {
  if (selectedIds && !selectedIds.includes(id)) continue;
  for (const [field, kind] of [['art', 'default'], ['researchart', 'learn'], ['buffart', 'default']]) {
    if (!object[field] || object[field] === '_') continue;
    const original = object[field].split(',')[0].trim();
    if (!original) continue;
    const key = original.replaceAll('\\', '/').toLowerCase();
    const source = files.get(key) ?? files.get(key.replace(/\.tga$/, '.blp')) ??
      (!extname(key) ? files.get(`${key}.blp`) ?? files.get(`replaceabletextures/commandbuttons/${key.startsWith('btn') ? key : 'btn' + key}.blp`) : undefined);
    if (!source) { report.push({ id, kind, original, status: 'missing' }); continue; }
    if (!converted.has(source)) {
      const bytes = readFileSync(source);
      const filename = `wc3-${createHash('sha256').update(bytes).digest('hex').slice(0, 20)}.png`;
      if (extname(source).toLowerCase() === '.tga') execFileSync('sips', ['-s', 'format', 'png', source, '--out', `${root}/${filename}`]);
      else {
        const pixels = getBLPImageData(decodeBLP(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)), 0);
        const {width, height, data} = pixels;
        const scanlines = Buffer.alloc((width * 4 + 1) * height);
        for (let row = 0; row < height; row++) scanlines.set(data.subarray(row * width * 4, (row + 1) * width * 4), row * (width * 4 + 1) + 1);
        const header = Buffer.alloc(13); header.writeUInt32BE(width); header.writeUInt32BE(height, 4); header[8] = 8; header[9] = 6;
        writeFileSync(`${root}/${filename}`, Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]), chunk('IHDR', header), chunk('IDAT', deflateSync(scanlines)), chunk('IEND', Buffer.alloc(0))]));
      }
      converted.set(source, filename);
    }
    index[id] ??= { default: converted.get(source) };
    index[id][kind] = converted.get(source);
    report.push({ id, kind, original, file: converted.get(source), status: 'imported' });
  }
}
writeFileSync(`${root}/index.json`, JSON.stringify(index, null, 2) + '\n');
writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n');
console.log('Icon files:', converted.size, 'object fields:', report.filter(r => r.status === 'imported').length, 'missing:', report.filter(r => r.status === 'missing').length);
