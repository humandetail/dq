import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { copyFileSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { basename, dirname, extname, join } from "node:path";
import { crc32, deflateSync } from "node:zlib";
import { decodeBLP, generateMDX, getBLPImageData, parseMDL, parseMDX } from "war3-model";

const client = process.argv[3];
const option = name => process.argv.find(argument => argument.startsWith(`--${name}=`))?.slice(name.length + 3);
const source = option("source-root") ?? join(process.argv[2], "原始路径");
const referenceRoot = option("reference") ?? "reference/map-6.25";
const profileRoot = option("reference") ? join(referenceRoot, "files/units") : referenceRoot;
const assetPrefix = option("reference") ? "map1726" : "map625";
const selectedIds = option("only")?.split(",");
const reportPath = option("report") ?? "docs/m3-original-assets-bindings.json";
const modelRoot = "src/assets/m2";
const readJson = file => JSON.parse(readFileSync(file, "utf8"));
const manifest = readJson(join(modelRoot, "models.json"));
const bindings = readJson(join(modelRoot, "bindings.json"));
const previousBindings = { ...bindings };
if (option("bindings")) Object.assign(bindings, Object.fromEntries(Object.entries(readJson(option("bindings")))
  .filter(([id]) => !selectedIds || selectedIds.includes(id))));
const portraitCandidates = option("portraits") ? readJson(option("portraits")) : {};
Object.assign(bindings, portraitCandidates);
const dependencyGraph = option("dependencies") ? readJson(option("dependencies")) : undefined;
const dependencyIds = new Map();
if (dependencyGraph) {
  const paths = new Set(Object.values(dependencyGraph.models).flatMap(model => model.nodes.map(node => node.dependency)));
  for (const path of paths) {
    const id = `dependency-${createHash("sha256").update(path).digest("hex").slice(0, 16)}`;
    dependencyIds.set(path, id);
    bindings[id] = { original: path, asset: "terrain-tree", size: 1 };
    selectedIds?.push(id);
  }
}
const files = new Map(readdirSync(source, { recursive: true, withFileTypes: true })
  .filter(entry => entry.isFile()).map(entry => {
    const path = join(entry.parentPath, entry.name).slice(source.length + 1);
    return [path.toLowerCase(), join(source, path)];
  }));
if (client) {
  const index = readJson(join(client, "index.json"));
  for (const path of Object.keys(index.files)) {
    if (!path.startsWith("locales/") && !files.has(path)) files.set(path, join(client, "files", path));
  }
}
const sha = bytes => createHash("sha256").update(bytes).digest("hex");
const arrayBuffer = bytes => bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
const resolve = name => files.get(name.replaceAll("\\", "/").toLowerCase());
const read = path => readFileSync(path);
const sourcePath = path => path.startsWith(source) ? path.slice(source.length + 1) : path.slice(join(client, "files").length + 1);
const animationProps = new Map();
for (const file of readdirSync(profileRoot).filter(name => name.endsWith("strings.txt"))) {
  let id;
  for (const line of readFileSync(join(profileRoot, file), "utf8").split(/\r?\n/)) {
    const section = /^\[(.+)\]$/.exec(line);
    if (section) id = section[1];
    const props = /^animProps=(.+)$/i.exec(line);
    if (id && props) animationProps.set(id, props[1].toLowerCase().split(/[, ]+/));
  }
}
for (const row of readJson(join(referenceRoot, option("reference") ? "audit/war3map.w3u.json" : "war3map.w3u.json"))) {
  const props = row.mods.find(mod => mod.key === "uani");
  if (props) animationProps.set(row.new.includes("\0") ? row.old : row.new, String(props.value).toLowerCase().split(/[, ]+/).filter(Boolean));
}
// A110 metamorphosis uses the alternate sequences of the shared alchemist model.
for (let rank = 10; rank <= 15; rank++) animationProps.set(`E0${rank}`, ["alternate"]);
const textureByPath = new Map();
const used = new Map();
const registerUse = (path, destination) => {
  if (!used.has(path)) used.set(path, new Set());
  used.get(path).add(destination);
};
function getPixels(path) {
  if (!textureByPath.has(path)) {
    let bytes = read(path);
    let texture, extension = "blp";
    if (extname(path).toLowerCase() === ".tga") {
      // Original Leaf4x4 is an uncompressed BGRA TGA. Preserve every channel in PNG.
      const width = bytes.readUInt16LE(12), height = bytes.readUInt16LE(14), channels = bytes[16] / 8;
      if (bytes[1] !== 0 || bytes[2] !== 2 || ![3, 4].includes(channels) || bytes.length < 18 + bytes[0] + width * height * channels)
        throw new Error(`Unsupported TGA: ${path}`);
      const data = new Uint8ClampedArray(width * height * 4);
      for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
        const sourceX = bytes[17] & 16 ? width - 1 - x : x;
        const sourceY = bytes[17] & 32 ? y : height - 1 - y;
        const offset = 18 + bytes[0] + (sourceY * width + sourceX) * channels;
        data.set([bytes[offset + 2], bytes[offset + 1], bytes[offset], channels === 4 ? bytes[offset + 3] : 255], (y * width + x) * 4);
      }
      texture = { width, height, data };
      bytes = pngBytes(texture);
      extension = "png";
    } else texture = getBLPImageData(decodeBLP(arrayBuffer(bytes)), 0);
    textureByPath.set(path, { texture, bytes, extension });
  }
  return textureByPath.get(path);
}

