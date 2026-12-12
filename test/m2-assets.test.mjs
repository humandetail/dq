import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { inflateSync } from "node:zlib";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { decodeBLP, getBLPImageData, parseMDX } from "war3-model";
import bindings from "../src/assets/m2/bindings.json" with { type: "json" };
import { cards, towerLevels } from "../src/game/m2/content.ts";
import { waves } from "../src/game/m2/waves.ts";
import { challengeTemplates } from "../src/game/m2/shops.ts";
import manifest from "../src/assets/m2/models.json" with { type: "json" };
import groundItems from "../src/assets/m2/ground-items.json" with { type: "json" };
import portraits from "../src/assets/m2/portraits.json" with { type: "json" };
import unitVisuals from "../src/assets/m2/unit-visuals.json" with { type: "json" };
import { items, cardTemplates } from "../src/game/m2/content.ts";
import { eventBoxes } from "../src/game/m2/event-boxes.ts";

test("client portraits reference real cameras and original unit scales exclude substitutions", async () => {
  const inspected = new Map();
  for (const [id, portrait] of Object.entries(portraits)) {
    assert.ok(bindings[id], id);
    assert.ok(manifest[portrait.asset], id);
    if (portrait.source === "static-icon") {
      assert.ok(portrait.reason, `${id}: record missing original camera`);
      continue;
    }
    if (!inspected.has(portrait.asset)) {
      const bytes = await readFile(new URL(`../src/assets/m2/${portrait.asset}/model.mdx`, import.meta.url));
      inspected.set(portrait.asset, parseMDX(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)));
    }
    assert.ok(inspected.get(portrait.asset).Cameras.length > 0, `${id}: native portrait camera`);
    if (portrait.source === "dedicated") assert.match(manifest[portrait.asset].original, /_portrait\.mdx$/i);
  }
  assert.equal(unitVisuals.w001.modelScale, 1);
  assert.deepEqual(unitVisuals.w001.shadow, { type: "Shadow", width: 120, height: 120, x: 50, y: 50 });
  assert.equal(unitVisuals.g016.modelScale, undefined, "Do not apply missing Worker12 scale to its replacement");
  for (const [id, entry] of Object.entries(unitVisuals)) {
    assert.ok(portraits[id], `${id}: selectable unit scope`);
    if (entry.modelScale !== undefined) assert.ok(manifest[bindings[id].asset].original, `${id}: actual original model`);
  }
});

test("all active items, cards and event boxes have registered ground models", () => {
  assert.match(manifest[groundItems.asset].original, /treasurechest\.mdx$/i);
  assert.match(manifest[groundItems.items.i421.asset].original, /potofgold\.mdx$/i);
  assert.match(manifest[groundItems.items.i422.asset].original, /crystalshard\.mdx$/i);
  for (const id of new Set([...items.keys(), ...cardTemplates.keys(), ...eventBoxes.keys()])) {
    assert.ok(groundItems.items[id]?.original, id);
    assert.ok(manifest[groundItems.items[id].asset].original, id);
    assert.equal(bindings["ground-" + id].asset, groundItems.items[id].asset, id);
    assert.ok(groundItems.items[id].size > 0, id);
  }
});

function assertHash(bytes, expected) {
  assert.equal(createHash("sha256").update(bytes).digest("hex"), expected);
}

