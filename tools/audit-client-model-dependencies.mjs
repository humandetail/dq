import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, basename } from 'node:path';
import { createHash } from 'node:crypto';
import { parseMDL, parseMDX } from 'war3-model';

const option = name => process.argv.find(argument => argument.startsWith(`--${name}=`))?.slice(name.length + 3);
const root = option('source-root') ?? join(process.argv[2], '原始路径');
const client = process.argv[3] ?? 'reference/warcraft-client';
const files = new Map(Object.keys(JSON.parse(readFileSync(`${client}/index.json`)).files)
  .filter(path => !path.startsWith('locales/')).map(path => [path, { path: join(client, 'files', path), source: 'client' }]));
for (const entry of readdirSync(root, { recursive: true, withFileTypes: true }).filter(entry => entry.isFile())) {
  const path = join(entry.parentPath, entry.name);
  files.set(path.slice(root.length + 1).toLowerCase(), { path, source: 'map' });
}
const dependencies = {};
function inspect(original) {
  const key = original.replaceAll('\\', '/').toLowerCase().replace(/\.mdl$/, '.mdx');
  if (dependencies[key]) return key;
  let resolved = files.get(key) ?? files.get(key.replace(/\.mdx$/, '.mdl'));
  if (!resolved && !key.includes('/')) {
    const candidates = [...files].filter(([path]) => basename(path).replace(/\.mdl$/, '.mdx') === key);
    if (candidates.length === 1) resolved = candidates[0][1];
  }
  const entry = dependencies[key] = { original, source: resolved?.source, status: resolved ? 'pending' : 'missing', nodes: [] };
  if (!resolved) return key;
  const bytes = readFileSync(resolved.path);
  entry.sha256 = createHash('sha256').update(bytes).digest('hex');
  if (root.endsWith('map-17.2.6/files') && key === 'icebolt.mdx') {
    // Source payload is classic MDX despite its 1300 header; match the importer.
    bytes.writeUInt32LE(800, 12);
    entry.headerAdaptation = '1300 -> 800; classic 28-byte material layers';
  }
  let model;
  try {
    model = bytes.subarray(0, 4).toString() === 'MDLX' ? parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)) : parseMDL(bytes.toString('utf8'));
  } catch (error) {
    entry.status = 'decode-failed';
    entry.error = String(error);
    return key;
  }
  entry.status = 'decoded';
  entry.sequences = model.Sequences.map(sequence => ({ name: sequence.Name, interval: Array.from(sequence.Interval), nonLooping: sequence.NonLooping }));
  for (const [type, nodes] of [['Attachment', model.Attachments], ['ParticleEmitter', model.ParticleEmitters]]) {
    for (const node of nodes ?? []) {
      if (!/\.(mdx|mdl)$/i.test(node.Path ?? '')) continue;
      entry.nodes.push({ type, objectId: node.ObjectId, parentId: node.Parent, path: node.Path, dependency: inspect(node.Path),
        visibility: node.Visibility ?? 1, emissionRate: node.EmissionRate, lifespan: node.LifeSpan,
        initialVelocity: node.InitVelocity, gravity: node.Gravity, longitude: node.Longitude, latitude: node.Latitude });
    }
  }
  return key;
}
const report = JSON.parse(readFileSync(option('bindings-report') ?? 'docs/client-parity-assets.json'));
const bindings = report.bindings.filter(row => row.status === '含独立模型依赖')
  .map(row => ({ id: row.id, model: inspect(row.original) }));
writeFileSync(option('output') ?? 'docs/client-parity-model-dependencies.json', JSON.stringify({
  scope: 'Required nested models only; decoded does not mean imported or rendered', bindings, models: dependencies,
}, null, 2) + '\n');
console.log(`${bindings.length} bindings; ${Object.keys(dependencies).length} parent/child model files; ${Object.values(dependencies).filter(row => row.status !== 'decoded').length} unresolved files.`);
