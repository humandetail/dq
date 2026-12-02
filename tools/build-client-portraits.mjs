import { readFileSync, readdirSync, writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { execFileSync } from 'node:child_process';
import { parseMDX } from 'war3-model';
import { towerLevels, cards, beastmasterHawks, beastmasterBoars } from '../src/game/m2/content.ts';
import { appearanceChoices } from '../src/game/m2/appearance.ts';
import { challengeTemplates } from '../src/game/m2/shops.ts';

const json = file => JSON.parse(readFileSync(file, 'utf8'));
const mapDirectory = process.argv[2];
const client = process.argv[3] ?? 'reference/warcraft-client';
const root = join(mapDirectory, '原始路径');
const bindings = json('src/assets/m2/bindings.json');
const ids = [...new Set([...towerLevels.keys(), ...[...cards.values()].flatMap(card => card.forms.map(form => form.id).filter(Boolean)),
  ...Object.keys(json('src/game/m2/original-unit-names.json')), ...challengeTemplates.map(template => template.unitId),
  ...appearanceChoices.filter(choice => choice.slot === 'worker').map(choice => choice.unitId),
  'w001', 'nsha', 'e008', 'e009', 'b116', 'b138', ...beastmasterHawks, ...beastmasterBoars])].filter(id => bindings[id]).sort();
const files = new Map(Object.keys(json(`${client}/index.json`).files).filter(path => !path.startsWith('locales/'))
  .map(path => [path, join(client, 'files', path)]));
for (const entry of readdirSync(root, { recursive: true, withFileTypes: true }).filter(entry => entry.isFile())) {
  const path = join(entry.parentPath, entry.name);
  files.set(path.slice(root.length + 1).toLowerCase(), path);
}
const candidates = {}, portraits = {};
for (const id of ids) {
  const binding = bindings[id];
  const original = binding.original.replaceAll('\\', '/').toLowerCase().replace(/\.(mdl|mdx)$/, '') + '_portrait.mdx';
  const dedicated = files.get(original);
  if (dedicated) {
    const bytes = readFileSync(dedicated);
    const model = parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
    if (model.Cameras.length) {
      candidates[`portrait-${id}`] = { original, asset: binding.asset };
      portraits[id] = { asset: binding.asset, source: 'static-icon', reason: 'dedicated portrait pending import' };
      continue;
    }
  }
  const bytes = readFileSync(`src/assets/m2/${binding.asset}/model.mdx`);
  const model = parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
  portraits[id] = model.Cameras.length ? { asset: binding.asset, source: 'model-camera' } :
    { asset: binding.asset, source: 'static-icon', reason: '原模型无专用头像文件或内置相机' };
}
writeFileSync('src/assets/m2/portraits.json', JSON.stringify(portraits, null, 2) + '\n');
const temporary = mkdtempSync(join(tmpdir(), 'td3-portraits-'));
try {
  const filename = join(temporary, 'candidates.json');
  writeFileSync(filename, JSON.stringify(candidates));
  execFileSync(process.execPath, ['tools/import-original-assets.mjs', mapDirectory, client,
    `--only=${Object.keys(candidates).join(',')}`, `--portraits=${filename}`, '--report=docs/client-parity-portraits.json'], { stdio: 'inherit' });
} finally {
  rmSync(temporary, { recursive: true });
}
