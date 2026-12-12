import * as THREE from "three";
import { decodeBLP, getBLPImageData, model as mdx, ModelRenderer, parseMDX } from "war3-model";
import manifest from "./assets/m2/models.json" with { type: "json" };
import { readAsset } from "./m2-loading.ts";
import { createModelPlayback } from "./m2-model-playback.ts";
import { disposeM2Renderer } from "./m2-model-dispose.ts";
import { createModelDependencies } from "./m2-model-dependencies.ts";
import { installM2ModelLighting, sampleM2Lighting } from "./m2-lighting.ts";

export type ModelId = keyof typeof manifest;
type ModelEntry = {
  original: string; loop: string; scale?: number; baseZ?: number;
  textures: Record<string, { file: string; sha256: string }>;
  static?: boolean; staticStructure?: boolean; noWalk?: boolean; noAttack?: boolean; noDeath?: boolean;
  animationProps?: string[]; clipAliases?: Record<string, string>; dependencies?: Record<string, ModelId>;
};
export type ModelSource = { model: mdx.Model; textures: (readonly [string, ImageData])[]; entry: ModelEntry; bounds: mdx.Model["Info"] };
type ModelHistory = {
  playback: ReturnType<ReturnType<typeof createModelPlayback>["snapshot"]>;
  nested?: ReturnType<ReturnType<typeof createModelDependencies>["snapshot"]>;
};
type Clip = "Stand" | "Walk" | "Attack" | "Death" | "Spell" | "Birth";
type InstanceOptions = { instanceId: string | number; timeMs: number; frozen?: boolean; nativeOrigin?: boolean; matrix?: THREE.Matrix4; sequence?: number; lightingTimeMs?: number; opacity?: number; vertexColor?: readonly number[] };
// ReplaceableTextures/TeamColor/TeamColor00.blp and TeamColor12–15.blp.
export const playerColor: [number, number, number] = [1, 3 / 255, 3 / 255];
export const neutralColor: [number, number, number] = [40 / 255, 40 / 255, 40 / 255];
type ModelTint = "red" | "blue" | "stone" | "neutral" | "player";
export type ModelDraw = ((camera: THREE.Camera, x: number, z: number, facing: number, elapsedMs: number,
  clip?: Clip, size?: number, lift?: number, color?: ModelTint, translucent?: boolean, instance?: InstanceOptions) => {
    frame: number; substitute: Clip | undefined; progress: number | undefined; bounds: mdx.Model["Info"]; matrix: THREE.Matrix4;
    particles: number; ribbons: number; globalFrames: number[]; visualTimeMs: number; children: number;
    attachmentPoint(name: string): THREE.Vector3 | undefined;
  }) & { source: ModelSource; beginFrame(): void; endFrame(): void; reset(): void; dispose(): void;
    history(): ModelHistory; restoreHistory(history: ModelHistory): void;
    instanceCount(): number; duration(clip: Clip): number | undefined };
type Matrix = Parameters<ModelRenderer["render"]>[0];
// Vite's development transform returns JavaScript at the raw MDX/BLP URL.
const assets = import.meta.env.DEV
  ? Promise.resolve(import.meta.glob<string>("./assets/m2/*/*.{mdx,blp,png}", { query: "?inline&url", import: "default" }))
  : import("./m2-model-urls.ts").then(module => module.modelUrls);

async function read(id: ModelId, file: string) {
  const url = (await assets)[`./assets/m2/${id}/${file}`];
  if (!url) throw new Error(`M2 未登记素材：${id}/${file}`);
  return readAsset(typeof url === "string" ? url : await url(), `${id}/${file}`);
}

