import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { Matrix4 } from "three";
import { ModelRenderer, parseMDX } from "war3-model";
import { createModelPlayback } from "../src/m2-model-playback.ts";

function asset(id) {
  const bytes = readFileSync(new URL(`../src/assets/m2/${id}/model.mdx`, import.meta.url));
  return parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
}
const pure = "map625-93649e217191b0da-effect";
const wolf = "map625-024a6e176703849e";
const identity = new Matrix4();

test("the previous zero-delta path leaves a real pure-particle asset invisible", () => {
  const model = asset(pure), renderer = new ModelRenderer(model);
  const sequence = model.Sequences.findIndex(clip => clip.Name.trim() === "Stand");
  for (const time of [0, 250, 500, 1000, 2000]) {
    renderer.setSequence(sequence);
    renderer.setFrame(model.Sequences[sequence].Interval[0] + time);
    renderer.update(0);
    assert.equal(renderer.particlesController.emitters.reduce((sum, emitter) => sum + emitter.particles.length, 0), 0);
    assert.ok(renderer.rendererData.globalSequencesFrames.every(value => value === 0));
  }
});

test("pure particles and global sequences advance with game time and remain paused", () => {
  const model = asset(pure), renderer = new ModelRenderer(model), playback = createModelPlayback(renderer, model);
  const sequence = model.Sequences.findIndex(clip => clip.Name.trim() === "Stand");
  const samples = [0, 250, 500, 1000, 2000].map(time => playback.update("one", time, sequence, time, identity, false));
  assert.ok(samples.slice(1).some(value => value.particles > 0));
  assert.ok(samples[2].globalFrames.some(value => value > 0));
  const before = renderer.particlesController.emitters.flatMap(emitter => emitter.particles.map(particle => particle.lifeSpan));
  const paused = playback.update("one", 2000, sequence, 2000, identity, false);
  assert.deepEqual(paused, samples.at(-1));
  assert.deepEqual(renderer.particlesController.emitters.flatMap(emitter => emitter.particles.map(particle => particle.lifeSpan)), before);
});

test("instances keep independent particles, clocks and transforms without allocating a renderer", () => {
  const model = asset(pure), renderer = new ModelRenderer(model), playback = createModelPlayback(renderer, model);
  const sequence = model.Sequences.findIndex(clip => clip.Name.trim() === "Stand");
  playback.update("a", 0, sequence, 0, identity, false);
  const a = playback.update("a", 500, sequence, 500, identity, false);
  const aParticles = renderer.particlesController.emitters.map(emitter => emitter.particles);
  const b = playback.update("b", 500, sequence, 0, new Matrix4().makeTranslation(100, 0, 0), false);
  assert.equal(b.particles, 0);
  assert.deepEqual(b.globalFrames, model.GlobalSequences.map(period => period ? 500 % period : 0));
  assert.notEqual(renderer.particlesController.emitters[0].particles, aParticles[0]);
  assert.deepEqual(playback.update("a", 500, sequence, 500, identity, false), a);
  assert.equal(renderer.particlesController.emitters[0].particles[0], aParticles[0][0]);
  assert.equal(playback.instanceCount, 2);
  playback.beginFrame();
  playback.update("b", 750, sequence, 250, identity, false);
  playback.endFrame();
  assert.equal(playback.instanceCount, 1);
  assert.ok(renderer.particlesController.emitters.every(emitter => emitter.particles.length === 0));
  playback.reset();
  assert.equal(playback.instanceCount, 0);
});

test("restoring an old continuous effect warms only its surviving history and retains global phase", () => {
  const model = asset(pure), renderer = new ModelRenderer(model), playback = createModelPlayback(renderer, model);
  const sequence = model.Sequences.findIndex(clip => clip.Name.trim() === "Stand");
  const restored = playback.update("restored", 24_500, sequence, 24_500, identity, false);
  assert.ok(restored.particles > 0);
  for (const [index, period] of model.GlobalSequences.entries())
    assert.ok(Math.abs(restored.globalFrames[index] - (period ? 24_500 % period : 0)) < 1e-6);
  assert.deepEqual(playback.update("restored", 24_500, sequence, 24_500, identity, false), restored);
});

test("ribbon lifetime follows game time, including 4x and time reset", () => {
  const model = asset(wolf), renderer = new ModelRenderer(model), playback = createModelPlayback(renderer, model);
  const sequence = model.Sequences.findIndex(clip => clip.Name === "Attack Slam");
  // This real model emits during attack; the camera and world matrix remain shared.
  let maxRibbons = 0;
  for (let time = 0; time <= 350; time += 25) {
    maxRibbons = Math.max(maxRibbons, playback.update("wolf", time, sequence, time, identity, true).ribbons);
  }
  assert.ok(maxRibbons > 1);
  const before = playback.update("wolf", 350, sequence, 350, identity, true);
  assert.ok(before.ribbons > 1);
  const realNow = Date.now;
  Date.now = () => realNow() + 60_000;
  try { assert.deepEqual(playback.update("wolf", 350, sequence, 350, identity, true), before); }
  finally { Date.now = realNow; }
  assert.deepEqual(playback.update("wolf", 5000, sequence, 350, identity, true, true), before);
  const reset = playback.update("wolf", 0, sequence, 0, identity, true);
  assert.equal(reset.ribbons, 0);
  const second = createModelPlayback(new ModelRenderer(model), model);
  const first = createModelPlayback(new ModelRenderer(model), model);
  for (let time = 0; time <= 1000; time += 25) first.update("wolf", time, sequence, time, identity, true);
  for (let time = 0; time <= 1000; time += 100) second.update("wolf", time, sequence, time, identity, true);
  assert.deepEqual(first.update("wolf", 1000, sequence, 1000, identity, true).globalFrames,
    second.update("wolf", 1000, sequence, 1000, identity, true).globalFrames);
});

test("a long hidden interval samples only its final surviving animation window", () => {
  const model = asset(pure), renderer = new ModelRenderer(model), playback = createModelPlayback(renderer, model);
  const sequence = model.Sequences.findIndex(clip => clip.Name.trim() === "Stand");
  playback.update("hidden", 0, sequence, 0, identity, false);
  playback.update("hidden", 500, sequence, 500, identity, false);
  const samples = [];
  const restored = playback.update("hidden", 300_000, sequence, 300_000, identity, false, false,
    (_delta, time, age) => samples.push({ time, age, globals: [...renderer.rendererData.globalSequencesFrames] }));
  const life = Math.max(100, ...model.ParticleEmitters2.map(emitter => emitter.LifeSpan * 1000));
  assert.ok(samples.length > 0);
  for (const sample of samples) {
    assert.ok(sample.age > 300_000 - life && sample.age <= 300_000);
    assert.equal(sample.age, sample.time);
    for (const [index, period] of model.GlobalSequences.entries())
      assert.ok(Math.abs(sample.globals[index] - (period ? sample.time % period : 0)) < 1e-6);
  }
  assert.equal(samples.at(-1).age, 300_000);
  assert.ok(restored.particles > 0);
});
