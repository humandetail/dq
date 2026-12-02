import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { ModelRenderer, parseMDX } from 'war3-model';
import { sampleM2Lighting } from '../src/m2-lighting.ts';
import source from '../src/assets/m2/lighting.json' with { type: 'json' };

test('DNC uses the existing simulated day clock and original distinct ambient intensities', () => {
  assert.equal(sampleM2Lighting(0).timeOfDay, 6);
  assert.equal(sampleM2Lighting(120000).timeOfDay, 18);
  assert.deepEqual(sampleM2Lighting(240000), sampleM2Lighting(0));
  assert.deepEqual(sampleM2Lighting(180000).unit.color, source.unit.color[0].value);
  assert.ok(sampleM2Lighting(180000).unit.color[2] > sampleM2Lighting(180000).unit.color[0]);
  assert.ok(Math.abs(sampleM2Lighting(0).terrain.ambientIntensity - .2) < 1e-7);
  assert.ok(Math.abs(sampleM2Lighting(0).unit.ambientIntensity - .3) < 1e-7);
});

test('exported source Hermite lighting agrees with the pinned MDX interpolator', () => {
  const bytes = readFileSync(new URL('../src/assets/m2/map625-024a6e176703849e/model.mdx', import.meta.url));
  const renderer = new ModelRenderer(parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)));
  renderer.rendererData.animationInfo = { Interval: source.unit.interval };
  for (const time of [0, 4321, 60000, 119999, 120000, 133333, 159777, 180000, 239999]) {
    const sample = sampleM2Lighting(time);
    renderer.rendererData.frame = sample.frame;
    for (const kind of ['terrain', 'unit']) for (const property of ['color', 'ambientColor']) {
      const track = { LineType: 2, GlobalSeqId: null, Keys: source[kind][property].map(key =>
        ({ Frame: key.frame, Vector: key.value, InTan: key.in, OutTan: key.out })) };
      const expected = renderer.interp.vec3(new Float32Array(3), track);
      sample[kind][property].forEach((value, axis) => assert.ok(Math.abs(value - expected[axis]) < 1e-6));
    }
  }
});