export async function loadM2ModelSource(id: ModelId): Promise<ModelSource> {
  const entry = manifest[id] as ModelEntry;
  const [model, textures] = await Promise.all([
    read(id, "model.mdx").then(parseMDX),
    Promise.all(Object.entries(entry.textures).map(async ([name, { file }]) => {
      const bytes = await read(id, file);
      if (file.endsWith(".png")) {
        const image = await createImageBitmap(new Blob([bytes], { type: "image/png" }));
        const canvas = document.createElement("canvas");
        canvas.width = image.width;
        canvas.height = image.height;
        const context = canvas.getContext("2d")!;
        context.drawImage(image, 0, 0);
        image.close();
        return [name, context.getImageData(0, 0, canvas.width, canvas.height)] as const;
      }
      const blp = decodeBLP(bytes);
      const pixels = getBLPImageData(blp, 0);
      return [name, new ImageData(new Uint8ClampedArray(pixels.data), pixels.width, pixels.height)] as const;
    })),
  ]);
  // parseMDX assigns PIVT through Nodes, which retains only the last node of
  // a shared ObjectId. Each PRE2 still uses that ID's existing native pivot.
  for (const emitter of model.ParticleEmitters2)
    emitter.PivotPoint = model.PivotPoints[emitter.ObjectId];
  for (const texture of model.Textures) {
    if (!texture.Image && (texture.ReplaceableId === 1 || texture.ReplaceableId === 2)) continue;
    if (!Object.hasOwn(entry.textures, texture.Image)) throw new Error(`M2 缺少贴图：${id}/${texture.Image}`);
  }
  let bounds = model.Info;
  if (model.Geosets.length && model.Info.MaximumExtent.every((value, axis) => value === model.Info.MinimumExtent[axis])) {
    const lower = [Infinity, Infinity, Infinity], upper = [-Infinity, -Infinity, -Infinity];
    for (const mesh of model.Geosets) for (let index = 0; index < mesh.Vertices.length; index++) {
      const axis = index % 3;
      lower[axis] = Math.min(lower[axis], mesh.Vertices[index]);
      upper[axis] = Math.max(upper[axis], mesh.Vertices[index]);
    }
    for (const sequence of model.Sequences) for (let axis = 0; axis < 3; axis++) {
      lower[axis] = Math.min(lower[axis], sequence.MinimumExtent[axis]);
      upper[axis] = Math.max(upper[axis], sequence.MaximumExtent[axis]);
    }
    bounds = { ...model.Info, MinimumExtent: new Float32Array(lower), MaximumExtent: new Float32Array(upper) };
  }
  // SD layers are shared by material ID, while GEOA opacity belongs to a
  // geoset. Give each geoset its own layers so the draw hook can combine both.
  // Keep the original material IDs for ribbons and other material references.
  if (!model.Geosets.some(geoset => geoset.SkinWeights?.length)) {
    const materials = [...model.Materials];
    model.Geosets = model.Geosets.map((geoset, index) => {
      const material = model.Materials[geoset.MaterialID];
      const materialID = materials.length;
      materials.push({...material, Layers:material.Layers.map(layer=>({...layer,m2GeosetId:index}))});
      return {...geoset, MaterialID:materialID};
    });
    model.Materials = materials;
  }
  return { model, textures, entry, bounds };
}

