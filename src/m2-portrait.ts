import * as THREE from "three";
import { ModelRenderer, type model as mdx } from "war3-model";
import bindings from "./assets/m2/bindings.json" with { type: "json" };
import portraits from "./assets/m2/portraits.json" with { type: "json" };
import { type ModelId, loadM2ModelSource, playerColor, neutralColor } from "./m2-models.ts";
import { subscribeAssets } from "./m2-loading.ts";
import { createModelPlayback } from "./m2-model-playback.ts";
import { disposeM2Renderer } from "./m2-model-dispose.ts";

type Source = Awaited<ReturnType<typeof loadM2ModelSource>>;
type PortraitState = { team?: "player" | "neutral"; stone?: boolean; blue?: boolean; translucent?: boolean; hidden?: boolean; frozenAtMs?: number };
// The pinned war3-model 4.0.1 interpolator already handles linear, Hermite,
// Bezier and global tracks. Use it for the original camera as well as bones.
type CameraInterpolator = {
  interp: {
    vec3(out: Float32Array, track?: mdx.AnimVector): Float32Array | null;
    num(track?: mdx.AnimVector): number | null;
  };
};

export function createM2Portrait(container: HTMLElement, sourceFor: (asset: ModelId) => Source | undefined,
  options: { uiPlane?: true } = {}) {
  const canvas = document.createElement("canvas");
  canvas.className = "portrait-canvas";
  canvas.setAttribute("aria-hidden", "true");
  canvas.hidden = true;
  container.append(canvas);
  const camera = new THREE.PerspectiveCamera();
  camera.up.set(0, 0, 1);
  const identity = new THREE.Matrix4();
  const target = new THREE.Vector3();
  const offset = new THREE.Vector3();
  const translation = new Float32Array(3);
  const cameraPosition: [number, number, number] = [0, 0, 0];
  const cameraRotation: [number, number, number, number] = [0, 0, 0, 1];
  let gl: WebGL2RenderingContext | null | undefined;
  let renderer: ModelRenderer | undefined;
  let playback: ReturnType<typeof createModelPlayback> | undefined;
  let source: Source | undefined;
  let viewCamera: Source["model"]["Cameras"][number];
  let selected: string | undefined;
  let sequence = 0;
  let selectedAt = 0;
  let frozenAt: number | undefined;
  let lastTime = -1;
  let lastStyle = "";
  let contextLost = false;
  let requestedAsset: ModelId | undefined;
  let loadedSource: Source | undefined;
  let loadToken = 0;
  let failedLoad = false;
  const unsubscribe = subscribeAssets(state => {
    // The shared loading panel owns retry. Resume this request after that
    // explicit retry has cleared the failed network resources.
    if (failedLoad && !state.failures.length && !state.pending) {
      requestedAsset = undefined;
      failedLoad = false;
    }
  });

  function clear() {
    playback?.reset();
    if (renderer) disposeM2Renderer(renderer, gl!);
    renderer = undefined;
    playback = undefined;
    source = undefined;
    canvas.hidden = true;
    lastTime = -1;
  }
  function syncCamera() {
    const nativeCamera = viewCamera;
    const interp = (renderer as unknown as CameraInterpolator).interp;
    camera.position.fromArray(nativeCamera.Position);
    const positionTrack = interp.vec3(translation, nativeCamera.Translation);
    if (positionTrack) camera.position.add(offset.fromArray(positionTrack));
    target.fromArray(nativeCamera.TargetPosition);
    const targetTrack = interp.vec3(translation, nativeCamera.TargetTranslation);
    if (targetTrack) target.add(offset.fromArray(targetTrack));
    camera.up.set(0, options.uiPlane ? 1 : 0, options.uiPlane ? 0 : 1);
    camera.lookAt(target);
    const roll = interp.num(nativeCamera.Rotation);
    if (roll) camera.rotateZ(roll);
    camera.aspect = canvas.width / canvas.height;
    camera.fov = nativeCamera.FieldOfView * 180 / Math.PI;
    camera.near = nativeCamera.NearClip;
    camera.far = nativeCamera.FarClip;
    camera.updateProjectionMatrix();
    camera.updateMatrixWorld();
    camera.position.toArray(cameraPosition);
    camera.quaternion.toArray(cameraRotation);
    renderer!.setCamera(cameraPosition, cameraRotation);
  }
  canvas.addEventListener("webglcontextlost", event => {
    event.preventDefault();
    contextLost = true;
    canvas.hidden = true;
    container.dataset.portraitStatus = "context-lost";
  });
  canvas.addEventListener("webglcontextrestored", () => {
    // Resources belonging to the lost context are no longer usable.
    renderer = undefined;
    playback = undefined;
    source = undefined;
    contextLost = false;
    lastTime = -1;
  });

  return {
    update(contentId: string | undefined, timeMs: number, state: PortraitState = {}) {
      if (selected !== contentId || timeMs < selectedAt) {
        selected = contentId;
        selectedAt = timeMs;
        frozenAt = undefined;
        playback?.reset();
        lastTime = -1;
      }
      const box = container.getBoundingClientRect();
      if (state.hidden || !contentId || !box.width || !box.height || contextLost) {
        if (!canvas.hidden) playback?.reset();
        canvas.hidden = true;
        lastTime = -1;
        return;
      }
      const binding = (bindings as Record<string, { asset: ModelId }>)[contentId];
      const portrait = (portraits as Record<string, { asset: ModelId; source: string }>)[contentId];
      const asset = portrait?.asset ?? binding?.asset;
      if (asset !== requestedAsset) {
        const token = ++loadToken;
        requestedAsset = asset;
        loadedSource = undefined;
        failedLoad = false;
        if (renderer) clear();
        if (asset && (portrait?.source === "dedicated" || options.uiPlane)) {
          void loadM2ModelSource(asset).then(result => {
            if (loadToken === token) loadedSource = result;
          }).catch(error => {
            if (loadToken !== token) return;
            failedLoad = true;
            container.dataset.portraitStatus = "load-failed";
            container.dataset.portraitError = String(error);
          });
        }
      }
      const next = loadedSource ?? (asset && sourceFor(asset));
      if (!next || !next.model.Cameras.length && !options.uiPlane) {
        if (renderer) clear();
        container.dataset.portraitStatus = failedLoad ? "load-failed" :
          portrait?.source === "static-icon" || next ? "no-native-camera" : "loading";
        return;
      }
      if (next !== source) {
        clear();
        if (gl === undefined) gl = canvas.getContext("webgl2", { alpha: true, antialias: true });
        if (!gl) {
          container.dataset.portraitStatus = "webgl-unavailable";
          return;
        }
        source = next;
        // The scene changes material opacity for replicas. The portrait owns
        // its material list while sharing source geometry and decoded pixels.
        const model = { ...source.model, Materials: source.model.Materials.map(material => ({
          ...material, Layers: material.Layers.map(layer => ({ ...layer })),
        })) };
        if (options.uiPlane) {
          // Warcraft frame models are authored in XY and have no portrait camera.
          model.Cameras = [{ Name: "UI plane", Position: new Float32Array([0, .03, 3]),
            TargetPosition: new Float32Array([0, .03, .5]), FieldOfView: .14, NearClip: .001, FarClip: 10 }];
          selectedAt = timeMs;
        }
        viewCamera = model.Cameras[0];
        renderer = new ModelRenderer(model);
        renderer.initGL(gl);
        for (const [name, image] of source.textures) renderer.setTextureImageData(name, [image]);
        const props = "animationProps" in source.entry ? source.entry.animationProps as string[] : [];
        const candidates = model.Sequences.map((clip, index) => ({ clip, index }));
        const preferred = (name: string) => candidates.find(({ clip }) =>
          clip.Name.trim().toLowerCase().startsWith(name) &&
          props.every(prop => clip.Name.toLowerCase().split(/[- ,]+/).includes(prop)));
        sequence = (preferred("portrait") ?? preferred("stand") ?? candidates[0]).index;
        playback = createModelPlayback(renderer, model);
        container.dataset.portraitAsset = asset!;
        delete container.dataset.portraitError;
        container.dataset.portraitCamera = model.Cameras[0].Name;
        container.dataset.portraitSequence = model.Sequences[sequence].Name;
      }
      const density = Math.min(devicePixelRatio, 2);
      const width = Math.max(1, Math.round(box.width * density));
      const height = Math.max(1, Math.round(box.height * density));
      const resized = canvas.width !== width || canvas.height !== height;
      if (resized) { canvas.width = width; canvas.height = height; }
      const style = `${state.team}:${!!state.stone}:${!!state.blue}:${!!state.translucent}`;
      if (timeMs === lastTime && style === lastStyle && !resized && !canvas.hidden) return;
      if (state.stone) frozenAt ??= state.frozenAtMs ?? timeMs;
      else frozenAt = undefined;
      const age = Math.max(0, (frozenAt ?? timeMs) - selectedAt);
      playback!.beginFrame();
      playback!.update("portrait", timeMs, sequence, age, identity, false, !!state.stone, undefined, syncCamera);
      const color = state.team === "neutral" ? neutralColor : state.team === "player" ? playerColor : undefined;
      renderer!.setTeamColor(state.stone ? [.376, .376, .376] : state.blue ? [.15, .3, .8] : color ?? [.74, .45, .19]);
      gl!.viewport(0, 0, width, height);
      gl!.disable(gl!.SCISSOR_TEST);
      gl!.depthFunc(gl!.LEQUAL);
      gl!.depthMask(true);
      gl!.clearColor(.035, .045, .04, options.uiPlane ? 0 : 1);
      gl!.clear(gl!.COLOR_BUFFER_BIT | gl!.DEPTH_BUFFER_BIT);
      renderer!.render(camera.matrixWorldInverse.elements as never, camera.projectionMatrix.elements as never, {});
      playback!.endFrame();
      canvas.style.opacity = state.translucent ? ".5" : "1";
      canvas.hidden = false;
      container.dataset.portraitStatus = "animated";
      container.dataset.portraitFrame = String(renderer!.getFrame());
      lastTime = timeMs;
      lastStyle = style;
    },
    dispose() {
      ++loadToken;
      loadedSource = undefined;
      unsubscribe();
      clear();
    },
  };
}