function pngChunk(type, data) {
  const chunk = Buffer.alloc(data.length + 12);
  chunk.writeUInt32BE(data.length);
  chunk.write(type, 4);
  data.copy(chunk, 8);
  chunk.writeUInt32BE(crc32(chunk.subarray(4, chunk.length - 4)), chunk.length - 4);
  return chunk;
}

function pngBytes({ width, height, data }) {
  const scanlines = Buffer.alloc((width * 4 + 1) * height);
  for (let row = 0; row < height; row++) scanlines.set(data.subarray(row * width * 4, (row + 1) * width * 4), row * (width * 4 + 1) + 1);
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 6;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), pngChunk("IHDR", header),
    pngChunk("IDAT", deflateSync(scanlines)), pngChunk("IEND", Buffer.alloc(0))]);
}

function writeImage(original, destination) {
  const path = resolve(original);
  mkdirSync(dirname(destination), { recursive: true });
  if (extname(path).toLowerCase() === ".tga") {
    execFileSync("sips", ["-s", "format", "png", path, "--out", destination]);
  } else {
    const { texture: { width, height, data } } = getPixels(path);
    const scanlines = Buffer.alloc((width * 4 + 1) * height);
    for (let row = 0; row < height; row++) scanlines.set(data.subarray(row * width * 4, (row + 1) * width * 4), row * (width * 4 + 1) + 1);
    const header = Buffer.alloc(13);
    header.writeUInt32BE(width);
    header.writeUInt32BE(height, 4);
    header[8] = 8;
    header[9] = 6;
    writeFileSync(destination, Buffer.concat([
      Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), pngChunk("IHDR", header),
      pngChunk("IDAT", deflateSync(scanlines)), pngChunk("IEND", Buffer.alloc(0)),
    ]));
  }
  registerUse(sourcePath(path), destination);
}

const terrain = {
  grass: "TerrainArt/Northrend/North_grass.blp",
  rock: "TerrainArt/LordaeronSummer/Lords_rock.blp",
  marble: "TerrainArt/Cityscape/City_WhiteMarble.blp",
  leaves: "war3mapImported/shuye.blp",
  glow: "effblp/GenericGlow64.blp",
};
const ui = {
  opening: "Choose_Hero_Frame.tga", panel: "Frame_BeiJing.tga",
  normal: "ItemBg.blp", sr: "ItemBg_SR.blp", ssr: "ItemBg_SSR.blp",
  skill: "Skill_bg.blp", buy: "Btn_buy_up.blp", buyHover: "Btn_buy_move.blp", buyDown: "Btn_buy_down.blp",
  task: "Task_Bg.blp", taskReward: "Task_Reward_Got.blp", damage: "Damage_Dark.blp", damageBar: "Damage_Red.blp",
};
if (!selectedIds) {
for (const [id, path] of Object.entries(terrain)) writeImage(path, `src/assets/original-map/terrain/${id}.png`);
for (const [id, path] of Object.entries(ui)) writeImage(`UI/${path}`, `src/assets/original-map/ui/${id}.png`);
const music = resolve("BG_1.mp3");
const musicDestination = "src/assets/original-map/audio/BG_1.mp3";
mkdirSync(dirname(musicDestination), { recursive: true });
copyFileSync(music, musicDestination);
registerUse(sourcePath(music), musicDestination);
}