export async function loadM2Model(id: ModelId, gl: WebGL2RenderingContext | WebGLRenderingContext,
  loadDependency?: (id: ModelId) => Promise<ModelDraw>, cachedSource?: ModelSource): Promise<ModelDraw> {
  const source = cachedSource ?? await loadM2ModelSource(id);
  const { textures, entry } = source;
  // Materials can change for a translucent draw; the parsed source also feeds
  // the portrait and remains immutable.
  const model = { ...source.model };
  const sequenceBounds = model.Sequences.map(sequence =>
    sequence.MaximumExtent.some((value, axis) => value !== sequence.MinimumExtent[axis])
      ? { ...source.bounds, MinimumExtent: sequence.MinimumExtent, MaximumExtent: sequence.MaximumExtent,
        BoundsRadius: sequence.BoundsRadius } : source.bounds);
  const childAssets = new Map<ModelId, Promise<ModelDraw>>();
  const dependencies = new Map(await Promise.all(Object.entries(entry.dependencies ?? {}).map(async ([path, child]) => {
    if (!childAssets.has(child)) childAssets.set(child, loadDependency ? loadDependency(child) : loadM2Model(child, gl));
    return [path, await childAssets.get(child)!] as const;
  })));
  const clips = new Map([...new Set(["Stand", "Walk", "Attack", "Death", "Spell", "Birth", entry.loop])].map(name => {
    const alias = entry.clipAliases?.[name];
    const props = entry.animationProps ?? [];
    const preferred = model.Sequences.findIndex(clip => clip.Name.trim().toLowerCase().startsWith(name.toLowerCase()) &&
      props.length > 0 && props.every(prop => clip.Name.toLowerCase().split(/[- ,]+/).includes(prop)));
    const aliased = alias ? model.Sequences.findIndex(clip => clip.Name.trim() === alias) : -1;
    const exact = model.Sequences.findIndex(clip => clip.Name.trim().toLowerCase() === name.toLowerCase());
    const index = aliased >= 0 ? aliased : preferred >= 0 ? preferred : exact >= 0 ? exact : model.Sequences.findIndex(clip => clip.Name.trim().toLowerCase().startsWith(name.toLowerCase()));
    if (index < 0 && name !== "Spell" && name !== "Birth" && !("staticStructure" in entry) && !("static" in entry) && !(name === "Walk" && "noWalk" in entry) && !(name === "Attack" && "noAttack" in entry) && !(name === "Death" && "noDeath" in entry)) throw new Error(`M2 缺少动画：${id}/${name}`);
    return [name, index];
  }));
  const spellSlam = model.Sequences.findIndex(sequence => /^attack slam\b/i.test(sequence.Name.trim()));
  if (gl.isContextLost()) throw new Error("WebGL 上下文已丢失，等待恢复后重新创建模型。");
  const renderer = new ModelRenderer(model);
  const applyLighting = installM2ModelLighting(renderer, gl);
  renderer.initGL(gl);
  const playback = createModelPlayback(renderer, model);
  const nested = dependencies.size ? createModelDependencies(renderer, model, new Set(dependencies.keys())) : undefined;
  const copper: [number, number, number] = [.74, .45, .19];
  const crimson: [number, number, number] = [.95, .08, .06];
  const blue: [number, number, number] = [.15, .3, .8];
  const stone: [number, number, number] = [96 / 255, 96 / 255, 96 / 255];
  const colors = { red: crimson, blue, stone, neutral: neutralColor, player: playerColor };
  let tint = copper;
  renderer.setTeamColor(copper);
  for (const [name, image] of textures) renderer.setTextureImageData(name, [image]);
  const nativeUp = new THREE.Matrix4().makeRotationX(-Math.PI / 2);
  const rotation = new THREE.Matrix4();
  const view = new THREE.Matrix4();
  const cameraPosition: [number, number, number] = [0, 0, 0];
  const cameraRotation: [number, number, number, number] = [0, 0, 0, 1];
  const cameraOrientation = new THREE.Quaternion();
  // Warcraft billboards lie in YZ (+X toward camera); Three's camera uses XY (+Z toward viewer).
  const billboardBasis = new THREE.Quaternion(-.5, -.5, -.5, .5);
  const orientation = new THREE.Matrix4();
  const normalMatrix = new THREE.Matrix3();
  // History-dependent emitters and attachments can extend beyond mesh bounds.
  // Cull only ordinary meshes whose full source bounds describe their output.
  const cullMesh = !model.ParticleEmitters.length && !model.ParticleEmitters2.length &&
    !model.RibbonEmitters.length && !dependencies.size;
  const frustum = new THREE.Frustum();
  const viewProjection = new THREE.Matrix4();
  const boundsBox = new THREE.Box3();
  const modelScale = entry.scale ?? (id === "H021" ? 0.014 : 0.007);
  const floor = (entry.baseZ ?? 0) * modelScale;
  const modelSize = new THREE.Vector3(modelScale, modelScale, modelScale);
  const opaqueMaterials = model.Materials;
  let translucentMaterials: typeof model.Materials | undefined;

  const draw = (camera: THREE.Camera, x: number, z: number, facing: number, elapsedMs: number, clip?: Clip, size = 1, lift = 0, color?: ModelTint, translucent = false,
    instance: InstanceOptions = { instanceId: "default", timeMs: elapsedMs }) => {
    const requested = clips.get(clip ?? entry.loop)!;
    let index = instance.sequence ?? (requested >= 0 ? requested : clip === "Spell" && spellSlam >= 0 ? spellSlam : clips.get(entry.loop)!);
    let animationMs = elapsedMs;
    const birth = clips.get("Birth")!;
    const effectBirth = entry.static && birth >= 0 && instance.sequence === undefined && (!clip || clip === "Stand");
    if (effectBirth) {
      const [start, end] = model.Sequences[birth].Interval;
      const duration = end - start;
      if (elapsedMs < duration || clips.get("Stand")! < 0) {
        index = birth;
        animationMs = Math.min(elapsedMs, duration);
      } else animationMs -= duration;
    }
    const substitute = requested < 0 && (clip === "Spell" ||
      ("staticStructure" in entry || "noAttack" in entry || "noDeath" in entry) && (clip === "Attack" || clip === "Death")) ? clip : undefined;
    const progress = substitute ? THREE.MathUtils.clamp(elapsedMs / (substitute === "Death" ? 720 : substitute === "Attack" ? 500 : 450), 0, 1) : undefined;
    modelSize.setScalar(modelScale * size);
    rotation.makeRotationY(facing).multiply(nativeUp)
      .scale(modelSize).setPosition(x, lift + .035 - (instance.nativeOrigin ? 0 : floor * size), z);
    if (instance.matrix) {
      rotation.copy(instance.matrix);
      modelSize.setFromMatrixScale(rotation);
    }
    view.multiplyMatrices(camera.matrixWorldInverse, rotation);
    const matrix = rotation.elements;
    const dx = camera.position.x - matrix[12];
    const dy = camera.position.y - matrix[13];
    const dz = camera.position.z - matrix[14];
    // Orthogonal model axes permit the inverse transform by projecting
    // the camera vector onto each scaled axis.
    cameraPosition[0] = (matrix[0] * dx + matrix[1] * dy + matrix[2] * dz) / (modelSize.x ** 2);
    cameraPosition[1] = (matrix[4] * dx + matrix[5] * dy + matrix[6] * dz) / (modelSize.y ** 2);
    cameraPosition[2] = (matrix[8] * dx + matrix[9] * dy + matrix[10] * dz) / (modelSize.z ** 2);
    cameraOrientation.setFromRotationMatrix(orientation.extractRotation(rotation)).invert().multiply(camera.quaternion).multiply(billboardBasis);
    cameraOrientation.toArray(cameraRotation);
    renderer.setCamera(cameraPosition, cameraRotation);
    const nextTint = color ? colors[color] : copper;
    if (nextTint !== tint) {
      tint = nextTint;
      renderer.setTeamColor(tint);
    }
    const opacity = instance.opacity ?? (translucent ? .5 : 1);
    if (opacity !== 1 && !translucentMaterials) {
      translucentMaterials = opaqueMaterials.map(material => ({ ...material, Layers: material.Layers.map(layer => {
        return { ...layer,
          Shading: (layer.Shading ?? 0) | mdx.LayerShading.NoDepthSet,
          FilterMode: (layer.FilterMode ?? 0) === mdx.FilterMode.None ? mdx.FilterMode.Blend : layer.FilterMode,
        };
      }) }));
    }
    model.Materials = opacity === 1 ? opaqueMaterials : translucentMaterials!;
    const state = playback.update(instance.instanceId, instance.timeMs, index, animationMs, rotation,
      effectBirth && index === birth || clip === "Death" || clip === "Attack" || clip === "Birth" || model.Sequences[index].NonLooping, instance.frozen,
      nested && ((delta, time, age) => nested.sample(instance.instanceId, index, rotation, delta, time, age)));
    const lightingTimeMs = instance.lightingTimeMs ?? instance.timeMs;
    applyLighting(sampleM2Lighting(lightingTimeMs).unit, normalMatrix.getNormalMatrix(rotation).elements, opacity, instance.vertexColor);
    let visible = true;
    if (cullMesh) {
      frustum.setFromProjectionMatrix(viewProjection.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
      boundsBox.min.fromArray(source.bounds.MinimumExtent);
      boundsBox.max.fromArray(source.bounds.MaximumExtent);
      visible = frustum.intersectsBox(boundsBox.applyMatrix4(rotation));
    }
    if (visible) renderer.render(view.elements as unknown as Matrix, camera.projectionMatrix.elements as unknown as Matrix, {});
    const children = nested?.children(instance.instanceId, state.visualTimeMs) ?? [];
    for (const child of children) {
      const asset = dependencies.get(child.path)!;
      asset(camera, 0, 0, 0, child.age, undefined, 1, 0, color, translucent,
        { instanceId: child.key, timeMs: state.visualTimeMs, matrix: child.transform, frozen: instance.frozen, lightingTimeMs, opacity });
    }
    return { frame: renderer.getFrame(), substitute, progress, bounds: sequenceBounds[index], matrix: rotation, ...state, children: children.length,
      attachmentPoint(name: string) {
        const requested = name.toLowerCase().split(/[\s,]+/);
        const attachment = model.Attachments.find(node => {
          const words = node.Name.toLowerCase().split(/[\s,]+/);
          return requested.every((word, index) => words[index] === word);
        });
        if (!attachment) return undefined;
        const native = renderer as unknown as { rendererData: { nodes: { matrix: Float32Array }[] } };
        return new THREE.Vector3().fromArray(attachment.PivotPoint)
          .applyMatrix4(new THREE.Matrix4().fromArray(native.rendererData.nodes[attachment.ObjectId].matrix)).applyMatrix4(rotation);
      },
    };
  };
  return Object.assign(draw, { source,
    history(): ModelHistory { return { playback: playback.snapshot(), nested: nested?.snapshot() }; },
    restoreHistory(history: ModelHistory) {
      playback.restore(history.playback);
      if (history.nested) nested!.restore(history.nested);
    },
    beginFrame() { playback.beginFrame(); nested?.beginFrame(); if (!loadDependency) for (const child of new Set(dependencies.values())) child.beginFrame(); },
    endFrame() { playback.endFrame(); nested?.endFrame(); if (!loadDependency) for (const child of new Set(dependencies.values())) child.endFrame(); },
    reset() { playback.reset(); nested?.reset(); if (!loadDependency) for (const child of new Set(dependencies.values())) child.reset(); },
    duration(clip: "Stand" | "Walk" | "Attack" | "Death" | "Spell" | "Birth") {
      const index = clips.get(clip)!;
      if (index < 0) return undefined;
      const [start, end] = model.Sequences[index].Interval;
      return end - start;
    },
    instanceCount: () => playback.instanceCount,
    dispose() {
      playback.reset();
      nested?.reset();
      if (!loadDependency) for (const child of new Set(dependencies.values())) child.dispose();
      disposeM2Renderer(renderer, gl);
    },
  });
}
