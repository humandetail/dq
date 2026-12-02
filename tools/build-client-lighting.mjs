import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { Quaternion, Vector3 } from 'three';
import { parseMDX } from 'war3-model';

const output = {}, sources = {};
for (const kind of ['terrain', 'unit']) {
  const path = `reference/warcraft-client/files/environment/dnc/dnclordaeron/dnclordaeron${kind}/dnclordaeron${kind}.mdx`;
  const bytes = readFileSync(path);
  const model = parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
  assert.equal(model.Lights.length, 1);
  const light = model.Lights[0];
  assert.equal(light.LightType, 1);
  assert.equal(light.Parent, null);
  assert.equal(light.Rotation.Keys.length, 1);
  assert.equal(typeof light.Intensity, 'number');
  assert.equal(typeof light.AmbIntensity, 'number');
  const direction = new Vector3(0, 0, 1).applyQuaternion(new Quaternion(...light.Rotation.Keys[0].Vector)).normalize();
  // MDX colors are BGR; the renderer's parsed Light tracks retain that order.
  const tracks = {};
  for (const [property, track] of [['color', light.Color], ['ambientColor', light.AmbColor]]) {
    assert.equal(track.LineType, 2);
    assert.equal(track.GlobalSeqId, null);
    tracks[property] = track.Keys.map(key => ({ frame: key.Frame, value: [...key.Vector].reverse(),
      in: [...key.InTan].reverse(), out: [...key.OutTan].reverse() }));
  }
  output[kind] = { interval: [...model.Sequences[0].Interval],
    direction: [direction.x, direction.z, -direction.y], intensity: light.Intensity,
    ambientIntensity: light.AmbIntensity, ...tracks };
  sources[kind] = { path, sha256: createHash('sha256').update(bytes).digest('hex'),
    node: light.Name, lightType: light.LightType, colorEncoding: 'BGR converted to RGB',
    rotation: [...light.Rotation.Keys[0].Vector], nativeDirectionAxis: '+Z' };
}
writeFileSync('src/assets/m2/lighting.json', JSON.stringify(output, null, 2) + '\n');
writeFileSync('docs/client-parity-lighting.json', JSON.stringify({
  sources, script: { path: 'reference/map-6.25/main.readable.lua',
    disassemblySha256: createHash('sha256').update(readFileSync('reference/map-6.25/main.disasm')).digest('hex'),
    dayNightModelsLine: 141432, timeOfDayLine: 141450, timeScaleLine: 141454 },
  clock: { startsAtHour: 6, dayDurationMs: 240000, source: 'docs/rules/night-state-and-regeneration.md' },
  bakedShadow: { file: 'war3map.shd', mpqBlock: 263, bytes: 147456, dimensions: [384, 384], nonzeroBytes: 0,
    mapSha256: '835745bd1d65bfff759a715deb59fee8bed3eff341de66403e8ddb44ff0f438a',
    sha256: '8123c216413f82bbaa0339c27a43d9822c2a043e20662b27c97874429b996e9a', imported: false,
    reason: 'Original MPQ entry exists but contains no baked shadow values.' },
  renderer: { library: 'war3-model@4.0.1', originalSD: 'No lighting; setLightColor/setLightPosition only affect HD.',
    adaptation: 'SD directional Lambert plus source ambient, skinned normals, original Unshaded layers unchanged.',
    pendingClientComparison: ['DNC clock frame phase and light direction convention', 'Exact color response/exposure against Warcraft III',
      'PRE2/ribbon lighting remains the original library behavior; particle lighting is not claimed equivalent.'] },
}, null, 2) + '\n');
console.log('Exported two original DNC light tracks; no MDX geometry, textures, or audio.');