const importResults = [];
const originalModels = new Map();
const pendingDependencies = new Map();
for (const [id, binding] of Object.entries(bindings)) {
  if (selectedIds && !selectedIds.includes(id)) continue;
  if (!binding.original) continue;
  const candidates = extname(binding.original) ? [binding.original, binding.original.replace(/\.mdl$/i, ".mdx")] :
    [binding.original + ".mdx", binding.original + ".mdl"];
  let path = candidates.map(resolve).find(Boolean);
  if (!path && !/[\\/]/.test(binding.original)) {
    const names = candidates.map(name => name.toLowerCase());
    const matches = [...files].filter(([name]) => names.includes(basename(name)));
    if (matches.length === 1) path = matches[0][1];
  }
  if (!path) {
    importResults.push({ id, original: binding.original, status: "原包未找到该路径" });
    continue;
  }
  const existing = manifest[binding.asset];
  // These appearances only render Stand/Walk or Stand in m2-scene.ts.
  const dependent = id.startsWith("dependency-");
  const staticModel = dependent || id.startsWith("ground-") || id.startsWith("terrain-") || id.startsWith("portrait-") || Boolean(binding.static || existing?.static) || ["q011", "q012", "g007", "g008", "g015", "g200", "g201", "g202"].includes(id);
  const staticStructure = Boolean(existing?.staticStructure);
  let candidate;
  try {
    candidate = originalModels.get(path);
    if (!candidate) {
      let raw = read(path);
      const binary = raw.subarray(0, 4).toString() === "MDLX";
      if (assetPrefix === "map1726" && id === "q074") {
        // icebolt declares 1300 but contains classic 800 materials (28-byte
        // layers), particles and ribbons. Normalize only this derived header.
        raw.writeUInt32LE(800, 12);
      }
      // Guangyun's plane collision shape is unsupported by war3-model. Collision is
      // authoritative in WPM, not in this visual mesh; retain every rendering chunk.
      if (id === "terrain-glow") {
        const chunks = [raw.subarray(0, 4)];
        for (let offset = 4; offset < raw.length;) {
          const end = offset + 8 + raw.readUInt32LE(offset + 4);
          if (raw.toString("ascii", offset, offset + 4) !== "CLID") chunks.push(raw.subarray(offset, end));
          offset = end;
        }
        raw = Buffer.concat(chunks);
      }
      const model = binary ? parseMDX(arrayBuffer(raw)) : parseMDL(raw.toString("utf8"));
      const summerTreeTexture = referenceRoot.endsWith("map-17.2.6") && model.Textures.some(texture => !texture.Image && texture.ReplaceableId === 31);
      if (summerTreeTexture) {
        // The source W3E uses tileset L; native LTlt binds replaceable 31 to this client texture.
        for (const texture of model.Textures) if (!texture.Image && texture.ReplaceableId === 31) {
          texture.Image = "ReplaceableTextures\\LordaeronTree\\LordaeronSummerTree.blp";
          texture.ReplaceableId = 0;
        }
      }

      if (assetPrefix === "map1726" && id === "q074") {
        // This emitter-only source reuses object IDs 1/2/3. Keep every emitter
        // and its own parent/animation, assigning unique IDs for Web playback.
        const nodes = [...model.Helpers, ...model.ParticleEmitters2, ...model.RibbonEmitters, ...model.EventObjects];
        const ids = new Map();
        for (const [index, node] of nodes.entries()) if (!ids.has(node.ObjectId)) ids.set(node.ObjectId, index);
        const pivots = nodes.map(node => model.PivotPoints[node.ObjectId]);
        for (const [index, node] of nodes.entries()) {
          node.ObjectId = index;
          node.Parent = node.Parent === null ? null : ids.get(node.Parent);
          node.PivotPoint = pivots[index];
        }
        model.Nodes = nodes;
        model.PivotPoints = pivots;
      }
      const localGroupRepair = id === "calldown_4" || /(?:^|[/\\])eff_target\.mdx$/i.test(path);
      if (localGroupRepair) {
        // Its second geoset references group 1 but defines just one group (bone 1).
        // VertexGroup indexes the local group table, not the global bone table.
        model.Geosets[1].VertexGroup.fill(0);
      }
      if (id === "storm-flight-skin") {
        // The source stores only an end-of-life zero key. Preserve that fade endpoint
        // and supply Warcraft's initially visible state for the Web sampler.
        for (const animation of model.GeosetAnims) animation.Alpha.Keys.unshift({ Frame: 0, Vector: new Float32Array([1]) });
        for (const emitter of model.ParticleEmitters2) emitter.Visibility.Keys.unshift({ Frame: 0, Vector: new Float32Array([1]) });
      }
      if (id === "phoenix-ray-end-ice") {
        // The map and client contain no AZModel/AZ_TSW01.mdx. Omit only
        // this unresolved attachment; retain the source effect's own mesh and emitters.
        model.Attachments.find(attachment => attachment.Path === "AZModel\\AZ_TSW01.mdx").Path = "";
        // Its single-vertex geoset is a non-rendering export placeholder. The
        // actual effect consists of emitters; the placeholder breaks its scale.
        model.Geosets = [];
        model.GeosetAnims = [];
        for (const emitter of [...model.ParticleEmitters2, ...model.RibbonEmitters]) {
          if (emitter.Visibility?.Keys.length === 1) emitter.Visibility.Keys.unshift({ Frame: 1, Vector: new Float32Array([1]) });
        }
      }
      if (assetPrefix === "map1726" && id === "G115") {
        // Neither the map nor the client contains these two attachment files.
        // Native Warcraft leaves them absent too; preserve the complete parent.
        for (const attachment of model.Attachments) {
          if (["BD_bone_ZZ.MDX", "BD_bone_ZS.MDX"].includes(attachment.Path)) attachment.Path = "";
        }
      }
      if (assetPrefix === "map1726" && id === "gyro-calldown-mark-skin") {
        // The source archive omits this child model. Preserve both native PRE2 emitters.
        for (const attachment of model.Attachments) {
          if (attachment.Path === "war3mapImported\\AZ_feijipf_C2.mdx") attachment.Path = "";
        }
      }
      if (!binary && !model.Info.MinimumExtent) {
        const lower = [Infinity, Infinity, Infinity], upper = [-Infinity, -Infinity, -Infinity];
        for (const mesh of model.Geosets) for (let i = 0; i < mesh.Vertices.length; i++) {
          lower[i % 3] = Math.min(lower[i % 3], mesh.Vertices[i]);
          upper[i % 3] = Math.max(upper[i % 3], mesh.Vertices[i]);
        }
        model.Info.MinimumExtent = new Float32Array(lower);
        model.Info.MaximumExtent = new Float32Array(upper);
        model.Info.BoundsRadius = Math.hypot(...upper.map((value, axis) => Math.max(Math.abs(value), Math.abs(lower[axis]))));
      }
      const bytes = binary && !localGroupRepair && !summerTreeTexture && !["calldown_4", "storm-flight-skin", "phoenix-ray-end-ice", "q074", "G115", "gyro-calldown-mark-skin"].includes(id) ? raw : Buffer.from(generateMDX(model));
      const missing = [];
      const textures = new Map();
      for (const { Image: name, ReplaceableId: id } of model.Textures) {
        if (!name && [1, 2].includes(id)) continue;
        const texturePath = resolve(name);
        if (!texturePath) missing.push(name || `替换纹理 ${id}`);
        else { getPixels(texturePath); textures.set(name, texturePath); }
      }
      const nested = [...model.Attachments ?? [], ...model.ParticleEmitters ?? []].map(node => node.Path).filter(path => /\.(mdx|mdl)$/i.test(path));
      candidate = { model, bytes, missing, nested, textures };
      originalModels.set(path, candidate);
    }
  } catch (error) {
    importResults.push({ id, original: sourcePath(path), status: "解码失败", detail: String(error) });
    continue;
  }
  const { model, bytes, missing, nested, textures } = candidate;
  const clips = model.Sequences.filter(sequence => staticModel || sequence.Interval[1] > sequence.Interval[0]);
  const has = name => clips.some(sequence => sequence.Name.trim().toLowerCase().startsWith(name));
  const spellAttack = !has("attack") && clips.some(sequence => /^spell attack/i.test(sequence.Name));
  const noAttack = !has("attack") && !spellAttack && (binding.noAttack || /units[\\/]critters[\\/]|units[\\/]nightelf[\\/]wisp[\\/]/i.test(path));
  const noDeath = !has("death") && (binding.noDeath || /FirePandarenBrewmaster|Hero_EmberSpirit_Red/i.test(path));
  const aliases = id === "phoenix-ray-end-ice" ? { Stand: "Birth" } :
    spellAttack ? { Attack: clips.find(sequence => /^spell attack/i.test(sequence.Name)).Name.trim() } : {};
  const props = (animationProps.get(id) ?? []).filter(prop => prop && prop !== "_");
  const selectedProps = props.length && clips.some(clip => props.every(prop => clip.Name.toLowerCase().split(/[- ,]+/).includes(prop))) ? props : [];
  const particlesOnly = staticModel && !model.Geosets.length && Boolean(model.ParticleEmitters2?.length || model.RibbonEmitters?.length);
  const attachmentsOnly = staticModel && !model.Geosets.length && !particlesOnly && nested.length > 0 && Boolean(dependencyGraph);
  const loop = staticModel ? (clips.find(sequence => /^stand/i.test(sequence.Name)) ?? clips[0])?.Name.trim() : "Stand";
  const required = staticModel ? [] : staticStructure ? ["stand"] : ["stand", "attack", "death"];
  const incompatible = !loop || required.some(clip => !has(clip) && !(clip === "attack" && (spellAttack || noAttack)) && !(clip === "death" && noDeath)) || (!model.Geosets.length && !particlesOnly && !attachmentsOnly) ||
    (!staticModel && !model.Bones.length) || model.Geosets.some(mesh =>
      [...new Set(mesh.VertexGroup)].some(group => !mesh.Groups[group]?.length || mesh.Groups[group].some(node => !model.Nodes[node])));
  if (missing.length || nested.length && !dependencyGraph || incompatible) {
    importResults.push({ id, original: sourcePath(path), status: missing.length ? "缺贴图" : nested.length && !dependencyGraph ? "含独立模型依赖" : "动作或网格待适配",
      detail: [...new Set([...missing, ...nested, ...required.filter(clip => !has(clip))])].join(" | ") });
    continue;
  }
  let asset = `${assetPrefix}-${sha(bytes).slice(0, 16)}${staticModel ? "-effect" : staticStructure ? "-structure" : ""}${selectedProps.length ? "-" + selectedProps.join("-") : ""}`;
  const previousAsset = asset.replace(/^map1726-/, "map625-");
  const previous = manifest[previousAsset];
  if (previous && [...textures].every(([name, texturePath]) =>
    previous.textures[name]?.sha256 === sha(getPixels(texturePath).bytes))) asset = previousAsset;
  if (!manifest[asset]) {
    const directory = join(modelRoot, asset);
    mkdirSync(directory, { recursive: true });
    writeFileSync(join(directory, "model.mdx"), bytes);
    const registered = {};
    for (const [texture, texturePath] of textures) {
      const { bytes, extension } = getPixels(texturePath);
      const file = `texture-${Object.keys(registered).length}.${extension}`;
      writeFileSync(join(directory, file), bytes);
      registered[texture] = { file, sha256: sha(bytes) };
    }
    const lower = [Infinity, Infinity, Infinity], upper = [-Infinity, -Infinity, -Infinity];
    for (const mesh of model.Geosets) for (let i = 0; i < mesh.Vertices.length; i++) {
      const axis = i % 3;
      lower[axis] = Math.min(lower[axis], mesh.Vertices[i]);
      upper[axis] = Math.max(upper[axis], mesh.Vertices[i]);
    }
    if (particlesOnly || attachmentsOnly) {
      lower.splice(0, 3, ...model.Info.MinimumExtent);
      upper.splice(0, 3, ...model.Info.MaximumExtent);
    }
    const height = upper[2] - Math.max(0, lower[2]);
    const extent = staticModel ? Math.max(height, upper[0] - lower[0], upper[1] - lower[1]) : height;
    manifest[asset] = { original: sourcePath(path).replaceAll("/", "\\"), libraryName: basename(path), mdxSha256: sha(bytes), loop,
      ...(selectedProps.length ? { animationProps: selectedProps } : {}),
      ...(Object.keys(aliases).length ? { clipAliases: aliases } : {}), ...(noAttack ? { noAttack: true } : {}), ...(noDeath ? { noDeath: true } : {}),
      ...(particlesOnly ? { particlesOnly: true } : {}),
      ...(attachmentsOnly ? { attachmentsOnly: true } : {}),
      ...(staticModel ? { static: true } : staticStructure ? { staticStructure: true } : {}),
      ...(!has("walk") ? { noWalk: true } : {}), ...(dependent ? { dependent: true } : {}),
      scale: dependent ? 1 : particlesOnly && extent <= 0 ? .01 : 1.65 / Math.max(1, extent),
      baseZ: dependent ? 0 : Math.min(0, lower[2]), textures: registered };
  }
  if (nested.length) pendingDependencies.set(asset, nested);
  registerUse(sourcePath(path), join(modelRoot, asset, "model.mdx"));
  for (const [name, texturePath] of textures) registerUse(sourcePath(texturePath), join(modelRoot, asset, manifest[asset].textures[name].file));
  bindings[id] = { ...binding, asset };
  importResults.push({ id, original: sourcePath(path), status: "已接入", detail: asset });
}