test("M2-03 tower and mainline samples match catalog files and decode every material texture and required sequence", async () => {
  for (const id of ["H021", "H029", "H038", "H044", "n001", "n006", "n021", "m001"]) assert.ok(manifest[id]);
  const unitIds = [...towerLevels.keys(), ...[...cards.values()].flatMap(card => card.forms.map(form => form.id).filter(Boolean)),
    ...waves.map(wave => wave.unitId), ...challengeTemplates.map(template => template.unitId), "m998", "m999", "e008", "e009", "b116", "b138", "nsha"];
  for (let rank = 0; rank < 8; rank++) unitIds.push("b" + (103 + rank));
  for (const base of [122, 132]) for (let rank = 0; rank < 6; rank++) unitIds.push("b" + (base + rank));
  for (let rank = 0; rank < 6; rank++) unitIds.push("n" + (255 + rank));
  for (const id of unitIds) {
    assert.ok(bindings[id]?.original, id);
    assert.ok(manifest[bindings[id]?.asset], id);
  }
  for (const id of ["m998", "m999"]) {
    const asset = manifest[bindings[id].asset];
    assert.match(asset.original, /PotofGold\.mdx$/i);
    assert.match(asset.loop, /^Stand/i);
  }
  for (const [id, entry] of Object.entries(manifest)) {
    async function read(name, hash) {
      const bytes = await readFile(new URL(`../src/assets/m2/${id}/${name}`, import.meta.url));
      assertHash(bytes, hash);
      return bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
    }
    const model = parseMDX(await read("model.mdx", entry.mdxSha256));
    assert.ok((model.Geosets.length > 0 || entry.particlesOnly && (model.ParticleEmitters2.length || model.RibbonEmitters.length) ||
      entry.attachmentsOnly && model.Attachments.some(node => entry.dependencies?.[node.Path])) && (entry.static || model.Bones.length > 0), id);
    for (const mesh of model.Geosets) {
      for (const group of new Set(mesh.VertexGroup)) {
        assert.ok(mesh.Groups[group]?.length && mesh.Groups[group].every(node => model.Nodes[node]), `${id}: matrix group ${group}`);
      }
    }
    const expectedClips = id === bindings.b116.asset ? ["Stand", "Death"] :
      entry.static ? [entry.loop] : entry.staticStructure ? ["Stand"] : entry.noWalk ? ["Stand", "Attack", "Death"] : ["Stand", "Walk", "Attack", "Death"];
    for (const name of expectedClips) {
      if (name === "Attack" && entry.noAttack || name === "Death" && entry.noDeath) continue;
      const requested = entry.clipAliases?.[name] ?? name;
      const clip = model.Sequences.find(animation => animation.Name.trim().toLowerCase().startsWith(requested.toLowerCase()) && (entry.static || animation.Interval[1] > animation.Interval[0]));
      assert.ok(clip, `${id}: ${name}`);
    }
    const namedTextures = model.Textures.filter(texture => texture.Image || ![1, 2].includes(texture.ReplaceableId));
    for (const name of new Set(namedTextures.map(texture => texture.Image))) {
      const { file, sha256 } = entry.textures[name];
      const bytes = await read(file, sha256);
      let image;
      if (file.endsWith(".png")) {
        const png = Buffer.from(bytes);
        assert.deepEqual([...png.subarray(0, 8)], [137, 80, 78, 71, 13, 10, 26, 10]);
        const width = png.readUInt32BE(16), height = png.readUInt32BE(20);
        assert.equal(png[24], 8);
        assert.equal(png[25], 6);
        const chunks = [];
        for (let offset = 8; offset < png.length;) {
          const length = png.readUInt32BE(offset);
          if (png.toString("ascii", offset + 4, offset + 8) === "IDAT") chunks.push(png.subarray(offset + 8, offset + 8 + length));
          offset += 12 + length;
        }
        const scanlines = inflateSync(Buffer.concat(chunks)), data = new Uint8Array(width * height * 4);
        for (let row = 0; row < height; row++) {
          assert.equal(scanlines[row * (width * 4 + 1)], 0, "Importer writes lossless unfiltered RGBA rows");
          data.set(scanlines.subarray(row * (width * 4 + 1) + 1, (row + 1) * (width * 4 + 1)), row * width * 4);
        }
        image = { width, height, data };
      } else image = getBLPImageData(decodeBLP(bytes), 0);
      assert.equal(image.data.length, 4 * image.width * image.height);
      // The source ice Phoenix deliberately hides its baked-in health bar.
      if (sha256 === "f9bd9e7db1b7b232089a01fe03ae4cba917ebb1303644e4dff8dc94a9eb9b38c") {
        assert.equal(name, "HeroModel\\ICEWOLFHPBar.blp");
        assert.deepEqual([image.width, image.height], [64, 64]);
        assert.ok(image.data.every((value, index) => index % 4 !== 3 || value === 0));
        continue;
      }
      const hasAlpha = image.data.some((value, index) => index % 4 === 3 && value > 0);
      // Opaque MDX layers write RGB without alpha blending (g336's source axe
      // texture has zero alpha). Require an actual mesh using that layer.
      const opaqueMesh = model.Geosets.some(mesh => model.Materials[mesh.MaterialID].Layers.some(layer =>
        layer.FilterMode === 0 && typeof layer.TextureID === "number" && model.Textures[layer.TextureID].Image === name));
      assert.ok(hasAlpha || opaqueMesh && image.data.some((value, index) => index % 4 !== 3 && value > 0),
        `${id}: ${name} visible alpha or opaque RGB material`);
    }
  }
});
