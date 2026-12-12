import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { Matrix4 } from "three";
import { ModelRenderer, parseMDX } from "war3-model";
import bindings from "../src/assets/m2/bindings.json" with { type: "json" };
import portraits from "../src/assets/m2/portraits.json" with { type: "json" };
import manifest from "../src/assets/m2/models.json" with { type: "json" };
import { createModelPlayback } from "../src/m2-model-playback.ts";
import { createModelDependencies } from "../src/m2-model-dependencies.ts";

function setup(id) {
  const bytes = readFileSync(new URL(`../src/assets/m2/${id}/model.mdx`, import.meta.url));
  const model = parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
  const renderer = new ModelRenderer(model);
  const playback = createModelPlayback(renderer, model);
  const dependencies = createModelDependencies(renderer, model, new Set(Object.keys(manifest[id].dependencies)));
  function update(id, time, age, sequence, matrix) {
    const state = playback.update(id, time, sequence, age, matrix, true, false,
      (delta, sampleTime, sampleAge) => dependencies.sample(id, sequence, matrix, delta, sampleTime, sampleAge));
    return dependencies.children(id, state.visualTimeMs);
  }
  return { model, playback, dependencies, update };
}

test("all 36 source attachments inherit their parent node transforms with independent visibility", () => {
  const { update } = setup("map625-e8763f8b86c78ffd-effect");
  const a = new Matrix4().makeScale(.01, .01, .01), b = a.clone().setPosition(5, 0, 0);
  const first = update("a", 4000, 0, 0, a);
  const second = update("b", 4000, 0, 0, b);
  assert.equal(first.length, 36);
  assert.equal(second.length, 36);
  for (let index = 0; index < first.length; index++) {
    assert.notEqual(first[index].key, second[index].key);
    assert.ok(Math.abs(second[index].transform.elements[12] - first[index].transform.elements[12] - 5) < 1e-6);
  }
  assert.deepEqual(update("a", 4000, 0, 0, a), first);
  assert.equal(update("a", 7500, 3500, 0, a).length, 0);
  assert.equal(update("b", 4000, 0, 0, b).length, 36);
});

test("native death PREM emits complete child models, moves with gravity and expires without replay", () => {
  const { model, update, playback, dependencies } = setup("map625-13c5a1228c369978");
  const sequence = model.Sequences.findIndex(clip => clip.Name === "Death");
  const matrix = new Matrix4().makeRotationX(-Math.PI / 2).scale({ x: .01, y: .01, z: .01 });
  let peak = 0, emitted;
  for (let age = 0; age <= 1500; age += 25) {
    const children = update("a", 10_000 + age, age, sequence, matrix);
    peak = Math.max(peak, children.length);
    if (children.length && !emitted) emitted = children[0];
  }
  assert.ok(peak > 0);
  const before = update("a", 11_500, 1500, sequence, matrix);
  assert.deepEqual(update("a", 11_500, 1500, sequence, matrix), before);
  const survivor = before.find(child => child.key === emitted.key);
  assert.ok(survivor);
  assert.notDeepEqual(survivor.transform.elements.slice(12, 15), emitted.transform.elements.slice(12, 15));
  assert.equal(update("a", 15_000, 5000, sequence, matrix).length, 0);
  playback.reset(); dependencies.reset();
  assert.equal(update("a", 15_000, 5000, sequence, matrix).length, 0);
});

test("tree guardians use the native Ancient Protector body and dedicated portrait", () => {
  for (const id of ["m501", "m502", "m503"]) {
    assert.match(manifest[bindings[id].asset].original, /ancientprotector\.mdx$/i);
    assert.match(manifest[portraits[id].asset].original, /ancientprotector_portrait\.mdx$/i);
    assert.equal(portraits[id].source, "dedicated");
  }
});

for (const id of ["G057", "G058"]) {
  test(`${id} keeps its three 17.2.6 attachments across animation changes`, () => {
    const asset = bindings[id].asset;
    assert.match(asset, /^map1726-/);
    assert.equal(portraits[id].asset, asset);
    for (const child of Object.values(manifest[asset].dependencies)) assert.match(child, /^map1726-/);
    const { model, update } = setup(asset);
    const stand = model.Sequences.findIndex(sequence => sequence.Name === "stand");
    const walk = model.Sequences.findIndex(sequence => sequence.Name === "walk");
    const matrix = new Matrix4();
    const before = update("hero", 0, 0, stand, matrix);
    const after = update("hero", 250, 0, walk, matrix);
    assert.equal(before.length, 3);
    assert.deepEqual(after.map(child => child.key), before.map(child => child.key));
    assert.ok(after.every(child => child.age === 250));
  });
}