for (const [asset, paths] of pendingDependencies) {
  manifest[asset].dependencies = Object.fromEntries(paths.map(path => {
    const key = path.replaceAll("\\", "/").toLowerCase().replace(/\.mdl$/, ".mdx");
    const id = dependencyIds.get(key);
    const result = importResults.find(row => row.id === id);
    if (result?.status !== "已接入") throw new Error(`Unresolved nested model ${path}: ${result?.status}`);
    return [path, result.detail];
  }));
}
for (const id of dependencyIds.values()) delete bindings[id];
for (const result of importResults) {
  if (result.status !== "已接入" && !previousBindings[result.id]) delete bindings[result.id];
}
if (Object.keys(portraitCandidates).length) {
  const portraits = readJson(join(modelRoot, "portraits.json"));
  for (const id of Object.keys(portraitCandidates)) {
    const result = importResults.find(row => row.id === id);
    if (result?.status === "已接入") portraits[id.slice("portrait-".length)] = { asset: bindings[id].asset, source: "dedicated" };
    else portraits[id.slice("portrait-".length)].reason = `专用头像${result?.status}: ${result?.detail ?? ""}`;
    delete bindings[id];
  }
  writeFileSync(join(modelRoot, "portraits.json"), JSON.stringify(portraits, null, 2) + "\n");
}
for (const [file, value] of [["models.json", manifest], ["bindings.json", process.argv.includes("--defer-bindings") ? previousBindings : bindings]]) {
  writeFileSync(join(modelRoot, file), JSON.stringify(value, null, 2) + "\n");
}
const report = { bindingsActivated: !process.argv.includes("--defer-bindings"),
  bindings: importResults, files: Object.fromEntries([...used].sort().map(([path, sites]) => [path, [...sites].sort()])) };
writeFileSync(reportPath, JSON.stringify(report, null, 2) + "\n");
console.log(importResults.reduce((counts, { status }) => ({ ...counts, [status]: (counts[status] ?? 0) + 1 }), {}));
