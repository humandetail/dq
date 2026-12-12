import { shops, shopUnlockWave, shopVisible } from "./game/m2/shops.ts";
import { mapObjects } from "./game/v17/catalog.ts";
import { appearanceChoice, appearanceSlots } from "./game/m2/appearance.ts";
import * as THREE from "three";
import { enemyFacingVector } from "./game/m2/movement.ts";
import { map, gridSize, terrain, type Point } from "./game/m2/map.ts";
import { heroModelScale } from "./game/m2/hero.ts";
import { weapons, weaponScheduleRate } from "./game/m2/combat.ts";
import { cardTemplates, directBuilds, towerLevels } from "./game/m2/content.ts";
import { canSeeEnemy, diseasePulseTargets, inspectBuildPlacement, troopAuraAffects, troopAuraInRange, troopAuraSkill, type Match, type Action } from "./game/m2/match.ts";

export type BuildSelection = { label: string; action: Omit<Extract<Action, { type: "build-card" }>, "point"> | Omit<Extract<Action, { type: "build-worker-tower" }>, "point"> };
import bindings from "./assets/m2/bindings.json" with { type: "json" };
import groundItems from "./assets/m2/ground-items.json" with { type: "json" };
import { loadM2Model, loadM2ModelSource, type ModelId, type ModelSource, type ModelDraw } from "./m2-models.ts";
import { addM2Terrain } from "./m2-terrain.ts";
import { createM2Shadows } from "./m2-shadows.ts";
import { createM2Lightning } from "./m2-lightning.ts";
import unitVisuals from "./assets/m2/unit-visuals.json" with { type: "json" };
import { sampleM2Lighting } from "./m2-lighting.ts";

const scale = 1 / 100;
const toWorld = (value: number) => value * scale;

export type CameraView = { preset: "oblique" | "top" | "custom"; yaw: number; zoom: number };
export type M2TargetShape = { type: "circle"; center: Point; radius: number } |
  { type: "line"; from: Point; to: Point } |
  { type: "sweep"; from: Point; to: Point; range: number; radiusStart: number; radiusEnd: number; transverse?: boolean };
export type M2TargetPreview = {
  castRange?: { center: Point; radius: number };
  shape?: M2TargetShape | { type: "group"; shapes: M2TargetShape[] };
  eligibleIds?: readonly number[];
  targetId?: number;
  valid: boolean;
  buildOverlay?: boolean;
};

export async function createM2Scene(canvas: HTMLCanvasElement, place: (point: Point) => void,
  previewChanged: (message: string) => void, viewChanged: (view: CameraView) => void, initialState: Match | undefined) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
  const models = new Map<ModelId, ModelDraw>();
  const histories = new Map<ModelId, ReturnType<ModelDraw["history"]>>();
  const sources = new Map<ModelId, Promise<ModelSource>>();
  const requests = new Map<ModelId, Promise<ModelDraw>>();
  const wantedModels = new Set<ModelId>();
  const failedModels = new Set<ModelId>();
  const obsoleteContext = new Error("模型加载所属的 WebGL 上下文已失效。");
  let nativeGeneration = 0;
  let contextLost = false;
  let disposed = false;
  function contextStatus(status: "lost" | "restoring" | "ready" | "error", error?: unknown) {
    canvas.dataset.contextStatus = status;
    if (error === undefined) delete canvas.dataset.contextError;
    else canvas.dataset.contextError = String(error);
  }
  contextStatus("ready");
  const bindingById = bindings as Record<string, { asset: ModelId; size: number; nativeScale?: number }>;
  const sourceUnits = unitVisuals as Record<string, { modelScale?: number; selectionScale: number; flyHeight?: number }>;
  const groundItemBindings: Record<string, { asset: string; original: string; size: number }> = groundItems.items;
  const groundHitBoxes = new Map<number, { left: number; right: number; top: number; bottom: number }>();
  const unitHitBoxes = new Map<number, { left: number; right: number; top: number; bottom: number }>();
  const groundCorner = new THREE.Vector3();
  let modelScope = "scene";
  function requestModel(id: ModelId, generation = nativeGeneration): Promise<ModelDraw> {
    if (disposed || contextLost || generation !== nativeGeneration) return Promise.reject(obsoleteContext);
    wantedModels.add(id);
    if (!requests.has(id)) {
      requests.set(id, (async () => {
        if (!sources.has(id)) sources.set(id, loadM2ModelSource(id).catch(error => { sources.delete(id); throw error; }));
        const source = await sources.get(id)!;
        if (disposed || contextLost || generation !== nativeGeneration) throw obsoleteContext;
        const model = await loadM2Model(id, renderer.getContext(), dependency => requestModel(dependency, generation), source);
        if (disposed || contextLost || generation !== nativeGeneration) { model.dispose(); throw obsoleteContext; }
        const history = histories.get(id);
        if (history) { model.restoreHistory(history); histories.delete(id); }
        models.set(id, model);
        return model;
      })().catch(error => {
        if (!disposed && !contextLost && generation === nativeGeneration) {
          failedModels.add(id);
          canvas.dataset.assetError = String(error);
        }
        throw error;
      }));
    }
    return requests.get(id)!;
  }
  async function retryModels() {
    if (canvas.dataset.contextStatus === "error") return retryNativeModels();
    const failed = [...failedModels];
    for (const id of failed) { requests.delete(id); failedModels.delete(id); }
    await Promise.all(failed.map(id => requestModel(id)));
    delete canvas.dataset.assetError;
  }
  async function retryNativeModels() {
    const generation = ++nativeGeneration;
    for (const model of models.values()) model.dispose();
    models.clear();
    requests.clear();
    failedModels.clear();
    contextStatus("restoring");
    try {
      const surface = await terrainReady;
      if (disposed || contextLost || generation !== nativeGeneration) return;
      if ("restoreNativeModels" in surface) surface.restoreNativeModels();
      await Promise.all([...wantedModels].map(id => requestModel(id, generation)));
      if (disposed || contextLost || generation !== nativeGeneration) return;
      delete canvas.dataset.assetError;
      contextStatus("ready");
    } catch (error) {
      if (disposed || contextLost || generation !== nativeGeneration) return;
      contextStatus("error", error);
      throw error;
    }
  }
  const onContextLost = (event: Event) => {
    event.preventDefault();
    contextLost = true;
    nativeGeneration++;
    // The browser already released this context's GPU handles. Retain only
    // immutable sources; deleting old handles after restore is invalid WebGL.
    for (const [id, model] of models) histories.set(id, model.history());
    models.clear();
    requests.clear();
    contextStatus("lost");
  };
  const onContextRestored = () => {
    contextLost = false;
    void retryNativeModels().catch(() => {}); // The loading panel owns the explicit retry.
  };
  canvas.addEventListener("webglcontextlost", onContextLost);
  canvas.addEventListener("webglcontextrestored", onContextRestored);
  async function preloadMatch(state: Match) {
    const unitIds = new Set([
      "worker-blink-caster", "worker-blink-target", "queen-blink",
      ...shops.filter(shop => shopVisible(shop, state)).map(shop => shop.id),
      appearanceChoice("worker", state.appearance?.worker)?.unitId ?? "w001",
      appearanceChoice("circle", state.appearance?.circle)?.unitId ?? "w000",
      state.appearance?.wings,
      state.appearance?.accent,
    ]);
    for (const slot of appearanceSlots) for (const model of appearanceChoice(slot,state.appearance?.[slot])?.models ?? []) unitIds.add(model.id);
    if (Object.keys(state.natureTrees ?? {}).length) unitIds.add("q143");
    if (state.structures.some(tower=>tower.hero?.ranks.A397 && state.queue.nowUs>=(tower.mistCurseReadyUs ?? Infinity))) unitIds.add("mist-curse");
    for (const flag of state.lanterns??[]) unitIds.add(flag.templateId);
    for (const tower of state.structures) {
      unitIds.add(tower.templateId);
      if (tower.hero?.ranks.A372) unitIds.add("T583");
      if (tower.hero?.ranks.A105) { unitIds.add("T578"); unitIds.add("T562"); }
      if (tower.hero?.ranks.A106) unitIds.add("T2412");
      if (tower.hero?.ranks.A191) { unitIds.add("willow-wisp"); unitIds.add("willow-wisp-skin"); }
      if (tower.hero?.ranks.A198) unitIds.add("A198");
      if (tower.hero?.ranks.A028) unitIds.add("light-strike-earthquake");
      if (tower.hero?.ranks.A115) for (const id of ["A115", "A115G103", "huskar-vitality", "huskar-vitality-skin"]) unitIds.add(id);
      if (tower.hero?.ranks.A086) unitIds.add("centaur-stomp");
      if (tower.hero?.ranks.A087) unitIds.add("centaur-double-edge");
      if (tower.hero?.ranks.A088) unitIds.add("centaur-inner-fire");
      if (tower.hero?.ranks.A171) for (const id of ["jakiro-crystal", "jakiro-ice-nova", "jakiro-ice-boom-skin", "jakiro-ice-skin", "jakiro-ice-target-skin"]) unitIds.add(id);
      if (tower.hero?.ranks.A172) for (const id of ["jakiro-fire-skin", "jakiro-fire-cast", "jakiro-fire", "jakiro-fire-embers", "jakiro-fire-target"]) unitIds.add(id);
      if (tower.hero?.ranks.A195) for (const id of ["T216", "T398"]) unitIds.add(id);
      if (tower.hero?.ranks.A197) for (const id of ["calldown_flyup", "calldown_flydown", "calldown_4", "jijie", "VolcanoMissile", "gyro-calldown-mark-skin", "gyro-calldown-ground-skin", "gyro-calldown-burst-skin"]) unitIds.add(id);
      if (tower.hero?.ranks.A107) for (const id of ["zeus-wrath", "zeus-wrath-skin", "zeus-wrath-caster"]) unitIds.add(id);
      if (tower.chakram) unitIds.add(tower.templateId==="G332"?"q145":"q142");
      if (tower.flamebreak) unitIds.add("q141");
      if (tower.fireflyIntro) { unitIds.add("q119"); unitIds.add("bat-plane-fire"); }
      if (tower.iceVortexTimer!==undefined) unitIds.add("ice-vortex");
      if (tower.pudgeHook) { unitIds.add("q111"); unitIds.add("q113"); unitIds.add("q114"); }
      if (tower.painStacks !== undefined) { unitIds.add("q048"); unitIds.add("q049"); }
      if (tower.ballLightning) unitIds.add(tower.ballLightning.visual);
      if (tower.fireSpirits) unitIds.add(tower.fireSpirits.visual);
      if (tower.supernova) unitIds.add(tower.supernova.visual);
      if (tower.naturesAid) unitIds.add(tower.templateId === "G093" ? "b202" : "b195");
      if (tower.frozenSigil) { unitIds.add(tower.frozenSigil.visual); unitIds.add("tusk-sigil-aura"); }
      if (tower.iceShards) unitIds.add("q074");
      if (tower.emp) unitIds.add(tower.emp.visual);
      if (tower.meteor) unitIds.add(tower.meteor.visual);
      if (tower.invoker) for (const id of ["T491", "T494", "T497", "T501", "T504", "T507"]) unitIds.add(id);
      for (const remnant of tower.stormRemnants ?? []) unitIds.add(remnant.visual);
    }
    for (const summon of state.summons ?? []) unitIds.add(summon.templateId);
    for (const detector of state.detectors ?? []) unitIds.add(detector.templateId);
    for (const enemy of state.enemies) {
      unitIds.add(enemy.unitId);
      if (enemy.hexForm) unitIds.add(enemy.hexForm);
    }
    for (const effect of state.battleAnimations ?? []) unitIds.add(effect.unitId);
    for (const item of state.inventory ?? []) {
      if (item.itemId === "i132") unitIds.add("muramasa-cleave");
      if (item.itemId === "i302") unitIds.add("item-starfall");
      if (item.itemId === "i322") unitIds.add("T077");
      if (item.itemId === "i316") { unitIds.add("conquest-melee"); unitIds.add("conquest-ranged"); }
    }
    for (const barrier of state.iceBarriers ?? []) unitIds.add(barrier.skin ? "O002" : "O001");
    for (const wall of Object.values(state.iceWalls ?? {})) unitIds.add(wall.visual);
    for (const mine of Object.values(state.techiesMines ?? {})) unitIds.add(mine.kind === "land" ? "q337" : mine.kind === "remote" ? "q339" : "otot");
    for (const event of state.queue.pending) if (event.payload.type === "arcane-bolt") unitIds.add(event.payload.visual);
    for (const event of state.queue.pending) if (event.payload.type === "feather-arrow") unitIds.add("feather-arrow");
    for (const event of state.queue.pending) if (event.payload.type === "spell-sweep" && event.payload.sweep.visual) unitIds.add(event.payload.sweep.visual);
    for (const event of state.queue.pending) if (event.payload.type === "weapon-impact") {
      const shot = event.payload.shot;
      if (shot.sourceTemplate === "G115" && shot.orbBonus) unitIds.add("A333");
      if (shot.sourceTemplate === "H066" || shot.sourceTemplate === "G093")
        unitIds.add(shot.impetusPaid ? shot.sourceTemplate === "G093" ? "A274" : "A267" :
          shot.sourceTemplate === "G093" ? "enchantress-missile-skin" : "enchantress-missile");
    }
    const assets = new Set<ModelId>();
    for (const drop of [...(state.inventory ?? []).filter(item => item.slot === null).map(item => item.itemId),
      ...state.cards.filter(card => card.slot === null).map(card => card.card)]) {
      assets.add(groundItemBindings[drop].asset as ModelId);
    }
    for (const id of unitIds) {
      const asset = id && bindingById[id]?.asset;
      if (asset) assets.add(asset);
    }
    await Promise.all([...assets].map(id => requestModel(id)));
    canvas.dataset.activeAssets = String([...assets].filter(id => models.has(id)).length);
  }
  function modelFor(unitId: string, scope = modelScope) {
    const binding = bindingById[unitId];
    if (!binding) return;
    const model = models.get(binding.asset);
    if (!model) { void requestModel(binding.asset).catch(() => {}); return; }
    let drawIndex = 0;
    const nativeScale = binding.nativeScale ?? sourceUnits[unitId]?.modelScale;
    const unit = mapObjects.units[unitId];
    const vertexColor = ["red","green","blue"].map(channel => Number(unit?.[channel] ?? 255) / 255);
    return { model(...args: Parameters<typeof model>) {
      args[10] = { ...args[10], vertexColor: args[10]?.vertexColor ?? vertexColor, instanceId: `${scope}:${unitId}:${drawIndex++}`, timeMs: (current?.queue.nowUs ?? 0) / 1000,
        nativeOrigin: nativeScale !== undefined };
      return model(...args);
    }, duration: model.duration, lift: toWorld(unitId === "G117" ? 80 : Number(unit?.moveHeight ?? sourceUnits[unitId]?.flyHeight ?? 0)),
      size: nativeScale === undefined ? binding.size : nativeScale * scale / model.source.entry.scale! };
  }
  function towerScale(tower: Pick<Match["structures"][number], "hero" | "templateId" | "bloodlust" | "giantRingTimer">, nowUs: number) {
    const original = sourceUnits[tower.templateId]?.modelScale;
    // A069 calls SetUnitScale with an absolute scale. Replace the source base
    // scale, then apply temporary bloodlust; do not multiply the base twice.
    const growth = heroModelScale(tower.hero, tower.templateId) /
      (tower.hero?.growthBonus && original !== undefined ? original : 1);
    return growth * (tower.giantRingTimer===undefined ? 1 : 1.6) * (nowUs < (tower.bloodlust?.untilUs ?? 0) ? tower.bloodlust?.modelScale ?? 1.2 : 1);
  }
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5));
  const scene = new THREE.Scene();
  scene.background = new THREE.Color("#23373b");
  const overview = new THREE.OrthographicCamera();
  const tactical = new THREE.PerspectiveCamera(46, 1, .1, 200);
  let camera: THREE.OrthographicCamera | THREE.PerspectiveCamera = tactical;
  const defaultFocus = terrain
    ? new THREE.Vector3(toWorld((map.worker.x + map.entry.x) / 2), 0, toWorld((map.worker.y + map.entry.y) / 2))
    : new THREE.Vector3(0, 0, -1.6);
  const focus = defaultFocus.clone();
  const offset = new THREE.Vector3();
  const defaultPitch = THREE.MathUtils.degToRad(50);
  const defaultZoom = 1.4;
  const minPitch = THREE.MathUtils.degToRad(18);
  const defaultYaw = Math.PI;
  let zoom = defaultZoom;
  let cameraHeight = 500;
  const cameraDistance = Math.hypot(28, 15);
  let yaw = defaultYaw;
  let pitch = defaultPitch;
  let orbit = false;
  const ray = new THREE.Raycaster();
  const ground = new THREE.Plane(new THREE.Vector3(0, 1, 0), 0);
  const size = new THREE.Vector2();
  const hit = new THREE.Vector3();
  const ambient = new THREE.AmbientLight();
  const sun = new THREE.DirectionalLight();
  scene.add(ambient, sun);
  const terrainReady = addM2Terrain(scene, renderer.getContext());
  const [surface, shadows, lightning] = await Promise.all([terrainReady, createM2Shadows(scene), createM2Lightning(scene), initialState && preloadMatch(initialState)]);
  canvas.dataset.terrainGrid = `${surface.cellsX}x${surface.cellsY}`;
  canvas.dataset.terrainDoodads = `${surface.trees}+${surface.plants}`;
  const environment = "leaves" in surface ? surface : undefined;
  if (environment) canvas.dataset.terrainEnvironment = `${environment.leaves}+${environment.lights}`;

  // Warcraft north is +Z here. Mirror the shared Three/MDX canvas so east is right
  // without changing either renderer's triangle winding.
  canvas.style.transform = "scaleX(-1)";
  const screenProjection = new THREE.Matrix4();
  function project() {
    const overhead = Math.abs(pitch - Math.PI / 2) < 1e-6;
    camera = overhead ? overview : tactical;
    camera.zoom = overhead ? zoom : zoom * Math.min(1, tactical.aspect / 1.15);
    const cosPitch = Math.cos(pitch), sinPitch = Math.sin(pitch);
    offset.set(-Math.sin(yaw) * cosPitch, sinPitch, Math.cos(yaw) * cosPitch).multiplyScalar(cameraDistance);
    // An explicit up vector keeps the exact overhead view stable at any heading.
    camera.up.set(Math.sin(yaw) * sinPitch, cosPitch, -Math.cos(yaw) * sinPitch);
    // Change height along the view axis to keep the selected ground point centered.
    if (!overhead) offset.multiplyScalar(1 + toWorld(cameraHeight - 500) / (cameraDistance * sinPitch));
    camera.position.copy(focus).add(offset);
    canvas.dataset.cameraHeight = String(cameraHeight);
    camera.lookAt(focus);
    camera.updateProjectionMatrix();
    camera.updateMatrixWorld();
    hover = pointer ? pointAt(pointer) : undefined;
    const preset = overhead ? "top" :
      Math.abs(pitch - defaultPitch) < 1e-6 ? "oblique" : "custom";
    const heading = (Math.round(THREE.MathUtils.radToDeg(yaw)) % 360 + 360) % 360;
    canvas.dataset.cameraYaw = String(heading);
    canvas.dataset.cameraPitch = String(THREE.MathUtils.radToDeg(pitch));
    canvas.dataset.cameraZoom = String(zoom);
    canvas.dataset.cameraFocus = `${focus.x},${focus.z}`;
    screenProjection.makeScale(-1, 1, 1).multiply(camera.projectionMatrix).multiply(camera.matrixWorldInverse);
    canvas.dataset.cameraProjection = screenProjection.elements.join(",");
    viewChanged({ preset, yaw: heading, zoom });
  }

  const towerGeometry = new THREE.CylinderGeometry(.36, .7, .85, 8);
  const towerMaterial = new THREE.MeshStandardMaterial({ color: "#8fd4ac" });
  const constructionMaterial = new THREE.MeshStandardMaterial({ color: "#e5ab65", wireframe: true });
  const enemyGeometry = new THREE.IcosahedronGeometry(.14, 0);
  const enemyMaterial = new THREE.MeshStandardMaterial({ color: "#ed8666" });
  const meshes = new Map<number, THREE.Mesh>();
  const workerMarker = new THREE.Mesh(new THREE.RingGeometry(.16, .19, 24),
    new THREE.MeshBasicMaterial({ color: "#ffe17d" }));
  workerMarker.rotation.x = -Math.PI / 2;
  scene.add(workerMarker);
  const projectedTitle = new THREE.Vector3();
  const fingerDisplays = new Map<number, HTMLSpanElement>();
  const walrusCaptions = new Map<string, HTMLSpanElement>();
  const projectedPoint = new THREE.Vector3();
  const combatGeometry = new THREE.BufferGeometry();
  const combatVertices = new Float32Array(512 * 3);
  const combatPositions = new THREE.BufferAttribute(combatVertices, 3).setUsage(THREE.DynamicDrawUsage);
  combatGeometry.setAttribute("position", combatPositions);
  const combatLines = new THREE.LineSegments(combatGeometry, new THREE.LineBasicMaterial({
    color: "#ffe095", depthTest: false,
  }));
  combatLines.frustumCulled = false;
  scene.add(combatLines);
  const rangePoints = Array.from({ length: 96 }, (_, i) => {
    const angle = i * 2 * Math.PI / 96;
    return new THREE.Vector3(Math.cos(angle), 0, Math.sin(angle));
  });
  const rangeRing = new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints(rangePoints),
    new THREE.LineBasicMaterial({ color: "#f6d88e", transparent: true, opacity: .8, depthTest: false }));
  rangeRing.visible = false;
  scene.add(rangeRing);
  let targetPreview: M2TargetPreview | undefined;
  const castRing = new THREE.LineLoop(rangeRing.geometry,
    new THREE.LineDashedMaterial({ color: "#f6d88e", dashSize: .25, gapSize: .16, transparent: true, opacity: .65, depthTest: false }));
  castRing.computeLineDistances();
  const targetOutline = new THREE.LineSegments(new THREE.BufferGeometry(),
    new THREE.LineBasicMaterial({ transparent: true, opacity: .9, depthTest: false }));
  const targetDirection = new THREE.LineSegments(new THREE.BufferGeometry(), targetOutline.material);
  const eligibleMarkers = new THREE.LineSegments(new THREE.BufferGeometry(),
    new THREE.LineBasicMaterial({ color: "#9edfff", transparent: true, opacity: .65, depthTest: false }));
  const targetMarker = new THREE.LineLoop(rangeRing.geometry, targetOutline.material);
  const targeting = new THREE.Group();
  targeting.add(castRing, targetOutline, targetDirection, eligibleMarkers, targetMarker);
  targeting.visible = false;
  const targetingScene = new THREE.Scene();
  targetingScene.add(targeting);
  for (const line of [targetOutline, targetDirection, eligibleMarkers]) line.frustumCulled = false;
  function updatePreviewLine(line: THREE.Line, points: readonly Point[], height = .16) {
    let positions = line.geometry.getAttribute("position") as THREE.BufferAttribute | undefined;
    if (!positions || positions.count < points.length) {
      line.geometry.dispose();
      line.geometry = new THREE.BufferGeometry();
      positions = new THREE.BufferAttribute(new Float32Array(points.length * 3), 3).setUsage(THREE.DynamicDrawUsage);
      line.geometry.setAttribute("position", positions);
    }
    points.forEach((point, index) => positions!.setXYZ(index, toWorld(point.x), height, toWorld(point.y)));
    positions.needsUpdate = true;
    line.geometry.setDrawRange(0, points.length);
    line.visible = points.length > 0;
  }
  let matchId: string | undefined;
  let drag: { id: number; clientX: number; clientY: number; rotate: boolean; pendingTouch: boolean } | undefined;
  const touches = new Map<number, { clientX: number; clientY: number }>();
  let suppressTouchClick = false;
  let pointer: { clientX: number; clientY: number } | undefined;

  let edgePointer: { clientX: number; clientY: number } | undefined;
  let lastCameraFrame = performance.now();
  globalThis.addEventListener("blur", () => { edgePointer = undefined; });

  let hover: Point | undefined;
  let selection: BuildSelection | undefined;
  let selectedWolf: number | undefined;
  let choosingPoint = false;
  let current: Match | undefined;
  const knownTowers = new Map<number, Point & { templateId: string; modelScale: number }>();
  const towerExits: (Point & { id: number; templateId: string; modelScale: number; atUs: number })[] = [];
  const buildLines = new THREE.Group();
  const gridLines = new THREE.Group();
  scene.add(buildLines, gridLines);
  const boundaryMaterial = new THREE.LineBasicMaterial({ color: "#dfd39b", transparent: true, opacity: .8 });
  const gridMaterial = new THREE.LineBasicMaterial({ color: "#c2df91", transparent: true, opacity: .24 });
  for (const area of terrain ? [] : map.buildAreas) {
    const outline = [[area.minX, area.minY], [area.maxX, area.minY], [area.maxX, area.maxY], [area.minX, area.maxY]];
    buildLines.add(new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints(outline.map(([x, y]) =>
      new THREE.Vector3(toWorld(x), .04, toWorld(y)))), boundaryMaterial));
    const lines: THREE.Vector3[] = [];
    for (let x = area.minX; x <= area.maxX; x += gridSize) {
      lines.push(new THREE.Vector3(toWorld(x), .035, toWorld(area.minY)), new THREE.Vector3(toWorld(x), .035, toWorld(area.maxY)));
    }
    for (let y = area.minY; y <= area.maxY; y += gridSize) {
      lines.push(new THREE.Vector3(toWorld(area.minX), .035, toWorld(y)), new THREE.Vector3(toWorld(area.maxX), .035, toWorld(y)));
    }
    gridLines.add(new THREE.LineSegments(new THREE.BufferGeometry().setFromPoints(lines), gridMaterial));
  }
  const previewMaterial = new THREE.MeshBasicMaterial({ color: "#9ceaa0", transparent: true, opacity: .5, depthWrite: false });
  const footprint = new THREE.Mesh(new THREE.RingGeometry(.68, .74, 48), previewMaterial);
  footprint.rotation.x = -Math.PI / 2;
  const preview = new THREE.Group();
  preview.add(footprint);
  preview.visible = false;
  scene.add(preview);

  function pointAt(event: Pick<MouseEvent, "clientX" | "clientY">) {
    const box = canvas.getBoundingClientRect();
    ray.setFromCamera(new THREE.Vector2(1 - (event.clientX - box.left) / box.width * 2,
      1 - (event.clientY - box.top) / box.height * 2), camera);
    return ray.ray.intersectPlane(ground, hit) ? { x: hit.x / scale, y: hit.z / scale } : undefined;
  }

  function panView(deltaX: number, deltaY: number) {
    const box = canvas.getBoundingClientRect();
    const previous = pointAt({ clientX: box.left + box.width / 2, clientY: box.top + box.height / 2 });
    const next = pointAt({ clientX: box.left + box.width / 2 + deltaX, clientY: box.top + box.height / 2 + deltaY });
    if (!previous || !next) return;
    focus.x = THREE.MathUtils.clamp(focus.x + (previous.x - next.x) * scale, toWorld(map.bounds.minX), toWorld(map.bounds.maxX));
    focus.z = THREE.MathUtils.clamp(focus.z + (previous.y - next.y) * scale, toWorld(map.bounds.minY), toWorld(map.bounds.maxY));
    project();
  }

  canvas.addEventListener("pointerdown", event => {
    const touch = event.pointerType === "touch";
    if (touch) {
      touches.set(event.pointerId, event);
      canvas.setPointerCapture(event.pointerId);
      if (touches.size > 1) {
        suppressTouchClick = true;
        return;
      }
      suppressTouchClick = false;
    } else {
      if (event.button !== 1 && !(orbit && event.button === 0)) return;
      event.preventDefault();
      canvas.setPointerCapture(event.pointerId);
    }
    drag = { id: event.pointerId, clientX: event.clientX, clientY: event.clientY,
      rotate: !touch && (event.button === 0 || event.shiftKey), pendingTouch: touch };
  });
  canvas.addEventListener("pointermove", event => {
    if (event.pointerType === "touch") {
      if (!touches.has(event.pointerId)) return;
      const [beforeA, beforeB] = touches.values();
      touches.set(event.pointerId, event);
      if (beforeB) {
        const [a, b] = touches.values();
        const oldX = beforeB.clientX - beforeA.clientX, oldY = beforeB.clientY - beforeA.clientY;
        const x = b.clientX - a.clientX, y = b.clientY - a.clientY;
        // Two-finger touch controls zoom only; rotation remains in camera controls.
        zoomView(Math.hypot(x, y) / Math.max(1, Math.hypot(oldX, oldY)));
        return;
      }
    }
    edgePointer = event.pointerType === "mouse" ? event : undefined;
    pointer = { clientX: event.clientX, clientY: event.clientY };
    if (drag?.id === event.pointerId) {
      if (drag.pendingTouch && Math.hypot(event.clientX - drag.clientX, event.clientY - drag.clientY) < 8) return;
      if (drag.rotate) {
        yaw += (event.clientX - drag.clientX) * .006;
        pitch = THREE.MathUtils.clamp(pitch + (event.clientY - drag.clientY) * .006, minPitch, Math.PI / 2);
      } else {
        // Pan in the ground plane under the current camera, including after rotation.
        const previous = pointAt(drag), next = pointAt(event);
        if (previous && next) {
          focus.x = THREE.MathUtils.clamp(focus.x + (previous.x - next.x) * scale, toWorld(map.bounds.minX), toWorld(map.bounds.maxX));
          focus.z = THREE.MathUtils.clamp(focus.z + (previous.y - next.y) * scale, toWorld(map.bounds.minY), toWorld(map.bounds.maxY));
        }
      }
      drag = { ...drag, ...pointer, pendingTouch: false };
      project();
    }
    hover = pointAt(event);
  });
  const endDrag = (event: PointerEvent) => {
    if (event.pointerType === "touch") {
      if (!touches.delete(event.pointerId)) return;
      if (drag?.id === event.pointerId && !drag.pendingTouch) suppressTouchClick = true;
      const next = touches.entries().next().value;
      drag = next ? { id: next[0], clientX: next[1].clientX, clientY: next[1].clientY,
        rotate: false, pendingTouch: false } : undefined;
      pointer = undefined;
      hover = undefined;
    } else if (drag?.id === event.pointerId) {
      drag = undefined;
    }
  };
  canvas.addEventListener("pointerup", endDrag);
  canvas.addEventListener("pointercancel", endDrag);
  canvas.addEventListener("lostpointercapture", endDrag);
  canvas.addEventListener("contextmenu", event => event.preventDefault());
  canvas.addEventListener("wheel", event => {
    event.preventDefault();
    pointer = { clientX: event.clientX, clientY: event.clientY };
    const unit = event.deltaMode === WheelEvent.DOM_DELTA_LINE ? 16 :
      event.deltaMode === WheelEvent.DOM_DELTA_PAGE ? canvas.clientHeight : 1;
    zoomView(Math.exp(-event.deltaY * unit * .001));
  }, { passive: false });

  globalThis.addEventListener("keydown", event => {
    if (document.querySelector("dialog[open]") || event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey ||
        (event.target instanceof HTMLElement && event.target.closest('input, select, textarea, [contenteditable="true"]')) ||
        document.querySelector('.command-backdrop:not([hidden])')) return;
    switch (event.key) {
      case "ArrowLeft": panView(48, 0); break;
      case "ArrowRight": panView(-48, 0); break;
      case "ArrowUp": panView(0, 48); break;
      case "ArrowDown": panView(0, -48); break;
      case "+": case "=": zoomView(1.15); break;
      case "-": case "_": zoomView(1 / 1.15); break;
      case "PageUp":
      case "PageDown":
        cameraHeight = THREE.MathUtils.clamp(cameraHeight + (event.key === "PageUp" ? 100 : -100), 300, 900);
        project();
        break;
      case "Home": resetView(); break;
      default: return;
    }
    event.preventDefault();
  });

  canvas.addEventListener("pointerleave", () => { edgePointer = undefined; pointer = undefined; hover = undefined; });
  // Stop a pan's click before it can reach either the scene or the command UI.
  canvas.parentElement!.addEventListener("click", event => {
    if (event.target === canvas && event instanceof PointerEvent &&
        (event.pointerType === "touch" ? suppressTouchClick : orbit))
      event.stopPropagation();
  }, true);
  canvas.addEventListener("click", event => {
    if (event.button !== 0) return;
    const point = pointAt(event);
    if ((selection || selectedWolf !== undefined || choosingPoint) && current && point) place(point);
  });

  function setView(preset: "oblique" | "top") {
    if (preset === "oblique") { resetView(); return; }
    pitch = Math.PI / 2;
    focus.set(0, 0, 0);
    zoom = 1;
    project();
  }
  function rotateView(direction: -1 | 1) {
    yaw += direction * Math.PI / 4;
    project();
  }
  function zoomView(factor: number) {
    zoom = THREE.MathUtils.clamp(zoom * factor, .4, 4);
    project();
  }
  function resetView() {
    focus.copy(defaultFocus);
    cameraHeight = 500;
    zoom = defaultZoom;
    yaw = defaultYaw;
    pitch = defaultPitch;
    project();
  }
  project();
  const render = (state: Match | undefined, build?: BuildSelection, wolfId?: number, pointPrompt?: string) => {
    if (disposed || canvas.dataset.contextStatus !== "ready") return;
    const cameraNow = performance.now();
    const cameraDelta = Math.min(cameraNow - lastCameraFrame, 50) / 1000;
    lastCameraFrame = cameraNow;
    if (edgePointer && !drag && document.hasFocus() && !document.querySelector('.command-backdrop:not([hidden])')) {
      const bounds = canvas.getBoundingClientRect();
      const x = edgePointer.clientX - bounds.left, y = edgePointer.clientY - bounds.top;
      const horizontal = x < 18 ? 1 : x > bounds.width - 18 ? -1 : 0;
      const vertical = y < 18 ? 1 : y > bounds.height - 18 ? -1 : 0;
      if (horizontal || vertical) panView(horizontal * 600 * cameraDelta, vertical * 600 * cameraDelta);
    }
    const { clientWidth: width, clientHeight: height, offsetLeft: canvasLeft, offsetTop: canvasTop } = canvas;
    renderer.getSize(size);
    if (size.x !== width || size.y !== height) {
      const halfHeight = terrain ? Math.max(
        toWorld((map.bounds.maxY - map.bounds.minY) / 2 + 160),
        toWorld((map.bounds.maxX - map.bounds.minX) / 2 + 160) * height / Math.max(1, width),
      ) : Math.max(14.8, 16.5 * height / Math.max(1, width));
      const halfWidth = halfHeight * width / Math.max(1, height);
      Object.assign(overview, { left: -halfWidth, right: halfWidth, top: halfHeight, bottom: -halfHeight });
      tactical.aspect = width / Math.max(1, height);
      project();
      renderer.setSize(width, height, false);
      size.set(width, height);
    }

    current = state;
    selection = build;
    selectedWolf = wolfId;
    choosingPoint = !!pointPrompt;
    if ("setBuildOverlay" in surface) surface.setBuildOverlay(!!build || !!targetPreview?.buildOverlay);
    gridLines.visible = !!build;
    boundaryMaterial.opacity = build ? 1 : .65;
    canvas.style.cursor = orbit ? "move" : build || wolfId !== undefined || pointPrompt ? "crosshair" : "grab";
    preview.visible = !!build && !!state && !!hover;
    let previewUnit: string | undefined;
    let previewValid = false;
    let message = build ? `正在放置 ${build.label} · 选择浅绿建造区` : "选择工人建造或塔卡，再点击浅绿建造区。";
    if (build && state && hover) {
      const action = build.action;
      const result = inspectBuildPlacement(state, { ...action, point: hover });
      const point = result.ok ? result.disk : { x: Math.round(hover.x / gridSize) * gridSize, y: Math.round(hover.y / gridSize) * gridSize };
      const color = result.ok ? "#9ceaa0" : "#ff7970";
      previewMaterial.color.set(color);
      previewUnit = action.type === "build-worker-tower" ? action.tower :
        cardTemplates.get(state.cards.find(card => card.id === action.cardId)?.card ?? "")?.root;
      previewValid = result.ok;
      preview.position.set(toWorld(point.x), .06, toWorld(point.y));
      canvas.dataset.placement = result.ok ? "valid" : "invalid";
      message = result.ok ? `${build.label} · 可放置，点击确认；工人会自动接近施工` :
        result.reason === "resources" ? "金币、木材或人口不足 · 换一座塔或补足资源" :
        result.reason === "missing" ? "塔卡已不可用，请重新选择" : "此处不可放置 · 避开道路、障碍及已有塔，并留出完整底座空间";
    } else if (pointPrompt) {
      canvas.dataset.placement = "spell-point";
      message = pointPrompt;
    } else if (wolfId !== undefined) {
      canvas.dataset.placement = "wolf";
      message = `灵兽 #${wolfId} · 选择地面目的地`;
    } else canvas.dataset.placement = build ? "selecting" : "idle";
    previewChanged(message);

    if (matchId !== state?.matchId) {
      for (const mesh of meshes.values()) scene.remove(mesh);
      meshes.clear();
      knownTowers.clear();
      towerExits.length = 0;
      for (const model of models.values()) model.reset();
      matchId = state?.matchId;
    }
    const visible = new Set<number>();
    function update(id: number, point: Point, y: number, geometry: THREE.BufferGeometry, material: THREE.Material) {
      visible.add(id);
      let mesh = meshes.get(id);
      if (!mesh) {
        mesh = new THREE.Mesh(geometry, material);
        meshes.set(id, mesh);
        scene.add(mesh);
      }
      mesh.material = material;
      mesh.position.set(toWorld(point.x), y, toWorld(point.y));
      return mesh;
    }
    for (const tower of state?.structures ?? []) {
      const visual = modelFor(tower.pending?.upgradeTo ?? tower.templateId);
      if (!visual || tower.pending && !tower.pending.upgradeTo && visual.duration("Birth") === undefined) {
        update(tower.id, tower, .43, towerGeometry, tower.pending ? constructionMaterial : towerMaterial);
      }
    }
    for (const enemy of state?.enemies ?? []) {
      if (!state || !canSeeEnemy(state, enemy) || state.queue.nowUs < (enemy.phaseUntilUs ?? 0)) continue;
      if (!modelFor(enemy.unitId)) {
        const mesh = update(enemy.id, enemy, .21, enemyGeometry, enemyMaterial);
        mesh.scale.setScalar(enemy.unitId === "mBOS" ? 3.5 : 1);
      }
    }
    for (const [id, mesh] of meshes) {
      if (visible.has(id)) continue;
      scene.remove(mesh);
      meshes.delete(id);
    }
    workerMarker.visible = state !== undefined && !state.workerHidden;
    if (state) workerMarker.position.set(toWorld(state.worker.x), .045, toWorld(state.worker.y));
    let vertex = 0;
    let shots = 0;
    const projectileSources = new Set<string>();
    let hits = 0;
    let rainArrows = 0;
    let rainImpacts = 0;
    let artilleryImpacts = 0;
    function line(x1: number, y1: number, h1: number, x2: number, y2: number, h2: number) {
      if (vertex + 2 > combatPositions.count) return;
      combatPositions.setXYZ(vertex++, toWorld(x1), h1, toWorld(y1));
      combatPositions.setXYZ(vertex++, toWorld(x2), h2, toWorld(y2));
    }
    if (state) {
      for (const { dueUs, payload } of state.queue.pending) {
        if (payload.type === "weapon-impact" && vertex + 2 <= combatPositions.count) {
          const { shot, travelUs } = payload;
          const dx = shot.destination.x - shot.point.x, dy = shot.destination.y - shot.point.y;
          const distance = Math.hypot(dx, dy);
          if (!distance || shot.weapon.speed <= 0 || travelUs <= 0) continue;
          const elapsedUs = travelUs - (dueUs - state.queue.nowUs);
          const head = Math.min(distance, shot.weapon.speed * elapsedUs / 1_000_000);
          if (head <= 0) continue;
          const tail = Math.max(0, head - 55);
          const height = (progress: number) => shot.weapon.kind === "artillery" ?
            .24 + 1.2 * toWorld(distance) * progress * (1 - progress) : .7;
          line(shot.point.x + dx * tail / distance, shot.point.y + dy * tail / distance, height(tail / distance),
            shot.point.x + dx * head / distance, shot.point.y + dy * head / distance, height(head / distance));
          shots++;
          projectileSources.add(shot.sourceTemplate);
          continue;
        }
        if (payload.type !== "sword-rain-travel" || vertex + 2 > combatPositions.count) continue;
        const { origin, direction, distance, from } = payload;
        const head = Math.max(from, distance - 700 * Math.max(0, dueUs - state.queue.nowUs) / 1_000_000);
        const tail = Math.max(0, head - 55);
        line(origin.x + direction.x * tail, origin.y + direction.y * tail, .7,
          origin.x + direction.x * head, origin.y + direction.y * head, .35);
        rainArrows++;
      }
      for (const impact of state.swordRainImpacts ?? []) {
        const age = state.queue.nowUs - impact.atUs;
        if (age < 0 || age >= 300_000 || vertex + 16 > combatPositions.count) continue;
        const radius = 100 * Math.min(1, .35 + age / 160_000);
        for (let segment = 0; segment < 8; segment++) {
          const angle = segment * Math.PI / 4, next = angle + Math.PI / 4;
          line(impact.x + radius * Math.cos(angle), impact.y + radius * Math.sin(angle), .24,
            impact.x + radius * Math.cos(next), impact.y + radius * Math.sin(next), .24);
        }
        rainImpacts++;
      }
      for (const hit of state.recentHits ?? []) {
        const age = (state.queue.nowUs - hit.atUs) / state.clock.speed;
        if (age < 0 || age >= 300_000) continue;
        const radius = 12 + age / 9000;
        line(hit.x - radius, hit.y, .7, hit.x + radius, hit.y, .7);
        line(hit.x, hit.y - radius, .72, hit.x, hit.y + radius, .72);
        line(hit.x, hit.y, .4, hit.x, hit.y, 1.28);
        hits++;
      }
    }
    lightning.draw(camera, state);
    if (state) for (const tower of state.structures) {
      if (tower.wispLink) {
        const target = state.structures.find(unit => unit.id === tower.wispLink?.targetId) ??
          state.summons?.find(unit => unit.id === tower.wispLink?.targetId);
        if (target) line(tower.x, tower.y, .9, target.x, target.y, .9);
      }
      const drain = state.lifeDrains?.[tower.id];
      if (drain) {
        const target = state.enemies.find(unit => unit.id === drain.targetId);
        if (target) {
          line(tower.x, tower.y, drain.skillId === "A176" ? 1.1 : .8, target.x, target.y, .75);
          if (drain.carrier?.active) line(drain.carrier.x, drain.carrier.y, .4, target.x, target.y, .5);
        }
      }
    }
    for (const effect of state?.battleAnimations ?? []) {
      const age = state!.queue.nowUs - effect.atUs;
      if (effect.kind === "heal-link" && effect.target && age >= 0 && age < 500_000) {
        line(effect.x, effect.y, .9, effect.target.x, effect.target.y, .9);
      }
      if (!["lina-laguna","lina-laguna-skin","shaman-fork-skin"].includes(effect.unitId) && (effect.kind === "spell-link" || effect.kind === "weapon-link") && effect.target && age >= 0 &&
          age < (effect.durationUs ?? (effect.kind === "spell-link" ? 700_000 : 250_000))) {
        const { x, y, target } = effect;
        const dx = target.x - x, dy = target.y - y;
        const length = Math.hypot(dx, dy);
        if (length > 0) {
          const offset = Math.min(24, length * .12);
          const first = { x: x + dx / 3 - offset * dy / length, y: y + dy / 3 + offset * dx / length };
          const second = { x: x + 2 * dx / 3 + offset * dy / length, y: y + 2 * dy / 3 - offset * dx / length };
          line(x, y, .75, first.x, first.y, .95);
          line(first.x, first.y, .95, second.x, second.y, .67);
          line(second.x, second.y, .67, target.x, target.y, .5);
        }
      }
      if (effect.kind === "ice-shard" && age >= 0 && age < 500_000) {
        const { x, y } = effect;
        const height = 2.8 - age / 200_000;
        const radius = effect.unitId === "q015" ? 22 : 14;
        line(x - radius, y, .4, x, y, height);
        line(x, y, height, x + radius, y, .4);
        line(x, y - radius, .4, x, y, height);
        line(x, y, height, x, y + radius, .4);
      }
      const artillery = effect.kind === "artillery-impact";
      const stomp = effect.kind === "stomp-impact";
      const relocation = effect.kind === "relocation-impact";
      if (!artillery && !stomp && !relocation && effect.kind !== "revive" || age < 0 ||
          age >= (artillery ? 240_000 : stomp ? 800_000 : relocation ? 1_000_000 : 600_000)) continue;
      if (artillery) artilleryImpacts++;
      const radius = artillery ? 28 + age / 1700 : stomp ? 48 + age / 1500 :
        relocation ? 100 + age / 6500 : 30 + age / 3000;
      for (let index = 0; index < 8; index++) {
        const a = index * Math.PI / 4;
        const b = a + Math.PI / 4;
        line(effect.x + Math.cos(a) * radius, effect.y + Math.sin(a) * radius, .23,
          effect.x + Math.cos(b) * radius, effect.y + Math.sin(b) * radius, .23);
      }
    }
    if (state) for (const enemy of state.enemies) {
      if (!canSeeEnemy(state, enemy)) continue;
      for (const unit of diseasePulseTargets(state, enemy)) {
        line(unit.x - 28, unit.y, .25, unit.x, unit.y - 28, .25);
        line(unit.x, unit.y - 28, .25, unit.x + 28, unit.y, .25);
        line(unit.x + 28, unit.y, .25, unit.x, unit.y + 28, .25);
        line(unit.x, unit.y + 28, .25, unit.x - 28, unit.y, .25);
      }
      if (state.queue.nowUs < (enemy.graveUntilUs ?? 0)) {
        const radius = 38 + 6 * Math.ceil((enemy.graveUntilUs! - state.queue.nowUs) / 1_000_000);
        for (let index = 0; index < 8; index++) {
          const a = index * Math.PI / 4, b = a + Math.PI / 4;
          line(enemy.x + Math.cos(a) * radius, enemy.y + Math.sin(a) * radius, .26,
            enemy.x + Math.cos(b) * radius, enemy.y + Math.sin(b) * radius, .26);
        }
      }
    }
    combatGeometry.setDrawRange(0, vertex);
    if (vertex) combatPositions.needsUpdate = true;
    canvas.dataset.visibleShots = String(shots);
    canvas.dataset.projectileSources = [...projectileSources].join(",");
    canvas.dataset.visibleHits = String(hits);
    canvas.dataset.swordRainArrows = String(rainArrows);
    canvas.dataset.swordRainImpacts = String(rainImpacts);
    canvas.dataset.artilleryImpacts = String(artilleryImpacts);
    canvas.dataset.workerAura = "";
    for (const [id, display] of fingerDisplays) {
      if (state?.structures.some(tower => tower.id === id && (tower.fingerDisplayUntilUs ?? 0) > state.queue.nowUs)) continue;
      display.remove();
      fingerDisplays.delete(id);
    }
    if (state) for (const tower of state.structures) {
      if (!tower.fingerDisplayUntilUs || tower.fingerDisplayUntilUs <= state.queue.nowUs) continue;
      let display = fingerDisplays.get(tower.id);
      if (!display) {
        display = document.createElement("span");
        display.className = "finger-stacks";
        canvas.after(display);
        fingerDisplays.set(tower.id, display);
      }
      const label = String(tower.fingerStacks);
      if (display.textContent !== label) display.textContent = label;
      const point = tower.fingerDisplayPoint ?? tower;
      projectedTitle.set(toWorld(point.x), 2.1, toWorld(point.y)).applyMatrix4(screenProjection);
      display.hidden = Math.abs(projectedTitle.x) > 1 || Math.abs(projectedTitle.y) > 1;
      display.style.left = `${canvasLeft + (projectedTitle.x + 1) * width / 2}px`;
      display.style.top = `${canvasTop + (1 - projectedTitle.y) * height / 2}px`;
    }
    const captions = new Set<string>();
    for (const effect of state?.battleAnimations ?? []) {
      const age = (state!.queue.nowUs - effect.atUs) / 1_000_000;
      if (effect.kind !== "walrus-caption" || age < 0 || age >= 3) continue;
      const id = `${effect.atUs}:${effect.x}:${effect.y}:${effect.unitId}`;
      captions.add(id);
      let display = walrusCaptions.get(id);
      if (!display) {
        display = document.createElement("span");
        display.className = "finger-stacks";
        display.setAttribute("aria-hidden", "true");
        display.style.color = "#ff3b3b";
        display.textContent = effect.unitId;
        canvas.after(display); walrusCaptions.set(id, display);
      }
      projectedTitle.set(toWorld(effect.x), toWorld(50 + 64 * age), toWorld(effect.y)).applyMatrix4(screenProjection);
      display.hidden = Math.abs(projectedTitle.x) > 1 || Math.abs(projectedTitle.y) > 1;
      display.style.left = `${canvasLeft + (projectedTitle.x + 1) * width / 2}px`;
      display.style.top = `${canvasTop + (1 - projectedTitle.y) * height / 2}px`;
      display.style.opacity = String(Math.min(1, 3 - age));
    }
    for (const [id, display] of walrusCaptions) if (!captions.has(id)) { display.remove(); walrusCaptions.delete(id); }
    targeting.visible = !!state && !!targetPreview;
    if (state && targetPreview) {
      const { castRange, shape, eligibleIds = [], targetId, valid } = targetPreview;
      targetOutline.material.color.set(valid ? "#8bedae" : "#ff7970");
      castRing.visible = !!castRange && Number.isFinite(castRange.radius) && castRange.radius > 0;
      if (castRange && castRing.visible) {
        castRing.position.set(toWorld(castRange.center.x), .13, toWorld(castRange.center.y));
        castRing.scale.setScalar(toWorld(castRange.radius));
      }
      const outlines: Point[] = [];
      const direction: Point[] = [];
      const shapes = shape?.type === "group" ? shape.shapes : shape ? [shape] : [];
      for (const shape of shapes) {
        const outline: Point[] = [];
        if (shape.type === "circle") {
          for (let index = 0; index < 96; index++) {
            const angle = index * Math.PI / 48;
            outline.push({ x: shape.center.x + shape.radius * Math.cos(angle), y: shape.center.y + shape.radius * Math.sin(angle) });
          }
        } else if (shape?.type === "line") direction.push(shape.from, shape.to);
        else if (shape?.type === "sweep") {
          const distance = Math.hypot(shape.to.x - shape.from.x, shape.to.y - shape.from.y);
          // A zero aim follows spellDirection's native +X fallback.
          const dx = distance ? (shape.to.x - shape.from.x) / distance : 1;
          const dy = distance ? (shape.to.y - shape.from.y) / distance : 0;
          const end = { x: shape.from.x + dx * shape.range, y: shape.from.y + dy * shape.range };
          const at = (along: number, across: number): Point => ({
            x: shape.from.x + dx * along - dy * across, y: shape.from.y + dy * along + dx * across,
          });
          direction.push(shape.from, end);
          if (shape.transverse) {
            outline.push(at(0, shape.radiusStart), at(shape.range, shape.radiusEnd),
              at(shape.range, -shape.radiusEnd), at(0, -shape.radiusStart));
          } else if (Math.abs(shape.radiusEnd - shape.radiusStart) >= shape.range) {
            const radius = Math.max(shape.radiusStart, shape.radiusEnd);
            const along = shape.radiusEnd >= shape.radiusStart ? shape.range : 0;
            for (let index = 0; index < 96; index++) {
              const angle = index * Math.PI / 48;
              outline.push(at(along + radius * Math.cos(angle), radius * Math.sin(angle)));
            }
          } else {
            // The circular sweep is the convex hull of its two endpoint disks.
            // Exact common tangent endpoints distinguish this from a cone.
            const tangent = Math.acos((shape.radiusStart - shape.radiusEnd) / shape.range);
            for (let index = 0; index <= 48; index++) {
              const angle = -tangent + 2 * tangent * index / 48;
              outline.push(at(shape.range + shape.radiusEnd * Math.cos(angle), shape.radiusEnd * Math.sin(angle)));
            }
            for (let index = 0; index <= 48; index++) {
              const angle = tangent + (2 * Math.PI - 2 * tangent) * index / 48;
              outline.push(at(shape.radiusStart * Math.cos(angle), shape.radiusStart * Math.sin(angle)));
            }
          }
        }
        for (let index = 0; index < outline.length; index++)
          outlines.push(outline[index], outline[(index + 1) % outline.length]);
      }
      updatePreviewLine(targetOutline, outlines);
      updatePreviewLine(targetDirection, direction);
      const units = new Map<number, Point>([[-1, state.worker],
        ...[...state.structures, ...(state.summons ?? []), ...state.enemies].map(unit => [unit.id, unit] as [number, Point])]);
      const markers: Point[] = [];
      for (const id of eligibleIds) {
        const point = units.get(id);
        if (!point) continue;
        for (let index = 0; index < 24; index++) for (const end of [index, index + 1]) {
          const angle = end * Math.PI / 12;
          markers.push({ x: point.x + 40 * Math.cos(angle), y: point.y + 40 * Math.sin(angle) });
        }
      }
      updatePreviewLine(eligibleMarkers, markers, .14);
      const target = targetId === undefined ? undefined : units.get(targetId);
      targetMarker.visible = !!target;
      if (target) {
        targetMarker.position.set(toWorld(target.x), .18, toWorld(target.y));
        targetMarker.scale.setScalar(toWorld(55));
      }
    }
    const lighting = sampleM2Lighting((state?.queue.nowUs ?? 0) / 1000);
    ambient.color.setRGB(...lighting.terrain.ambientColor);
    ambient.intensity = lighting.terrain.ambientIntensity;
    sun.color.setRGB(...lighting.terrain.color);
    sun.intensity = lighting.terrain.intensity;
    sun.position.set(...lighting.terrain.direction).multiplyScalar(100);
    canvas.dataset.timeOfDay = lighting.timeOfDay.toFixed(3);
    shadows(state ? [
      ...state.workerHidden ? [] : [{ unitId: appearanceChoice("worker", state.appearance?.worker)?.unitId ?? "w001", ...state.worker }],
      ...shops.filter(shop => shopVisible(shop, state)).map(shop => ({ unitId: shop.id, x: shop.x, y: shop.y, shop: true })),
      ...[...state.structures, ...(state.summons ?? [])].filter(unit => (unit.life?.hp ?? 1) > 0)
        .map(unit => ({ unitId: unit.templateId, x: unit.x, y: unit.y })),
      ...state.enemies.filter(enemy => canSeeEnemy(state, enemy) && state.queue.nowUs >= (enemy.phaseUntilUs ?? 0))
        .map(enemy => ({ unitId: enemy.hexSourceId !== undefined || state.queue.nowUs < (enemy.hexUntilUs ?? 0)
          ? enemy.hexForm ?? "nsha" : enemy.unitId, x: enemy.x, y: enemy.y })),
    ] : []);
    renderer.resetState();
    renderer.render(scene, camera);
    groundHitBoxes.clear();
    unitHitBoxes.clear();
    for (const model of models.values()) model.beginFrame();
    const elapsed = (state?.queue.nowUs ?? 0) / 1000;
    renderer.resetState();
    // Three resets depth testing to LESS. MDX draws texture layers over the
    // same vertices as the team-color base, so equal depth must pass.
    const gl = renderer.getContext();
    gl.depthFunc(gl.LEQUAL);
    if ("renderModels" in surface) surface.renderModels(camera, elapsed);
    if (!state) {
      for (const model of models.values()) model.endFrame();
      return;
    }
    // The MDX renderer shares this context but does not manage Three's instanced VAOs.
    renderer.resetState();
    gl.depthFunc(gl.LEQUAL);
    function screenBounds(bounds: { MinimumExtent: ArrayLike<number>; MaximumExtent: ArrayLike<number> }, matrix: THREE.Matrix4) {
      const box = { left: Infinity, right: -Infinity, top: Infinity, bottom: -Infinity };
      let visible = false;
      for (const x of [bounds.MinimumExtent[0], bounds.MaximumExtent[0]])
        for (const y of [bounds.MinimumExtent[1], bounds.MaximumExtent[1]])
          for (const z of [bounds.MinimumExtent[2], bounds.MaximumExtent[2]]) {
            groundCorner.set(x, y, z).applyMatrix4(matrix).applyMatrix4(screenProjection);
            visible ||= groundCorner.z >= -1 && groundCorner.z <= 1;
            const screenX = (groundCorner.x + 1) * size.x / 2;
            const screenY = (1 - groundCorner.y) * size.y / 2;
            box.left = Math.min(box.left, screenX);
            box.right = Math.max(box.right, screenX);
            box.top = Math.min(box.top, screenY);
            box.bottom = Math.max(box.bottom, screenY);
          }
      return visible ? box : undefined;
    }
    for (const [id, mesh] of meshes) {
      mesh.geometry.computeBoundingBox();
      const bounds = mesh.geometry.boundingBox!;
      const box = screenBounds({ MinimumExtent: bounds.min.toArray(), MaximumExtent: bounds.max.toArray() }, mesh.matrixWorld);
      if (box) unitHitBoxes.set(id, box);
    }
    if (previewUnit && preview.visible) {
      const visual = modelFor(previewUnit, "build-preview");
      visual?.model(camera, preview.position.x, preview.position.z, .6, elapsed, "Stand", visual.size, visual.lift,
        previewValid ? undefined : "red", true);
      canvas.dataset.previewModel = visual ? previewUnit : "";
    } else delete canvas.dataset.previewModel;
    const drops = [
      ...(state.inventory ?? []).filter(item => item.slot === null).map(item => ({ id: item.id, itemId: item.itemId, point: item.point })),
      ...state.cards.filter(card => card.slot === null).map(card => ({ id: card.id, itemId: card.card, point: card.point })),
    ];
    const renderedGroundItems: number[] = [];
    for (const drop of state.workerHidden ? [] : drops) {
      const asset = groundItemBindings[drop.itemId].asset as ModelId;
      const groundModel = models.get(asset);
      if (!groundModel) { void requestModel(asset).catch(() => {}); continue; }
      const { bounds, matrix } = groundModel(camera, toWorld(drop.point.x), toWorld(drop.point.y), .6, elapsed, "Stand", groundItemBindings[drop.itemId].size,
        0, undefined, false, { instanceId: `drop:${drop.id}`, timeMs: elapsed });
      const box = screenBounds(bounds, matrix);
      if (box) groundHitBoxes.set(drop.id, box);
      renderedGroundItems.push(drop.id);
    }
    canvas.dataset.groundItemModels = renderedGroundItems.join(",");
    for (const flag of state.workerHidden?[]:state.lanterns??[]) {
      const visual=modelFor(flag.templateId,`lantern:${flag.id}`);
      visual?.model(camera,toWorld(flag.x),toWorld(flag.y),Math.PI/2,elapsed,"Stand",visual.size,visual.lift,undefined,false,
        {instanceId:`lantern:${flag.id}`,timeMs:elapsed,sequence:flag.lit?1:0});
    }
    for (const shop of shops) {
      if (!shopVisible(shop, state)) continue;
      const visual = modelFor(shop.id, "shop");
      if (!visual) continue;
      const locked = shopUnlockWave(shop.id, state) !== undefined && shop.id !== "w101";
      const opacity = !locked ? 1 : shop.id === "w030" ? .4 : .5;
      visual.model(camera, toWorld(shop.x), toWorld(shop.y), Math.PI / 2, elapsed, "Stand", visual.size,
        visual.lift, shop.id === "w031" ? "player" : "neutral", locked, { instanceId: shop.id, timeMs: elapsed, opacity });
    }
    const workerId = appearanceChoice("worker", state.appearance?.worker)?.unitId ?? "w001";
    modelScope = "worker";
    if (state.partner && !state.partner.workerHidden) {
      const ally = state.partner;
      const worker = modelFor("w001", "partner-worker");
      const destination = ally.approach?.path[0];
      const facing = destination ? Math.atan2(ally.worker.y - destination.y, destination.x - ally.worker.x) : .6;
      worker?.model(camera, toWorld(ally.worker.x), toWorld(ally.worker.y), facing, elapsed,
        destination ? "Walk" : "Stand", worker.size, worker.lift, "neutral");
      const circle = modelFor("w000", "partner-circle");
      circle?.model(camera, toWorld((ally.circlePoint ?? map.energyCircle).x), toWorld((ally.circlePoint ?? map.energyCircle).y), 0, elapsed, "Stand", circle.size);
    }
    const workerVisual = modelFor(workerId);
    if (workerVisual && !state.workerHidden) {
      const next = state.approach?.path[0];
      const clip = next ? "Walk" : "Stand";
      const facing = next ? Math.atan2(state.worker.y - next.y, next.x - state.worker.x) : .6;
      const action = workerVisual.model(camera, toWorld(state.worker.x), toWorld(state.worker.y), facing, elapsed, clip, workerVisual.size, workerVisual.lift, "player");
      const box = screenBounds(action.bounds, action.matrix);
      if (box) unitHitBoxes.set(-1, box);
      canvas.dataset.workerModel = workerId;
      canvas.dataset.workerModelClip = clip;
      canvas.dataset.workerModelFrame = String(action.frame);
      const rendered = [];
      for (const slot of ["aura","wings","title","accent"] as const) {
        const choice=appearanceChoice(slot,state.appearance?.[slot]);
        for (const effect of choice?.models ?? []) {
          const visual=modelFor(effect.id,`worker-appearance:${slot}`);
          if (!visual) continue;
          const attachment=action.attachmentPoint(effect.attachment);
          visual.model(camera,attachment?.x ?? toWorld(state.worker.x),attachment?.z ?? toWorld(state.worker.y),
            facing,elapsed,"Stand",visual.size,attachment?.y ?? workerVisual.lift);
          rendered.push(effect.id);
          if (slot==="aura") canvas.dataset.workerAura=choice!.id;
        }
      }
      canvas.dataset.workerAttachments = rendered.join(",");
    }
    const circleId = appearanceChoice("circle", state.appearance?.circle)?.unitId ?? "w000";
    const circleVisual = !state.workerHidden ? modelFor(circleId, "circle") : undefined;
    canvas.dataset.circleModel = circleVisual ? circleId : "";
    if (circleVisual) {
      const point = state.circlePoint ?? map.energyCircle;
      circleVisual.model(camera, toWorld(point.x), toWorld(point.y), 0, elapsed, "Stand", circleVisual.size);
    }
    for (const detector of state.detectors ?? []) {
      if (detector.templateId !== "b116") continue;
      const visual = modelFor(detector.templateId, `detector:${detector.id}`);
      visual?.model(camera, toWorld(detector.x), toWorld(detector.y), 0, elapsed, "Stand", visual.size);
    }
    for (const [id, cloud] of Object.entries(state.acidClouds ?? {})) {
      const visual = modelFor("T102", `acid:${id}`);
      visual?.model(camera, toWorld(cloud.point.x), toWorld(cloud.point.y), 0, elapsed, "Stand", visual.size);
    }
    for (const [id, mark] of Object.entries(state.dragonImprints ?? {})) {
      const visual = modelFor("T003", `dragon-mark:${id}`);
      visual?.model(camera, toWorld(mark.point.x), toWorld(mark.point.y), 0, elapsed, "Stand", visual.size);
    }
    for (const [id, shell] of Object.entries(state.ionShells ?? {})) {
      const recipient = state.structures.find(unit => unit.id === Number(id)) ?? state.summons?.find(unit => unit.id === Number(id));
      const point = recipient ?? shell.corpsePoint;
      const visual = modelFor("newsoularmor", `shell:${id}`);
      if (point && visual) visual.model(camera, toWorld(point.x), toWorld(point.y), 0, elapsed, "Stand", visual.size);
    }
    const renderedTowers = [];
    const renderedAttendants: string[] = [];
    const renderedImpetus: string[] = [];
    const renderedTusk: string[] = [];
    const renderedInvoker: string[] = [];
    const renderedPriestess: string[] = [];
    const renderedRiki: string[] = [];
    const renderedRikiClouds: string[] = [];
    const renderedAllyEffects: string[] = [];
    const allyAttachments = new Map<number, Partial<Record<"origin" | "overhead" | "head" | "chest" | "hand left" | "hand right", THREE.Vector3>>>();
    const allyChestTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.attachment === "chest").map(effect => effect.allyId));
    const allyLeftHandTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.attachment === "hand left").map(effect => effect.allyId));
    const allyRightHandTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.attachment === "hand right").map(effect => effect.allyId));
    const allyHeadTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.attachment === "head").map(effect => effect.allyId));
    for (const barrier of state.iceBarriers ?? []) for (const [index, point] of barrier.points.entries()) {
      const id = barrier.skin ? "O002" : "O001";
      const visual = modelFor(id, `ice-barrier:${barrier.id}:${index}`);
      if (visual) renderedTusk.push(`${barrier.id}:${index}:${id}`);
      visual?.model(camera, toWorld(point.x), toWorld(point.y), 0,
        elapsed - (barrier.untilUs / 1000 - 5000), "Stand", visual.size);
    }
    for (const [id, mine] of Object.entries(state.techiesMines ?? {})) {
      const template = mine.kind === "land" ? "q337" : mine.kind === "remote" ? "q339" : "otot";
      const visual = modelFor(template, `mine:${id}`);
      visual?.model(camera, toWorld(mine.x), toWorld(mine.y), 0,
        (state.queue.nowUs-mine.placedUs)/1000, "Stand", visual.size);
    }
    for (const [wallId, wall] of Object.entries(state.iceWalls ?? {})) {
      const first = wall.segments[0], last = wall.segments.at(-1)!;
      const facing = Math.atan2(last.x - first.x, last.y - first.y);
      for (const segment of wall.segments) {
        const visual = modelFor(wall.visual, `ice-wall:${wallId}:${segment.id}`);
        if (visual) renderedInvoker.push(`${wallId}:${wall.visual}:${segment.id}`);
        visual?.model(camera, toWorld(segment.x), toWorld(segment.y), facing,
          (state.queue.nowUs - wall.startedUs) / 1000, "Stand", visual.size);
      }
    }
    const walkingWolves = [];
    const renderedDemonflame = [];
    const substituteActions = [];
    const troopAuras: { source: Match["structures"][number]; skill: NonNullable<ReturnType<typeof troopAuraSkill>> }[] = [];
    delete canvas.dataset.growthModelSize;
    const standingTowers = new Set(state.structures.map(tower => tower.id));
    for (const [id, last] of knownTowers) {
      if (standingTowers.has(id)) continue;
      knownTowers.delete(id);
      towerExits.push({ id, ...last, atUs: state.queue.nowUs });
    }
    for (const tower of state.structures) {
      if (tower.pending && !tower.pending.upgradeTo) continue;
      const skill = troopAuraSkill(tower);
      if (skill) troopAuras.push({ source: tower, skill });
      knownTowers.set(tower.id, { templateId: tower.templateId, x: tower.x, y: tower.y,
        modelScale: towerScale(tower, state.queue.nowUs) });
    }
    for (const { timerId, dueUs, payload } of state.queue.pending) {
      modelScope = `event:${timerId}`;
      if (payload.type === "arcane-bolt") {
        const visual = modelFor(payload.visual);
        const target = state.enemies.find(enemy => enemy.id === payload.targetId);
        const angle = target ? Math.atan2(payload.position.y - target.y, target.x - payload.position.x) : 0;
        visual?.model(camera, toWorld(payload.position.x), toWorld(payload.position.y), angle, elapsed, "Stand", visual.size, .5);
        continue;
      }
      if (payload.type === "spell-sweep" && (payload.sweep.name === "A074" || payload.sweep.visual)) {
        const { x, y, dx, dy, speed, range, startedUs } = payload.sweep;
        const ageUs = state.queue.nowUs - (startedUs ?? state.queue.nowUs);
        const distance = Math.min(range, Math.max(0, ageUs) * speed / 1_000_000);
        const visual = modelFor(payload.sweep.visual ?? "T064");
        visual?.model(camera, toWorld(x + dx * distance), toWorld(y + dy * distance), Math.atan2(-dy, dx),
          ageUs / 1000, "Walk", visual.size);
        continue;
      }
      if (payload.type === "feather-arrow" || payload.type === "assassinate-projectile" || payload.type === "phantom-spear" || payload.type === "firestorm-projectile" || payload.type === "bounty-projectile" && payload.remaining !== undefined) {
        const target = state.enemies.find(unit => unit.id === payload.targetId);
        const visual = modelFor(payload.type === "feather-arrow" ? "feather-arrow" : payload.type === "assassinate-projectile" ? payload.missile : payload.type === "phantom-spear" ? "T130" : payload.type === "firestorm-projectile" ? "T403" : "T090");
        if (!target || !visual) continue;
        const { position, travelUs } = payload;
        const distance = Math.hypot(target.x - position.x, target.y - position.y);
        const distanceFlown = Math.min(distance, Math.max(0, travelUs - dueUs + state.queue.nowUs) *
          (payload.type === "assassinate-projectile" ? 2500 : payload.type === "firestorm-projectile" ? 1400 : 1000) / 1_000_000);
        const progress = distance ? distanceFlown / distance : 1;
        visual.model(camera, toWorld(position.x + (target.x - position.x) * progress),
          toWorld(position.y + (target.y - position.y) * progress),
          Math.atan2(position.y - target.y, target.x - position.x), elapsed, "Stand", visual.size, .65);
        continue;
      }
      if (payload.type === "weapon-impact" &&
          (payload.shot.impetusPaid || ["H066", "G093"].includes(payload.shot.sourceTemplate) || payload.shot.arcaneOrbPaid || payload.shot.sourceTemplate === "H002" ||
            payload.shot.sourceTemplate === "G035" || payload.shot.sourceTemplate === "G043" || payload.shot.sourceTemplate === "G115" && payload.shot.orbBonus)) {
        const { shot, travelUs } = payload;
        const visualId = shot.sourceTemplate === "G115" && shot.orbBonus ? "A333" : shot.impetusPaid ? shot.sourceTemplate === "G093" ? "A274" : "A267" : shot.arcaneOrbPaid ? "A083" :
          shot.sourceTemplate === "H066" ? "enchantress-missile" : shot.sourceTemplate === "G093" ? "enchantress-missile-skin" :
          shot.sourceTemplate === "G035" ? "A099" : shot.sourceTemplate === "G043" ? "A097" : "A005";
        const visual = modelFor(visualId);
        if (!visual || travelUs <= 0) continue;
        const { point, destination, weapon } = shot;
        const distance = Math.hypot(destination.x - point.x, destination.y - point.y);
        if (!distance) continue;
        const distanceFlown = Math.min(distance, Math.max(0, travelUs - dueUs + state.queue.nowUs) * weapon.speed / 1_000_000);
        const fraction = distanceFlown / distance;
        const facing = Math.atan2(point.y - destination.y, destination.x - point.x);
        visual.model(camera, toWorld(point.x + (destination.x - point.x) * fraction),
          toWorld(point.y + (destination.y - point.y) * fraction), facing, elapsed, "Stand", visual.size,
          ["H066", "G093"].includes(shot.sourceTemplate) ?
            .6 + toWorld(distance) * (shot.impetusPaid ? .53 : .15) * 4 * fraction * (1 - fraction) : .7);
        if (shot.impetusPaid) renderedImpetus.push(visualId);
        continue;
      }
      if (payload.type === "morph-bolt" || payload.type === "death-pulse" || payload.type === "bristle-goo-projectile" ||
          payload.type === "doom-projectile" && payload.spell === "A200") {
        const target = state.enemies.find(unit => unit.id === payload.targetId);
        const visual = modelFor(payload.type === "bristle-goo-projectile" ? "T204" :
          payload.type === "morph-bolt" ? "T286" : payload.type === "death-pulse" ? payload.visual : "T225");
        if (!target || !visual) continue;
        const origin = payload.position;
        const distance = Math.hypot(target.x - origin.x, target.y - origin.y);
        const speed = payload.type === "morph-bolt" ? 1000 : payload.type === "death-pulse" ? 640 : 800;
        const progress = distance ? Math.min(1, Math.max(0, payload.travelUs - dueUs + state.queue.nowUs) * speed / 1_000_000 / distance) : 0;
        const facing = Math.atan2(origin.y - target.y, target.x - origin.x);
        visual.model(camera, toWorld(origin.x + (target.x - origin.x) * progress),
          toWorld(origin.y + (target.y - origin.y) * progress), facing, elapsed, "Stand", visual.size, .7);
        continue;
      }
      if (payload.type === "razor-plasma") {
        const caster = state.structures.find(tower => tower.id === payload.towerId);
        if (!caster) continue;
        const step = (payload.tick - 1) % 46;
        const radius = Math.min(step, 45 - step);
        const ring = modelFor("AZ_diangun01_F_fx2");
        if (radius > 0) ring?.model(camera, toWorld(caster.x), toWorld(caster.y), 0, elapsed, "Stand", ring.size * radius / 8, .18);
        continue;
      }
      if (payload.type !== "zeus-cloud" || payload.visualUntilUs <= state.queue.nowUs) continue;
      modelScope = `zeus-cloud:${payload.cloudId}`;
      const visual = modelFor(payload.visualModelId);
      const age = (state.queue.nowUs - payload.visualUntilUs) / 1000 + (payload.visualModelId === "A106G048" ? 10000 : 5000);
      visual?.model(camera, toWorld(payload.point.x), toWorld(payload.point.y), 0, age, "Stand", visual.size, 0);
    }
    const drawnAuraSources: number[] = [];
    const drawnAuraRecipients: number[] = [];
    for (const tower of [...state.structures, ...(state.summons ?? [])]) {
      if (tower.abyssHidden) continue;
      modelScope = `unit:${tower.id}`;
      let visuals = modelFor(tower.pending?.upgradeTo ?? tower.templateId);
      const upgradingWithoutBirth = tower.pending?.upgradeTo && visuals?.duration("Birth") === undefined;
      if (upgradingWithoutBirth) visuals = modelFor(tower.templateId);
      if (!visuals) continue;
      if (tower.pending) {
        const birth = upgradingWithoutBirth ? undefined : visuals.duration("Birth");
        const finish = state.queue.pending.find(event => event.timerId === tower.pending!.timer);
        if (birth !== undefined && finish) {
          const seconds = tower.pending.upgradeTo ? towerLevels.get(tower.templateId)!.upgrade!.seconds :
            directBuilds[tower.templateId as keyof typeof directBuilds]?.seconds ?? towerLevels.get(tower.templateId)!.fields.bldtm.value;
          const progress = THREE.MathUtils.clamp(1 - (finish.dueUs - state.queue.nowUs) / (seconds * 1_000_000), 0, 1);
          const action = visuals.model(camera, toWorld(tower.x), toWorld(tower.y), .6, progress * birth, "Birth", visuals.size, visuals.lift);
          const box = screenBounds(action.bounds, action.matrix);
          if (box) unitHitBoxes.set(tower.id, box);
          renderedTowers.push(tower.pending.upgradeTo ?? tower.templateId);
          continue;
        }
        if (!tower.pending.upgradeTo) continue;
      }
      if (troopAuras.length && (tower.life?.hp ?? 1) > 0 && !tower.sleight) {
        const ownSkill = troopAuraSkill(tower);
        const ownModel = ownSkill && modelFor(ownSkill);
        if (ownModel) {
          ownModel.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", ownModel.size);
          drawnAuraSources.push(tower.id);
        }
        const active = troopAuras.find(({ source, skill }) => troopAuraInRange(source, tower) &&
          weapons[tower.templateId]?.some(weapon => troopAuraAffects(skill, weapon)));
        const targetModel = active && modelFor(active.skill === "N016" ? "BOac" : active.skill === "N103" ? "B017" : "B018");
        if (targetModel) {
          targetModel.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", targetModel.size,
            tower.spiritOrder ? toWorld(380) : tower.dragonShape ? toWorld(150) : visuals.lift);
          drawnAuraRecipients.push(tower.id);
        }
      }
      if (tower.morphShift) {
        const morph = modelFor(tower.morphShift.attribute === "STR" ? "morph_str_1" : "morph_agi_1");
        morph?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", morph.size, .4);
      }
      if (tower.illuminateCharge) {
        const orb = tower.illuminateCharge.orb;
        const visual = modelFor("FarseerMissile");
        visual?.model(camera, toWorld(orb.x), toWorld(orb.y), 0, elapsed - tower.illuminateCharge.startedUs / 1000, "Stand", visual.size, .5);
      }
      const attackTime = tower.lastAttackUs === undefined ? Infinity : elapsed - tower.lastAttackUs / 1000;
      const castTime = tower.lastCastUs === undefined ? Infinity : elapsed - tower.lastCastUs / 1000;
      const channeling = (tower.snow !== undefined || tower.leashToken !== undefined || tower.swordRainToken !== undefined ||
        tower.freezingFieldId !== undefined || tower.rearmTimer !== undefined || tower.illuminateCharge !== undefined) &&
        state.queue.nowUs < (tower.heroCastUntilUs ?? 0);
      const casting = castTime >= 0 && (channeling || castTime < 450 && castTime <= attackTime);
      const walking = tower.walkDirection !== undefined;
      const timing = tower.attack?.timing;
      const phase = timing?.windup ?? timing?.backswing;
      const attacking = !walking && (timing ? phase !== undefined : attackTime >= 0 && attackTime < 500);
      let attackFrame = attackTime;
      if (timing && phase) {
        const windup = phase === timing.windup;
        const phaseWork = windup ? timing.pointUs : timing.recoveryUs;
        const remaining = Math.max(0, phase.workUs - (state.queue.nowUs - phase.recordedUs) * weaponScheduleRate(timing.rawRate));
        attackFrame = ((windup ? 0 : timing.pointUs) + phaseWork - remaining) / 1000;
      }
      const target = tower.templateId === "H068" || tower.templateId === "G102"
        ? (tower.lastCastUs ?? -1) >= (tower.lastAttackUs ?? -1) ? tower.lastCastTarget : tower.lastAttackTarget
        : casting ? tower.lastCastTarget : tower.lastAttackTarget;
      const facing = tower.sunRay ? -tower.sunRay.angle : tower.walkDirection ? Math.atan2(-tower.walkDirection.y, tower.walkDirection.x) :
        target ? Math.atan2(tower.y - target.y, target.x - tower.x) : tower.templateId === "H068" || tower.templateId === "G102" ? 0 : .6;
      const size = visuals.size * towerScale(tower, state.queue.nowUs);
      const tint = tower.aphotic ? state.queue.nowUs<tower.aphotic.untilUs ? "red" : "blue" : tower.godsStrength?.variant === "A063"
        ? state.queue.nowUs < tower.godsStrength.untilUs ? "red" : "blue" : "player";
      for (const remnant of tower.stormRemnants ?? []) {
        const ghost = modelFor(remnant.visual, `storm-remnant:${remnant.id}`);
        ghost?.model(camera, toWorld(remnant.x), toWorld(remnant.y), facing, elapsed, "Stand", ghost.size, 0, undefined, true);
      }
      const spirits = tower.fireSpirits;
      if (tower.emp) {
        const effect = modelFor(tower.emp.visual, `emp:${tower.id}`);
        effect?.model(camera, toWorld(tower.emp.x), toWorld(tower.emp.y), 0, tower.emp.step * 100, "Stand",
          effect.size * (1 + .15 * tower.emp.step), 1);
        if (effect) renderedInvoker.push(`${tower.id}:${tower.emp.visual}:${tower.emp.step}`);
      }
      if (tower.meteor) {
        const effect = modelFor(tower.meteor.visual, `meteor:${tower.id}`);
        effect?.model(camera, toWorld(tower.meteor.x), toWorld(tower.meteor.y), Math.atan2(-tower.meteor.dy, tower.meteor.dx),
          tower.meteor.step * 100, "Stand", effect.size);
        if (effect) renderedInvoker.push(`${tower.id}:${tower.meteor.visual}:${tower.meteor.step}`);
      }
      if (tower.iceShards) {
        const shard = tower.iceShards;
        const visual = modelFor("q074", `ice-shards:${tower.id}`);
        if (visual) renderedTusk.push(`${tower.id}:q074:${shard.step}`);
        visual?.model(camera, toWorld(shard.x), toWorld(shard.y), Math.atan2(-shard.dy, shard.dx),
          elapsed, "Stand", visual.size, 1.5);
      }
      if (tower.frozenSigil) {
        const sigil = tower.frozenSigil;
        const visual = modelFor(sigil.visual, `sigil:${tower.id}`);
        if (visual) renderedTusk.push(`${tower.id}:${sigil.visual}`);
        visual?.model(camera, toWorld(sigil.x), toWorld(sigil.y), 0,
          elapsed - (sigil.untilUs / 1000 - 10000), "Stand", visual.size, 2);
        const aura = modelFor("tusk-sigil-aura", `sigil-aura:${tower.id}`);
        aura?.model(camera, toWorld(sigil.x), toWorld(sigil.y), 0, elapsed, "Stand", aura.size, 2);
      }
      if (tower.naturesAid) {
        const rank = tower.hero!.ranks[tower.templateId === "G093" ? "A273" : "A265"];
        const age = elapsed - (tower.naturesAid.untilUs / 1000 - 10000);
        // AUls movement is native-engine behavior. Preserve its count, source
        // models and 300 roaming area with deterministic game-time orbits.
        for (let index = 0; index < rank + 2; index++) {
          const radius = 100 + 200 * (index + 1) / (rank + 2);
          const angle = index * Math.PI * 2 / (rank + 2) + age / 1000 * 400 / radius;
          const wisp = modelFor(tower.templateId === "G093" ? "b202" : "b195", `attendant:${tower.id}:${index}`);
          if (wisp) renderedAttendants.push(`${tower.id}:${index}:${angle.toFixed(6)}`);
          wisp?.model(camera, toWorld(tower.x + radius * Math.cos(angle)), toWorld(tower.y + radius * Math.sin(angle)),
            -angle - Math.PI / 2, age, "Stand", wisp.size, 1.5);
        }
      }
      if (spirits) for (const [index, [ox, oy]] of [[200, 200], [200, -200], [-200, 200], [-200, -200]].entries()) {
        const spirit = modelFor(spirits.visual, `phoenix-spirit:${tower.id}:${index}`);
        const from = { x: spirits.origin.x + ox, y: spirits.origin.y + oy };
        const progress = spirits.step / 20;
        spirit?.model(camera, toWorld(from.x + (spirits.point.x - from.x) * progress),
          toWorld(from.y + (spirits.point.y - from.y) * progress), Math.atan2(from.y - spirits.point.y, spirits.point.x - from.x),
          elapsed, "Stand", spirit.size);
      }
      if (tower.supernova) {
        const egg = modelFor(tower.supernova.visual);
        egg?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", egg.size);
        continue;
      }
      if (tower.ballLightning) {
        const ball = modelFor(tower.ballLightning.visual);
        ball?.model(camera, toWorld(tower.x), toWorld(tower.y), Math.atan2(-tower.ballLightning.dy, tower.ballLightning.dx),
          elapsed, "Stand", ball.size);
        continue;
      }
      const leaping = !!tower.priestessLeap && tower.spellWindup === undefined && !attacking;
      const action = visuals.model(camera, toWorld(tower.x), toWorld(tower.y), facing,
        tower.rikiTricks ? 0 : leaping ? castTime : casting ? channeling ? castTime % 450 : castTime : attacking ? attackFrame : elapsed,
        tower.rikiTricks ? "Spell" : leaping ? "Walk" : casting ? "Spell" : walking ? "Walk" : attacking ? "Attack" : "Stand", size,
        (tower.spiritOrder ? toWorld(380) : tower.dragonShape ? toWorld(150) : visuals.lift) + toWorld(tower.priestessLeap?.height ?? 0), tint,
        !!tower.sleight || (tower.ghostWalk?.untilUs ?? 0) > state.queue.nowUs || (tower.priestessAuras?.A291?.untilUs ?? 0) > state.queue.nowUs,
        { instanceId: tower.id, timeMs: elapsed, frozen: !!tower.rikiTricks,
          vertexColor: tower.summon?.skillId==="A393" ? [135/255,1,100/255] : (tower.timberOverloadUntilUs ?? 0)>state.queue.nowUs ? [1,100/255,100/255] : (tower.ghoulRage?.untilUs ?? 0) > state.queue.nowUs ? [23/255,23/255,23/255] : undefined,
          opacity: tower.summon?.skillId==="A393" ? 150/255 : tower.meld ? .4 : tower.rikiTricks ? 0 : tower.summon?.arcDouble ? .5 : tower.summon?.voidWalker ? tower.summon.voidWalker.used ? 0 : .5 :
            tower.hero?.ranks.A312 ? Math.floor((100 - 15 * tower.hero.ranks.A312) * 255 / 100) / 255 : undefined });
      allyAttachments.set(tower.id, { origin: action.attachmentPoint("origin"),
        overhead: action.attachmentPoint("overhead") ?? action.attachmentPoint("head"),
        head: allyHeadTargets.has(tower.id) ? action.attachmentPoint("head") : undefined,
        "hand left": allyLeftHandTargets.has(tower.id) ? action.attachmentPoint("hand left") : undefined,
        "hand right": allyRightHandTargets.has(tower.id) ? action.attachmentPoint("hand right") : undefined,
        chest: allyChestTargets.has(tower.id) ? action.attachmentPoint("chest") : undefined });
      if (tower.hero?.ranks.A397 && state.queue.nowUs>=(tower.mistCurseReadyUs ?? Infinity)) {
        const curse=modelFor("mist-curse",`mist-curse:${tower.id}`);
        for (const attachment of ["hand right","weapon"]) {
          const point=action.attachmentPoint(attachment);
          curse?.model(camera,point?.x ?? toWorld(tower.x),point?.z ?? toWorld(tower.y),0,elapsed,"Stand",curse.size,point?.y ?? curse.lift);
        }
      }
      if ((tower.ghostWalk?.untilUs ?? 0) > state.queue.nowUs) renderedInvoker.push(`${tower.id}:ghost-walk`);
      if (tower.templateId === "H069" || tower.templateId === "G108") renderedPriestess.push(
        `${tower.id}:${tower.templateId}:${tower.priestessLeap?.height ?? 0}:${(tower.priestessAuras?.A291?.untilUs ?? 0) > state.queue.nowUs ? "moonlight" : "visible"}:${leaping ? "Walk" : casting ? "Spell" : walking ? "Walk" : attacking ? "Attack" : "Stand"}`);
      if (tower.templateId === "H070" || tower.templateId === "G109") renderedRiki.push(
        `${tower.id}:${tower.templateId}:${tower.rikiTricks ? "tricks" : "passive"}:${tower.rikiTricks ? 0 : tower.hero?.ranks.A312 ? Math.floor((100 - 15 * tower.hero.ranks.A312) * 255 / 100) : 255}`);
      if (tower.templateId === "b221" || tower.templateId === "b222") renderedInvoker.push(`${tower.id}:${tower.templateId}`);
      if (tower.painStacks !== undefined) {
        for (const [id, digit] of [["q048", tower.painStacks % 10], ["q049", Math.floor(tower.painStacks / 10)]] as const) {
          const number = modelFor(id, `queen-pain:${tower.id}:${id}`);
          number?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, 0, "Stand", number.size, 0, undefined, false,
            { instanceId: tower.id, timeMs: elapsed, frozen: true, sequence: digit });
        }
      }
      if (tower.invoker) for (const [index, ball] of tower.invoker.balls.entries()) {
        if (tower.invoker.inactiveBalls?.includes(index)) continue;
        const point = action.attachmentPoint(["sprite first", "sprite second", "sprite third"][index]);
        const id = ball === "A285" ? tower.templateId === "G102" ? "T491" : "T501" :
          ball === "A286" ? tower.templateId === "G102" ? "T494" : "T504" : tower.templateId === "G102" ? "T497" : "T507";
        const orb = modelFor(id, `invoker-orb:${tower.id}:${index}`);
        if (point && orb) {
          orb.model(camera, point.x, point.z, facing, elapsed, "Stand", orb.size, point.y);
          renderedInvoker.push(`${tower.id}:${id}:${index}`);
        }
      }
      const box = screenBounds(action.bounds, action.matrix);
      if (box) unitHitBoxes.set(tower.id, box);
      if (tower.sleight) {
        const ghost = modelFor(tower.sleight.visual);
        ghost?.model(camera, toWorld(tower.sleight.x), toWorld(tower.sleight.y), facing,
          elapsed, "Stand", ghost.size, 0, undefined, true);
      }
      if (tower.flameGuard && tower.flameGuard.startedUs === undefined) {
        const flame = modelFor(tower.templateId === "G065" ? "A179G065" : "A179");
        flame?.model(camera, toWorld(tower.x), toWorld(tower.y), facing, elapsed, "Stand", flame.size);
      }
      if (tower.pressTheAttack && tower.pressTheAttack.startedUs === undefined && tower.pressTheAttack.untilUs > state.queue.nowUs) {
        const visual = modelFor("A133");
        visual?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", visual.size, 1);
      }
      if (tower.innerVitality) {
        const visual = modelFor("HuoXueShu");
        visual?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", visual.size, .55);
      }
      if (tower.duel) {
        const { targetId, point, skin, untilUs } = tower.duel;
        const ageUs = state.queue.nowUs - untilUs + 5_000_000;
        const target = state.enemies.find(enemy => enemy.id === targetId);
        if (skin && ageUs < 5_000_000) {
          const visual = modelFor("JueDouing");
          visual?.model(camera, toWorld(point.x), toWorld(point.y), 0, ageUs / 1000, "Stand", visual.size);
        }
        if (ageUs < 4_000_000) {
          const visual = modelFor("JueDou");
          visual?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, ageUs / 1000, "Stand", visual.size, 1.3);
          if (target) visual?.model(camera, toWorld(target.x), toWorld(target.y), 0, ageUs / 1000, "Stand", visual.size, 1.3);
        }
      }
      const slash = tower.omnislash;
      if (slash) {
        const visual = modelFor(slash.templateId);
        const age = elapsed - slash.lastAttackUs / 1000;
        visual?.model(camera, toWorld(slash.x), toWorld(slash.y), slash.facing * Math.PI / 180,
          Math.max(0, age), age < 400 ? "Attack" : "Stand", visual.size);
      }
      if (tower.demonflameTimer !== undefined) {
        const flames = modelFor("B165");
        if (flames) {
          flames.model(camera, toWorld(tower.x), toWorld(tower.y), facing, elapsed, "Stand", flames.size);
          renderedDemonflame.push(tower.id);
        }
      }
      if (tower.hero?.growthBonus) canvas.dataset.growthModelSize = String(heroModelScale(tower.hero, tower.templateId));
      renderedTowers.push(tower.templateId);
      if (walking) walkingWolves.push(tower.id);
      if (action.substitute) substituteActions.push(`${tower.templateId}:${action.substitute}:${action.progress}`);
      if (tower.templateId === "H021") {
        canvas.dataset.towerModelClip = casting ? "Spell" : attacking ? "Attack" : "Stand";
        canvas.dataset.towerModelFrame = String(action.frame);
      }
    }
    for (let index = towerExits.length - 1; index >= 0; index--) {
      const exit = towerExits[index];
      const age = elapsed - exit.atUs / 1000;
      const visuals = modelFor(exit.templateId, `exit:${exit.id}:${exit.atUs}`);
      if (age >= (visuals?.duration("Death") ?? 720)) {
        towerExits.splice(index, 1);
        continue;
      }
      const action = visuals?.model(camera, toWorld(exit.x), toWorld(exit.y), 0, age, "Death", visuals.size * exit.modelScale);
      if (action?.substitute) substituteActions.push(`${exit.templateId}:${action.substitute}:${action.progress}`);
    }
    canvas.dataset.renderedTowers = renderedTowers.join(",");
    canvas.dataset.renderedAttendants = renderedAttendants.join(",");
    canvas.dataset.renderedTusk = renderedTusk.join(",");
    canvas.dataset.renderedInvoker = renderedInvoker.join(",");
    canvas.dataset.renderedPriestess = renderedPriestess.join(",");
    canvas.dataset.renderedRiki = renderedRiki.join(",");
    canvas.dataset.walrusFlights = Object.entries(state.walrusFlights ?? {})
      .map(([id, flight]) => `${id}:${flight.step}:${flight.height}`).join(",");
    canvas.dataset.renderedImpetus = renderedImpetus.join(",");
    canvas.dataset.walkingWolves = walkingWolves.join(",");
    for (const [id,tree] of Object.entries(state.natureTrees ?? {})) {
      const visual=modelFor("q143",`nature-tree:${id}`);
      visual?.model(camera,toWorld(tree.x),toWorld(tree.y),0,elapsed,"Stand",visual.size);
    }
    for (const tower of state.structures) {
      if (tower.chakram) {
        const wheel=tower.chakram,visual=modelFor(tower.templateId==="G332"?"q145":"q142",`chakram:${tower.id}`);
        visual?.model(camera,toWorld(wheel.x),toWorld(wheel.y),0,elapsed,"Stand",visual.size);
      }
      if (tower.flamebreak) {
        const flight=tower.flamebreak, visual=modelFor("q141",`flamebreak:${tower.id}`);
        visual?.model(camera,toWorld(flight.x),toWorld(flight.y),Math.atan2(-flight.dy,flight.dx),elapsed,"Stand",visual.size,toWorld(flight.height));
      }
      if (tower.fireflyIntro) for (const sign of [-1,1]) {
        const angle=sign*tower.fireflyIntro.step*3*Math.PI/180;
        const x=tower.x+800*Math.cos(angle),y=tower.y+800*Math.sin(angle);
        const plane=modelFor("q119",`firefly-plane:${tower.id}:${sign}`),fire=modelFor("bat-plane-fire",`firefly-fire:${tower.id}:${sign}`);
        plane?.model(camera,toWorld(x),toWorld(y),-angle-sign*Math.PI/2,elapsed,"Stand",plane.size,toWorld(150));
        fire?.model(camera,toWorld(x),toWorld(y),0,elapsed,"Stand",fire.size,toWorld(150));
      }
    }
    for (const tower of state.structures) if (tower.iceVortexTimer!==undefined) {
      const vortex = modelFor("ice-vortex", `ice-vortex:${tower.id}`);
      vortex?.model(camera, toWorld(tower.x), toWorld(tower.y), 0, elapsed, "Stand", vortex.size);
    }
    for (const tower of state.structures) if (tower.pudgeHook) {
      const hook = tower.pudgeHook, facing = Math.atan2(-hook.dy, hook.dx);
      for (const [index, point] of hook.segments.entries()) {
        const chain = modelFor(tower.templateId === "G328" ? "q114" : "q111", `hook-chain:${tower.id}:${index}`);
        chain?.model(camera, toWorld(point.x), toWorld(point.y), facing, elapsed, "Stand", chain.size);
      }
      const head = modelFor(tower.templateId === "G328" ? "q113" : "q111", `hook-head:${tower.id}`);
      head?.model(camera, toWorld(hook.head.x), toWorld(hook.head.y), facing, elapsed, "Stand", head.size);
    }
    if (state.wildAxes) {
      for (const [id, flight] of Object.entries(state.wildAxes)) for (const [index, axe] of flight.axes.entries()) {
        const blade = modelFor("q053", `axe:${id}:${index}`);
        if (!blade) continue;
        blade.model(camera, toWorld(axe.x), toWorld(axe.y), flight.step * .7, elapsed, "Stand", blade.size, .48);
      }
    }
    canvas.dataset.renderedDemonflame = renderedDemonflame.join(",");
    canvas.dataset.towerActionSubstitutes = substituteActions.join(",");
    if (troopAuras.length || canvas.dataset.troopAuraSources) {
      canvas.dataset.troopAuraSources = drawnAuraSources.join(",");
      canvas.dataset.troopAuraRecipients = drawnAuraRecipients.join(",");
    }
    const renderedEnemies = new Set<string>();
    const castingEnemies = new Set<string>();
    const headPoints = new Map<number, THREE.Vector3>();
    const overheadPoints = new Map<number, THREE.Vector3>();
    const rikiChestPoints = new Map<number, THREE.Vector3>();
    const rikiHitTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.unitId === "riki-hit" || effect.unitId === "riki-hit-skin" || effect.attachment === "chest")
      .map(effect => effect.enemyId));
    const headTargets = new Set((state.battleAnimations ?? []).filter(effect => effect.unitId === "T188" || effect.unitId === "A178G065" || effect.attachment === "head")
      .map(effect => effect.enemyId));
    const deathAuras = state.structures.filter(tower => tower.hero?.ranks.A235 && !tower.pending && (tower.life?.hp ?? 1) > 0);
    for (const enemy of state.enemies) {
      if (!canSeeEnemy(state, enemy) || state.queue.nowUs < (enemy.phaseUntilUs ?? 0)) continue;
      modelScope = `enemy:${enemy.id}`;
      const hexed = enemy.hexSourceId !== undefined || state.queue.nowUs < (enemy.hexUntilUs ?? 0);
      const visuals = (hexed ? modelFor(enemy.hexForm ?? "nsha") : undefined) ?? modelFor(enemy.unitId);
      if (!visuals) continue;
      const direction = enemyFacingVector(enemy);
      const facing = Math.atan2(-direction.y, direction.x);
      const stopped = state.queue.nowUs < Math.max(enemy.stunUntilUs ?? 0, enemy.wraithMarkUntilUs ?? 0, enemy.iceBindingUntilUs ?? 0, enemy.bearRootUntilUs ?? 0, enemy.bearRoarUntilUs ?? 0, enemy.doomUntilUs ?? 0, enemy.duelLockUntilUs ?? 0, enemy.searingChainsUntilUs ?? 0) || !!enemy.leashes?.length || !!enemy.torrentLift || !!enemy.ravageLift || !!enemy.impaleLift || !!enemy.walrusLift || !!enemy.tornadoLift || !!enemy.oraclePauseUntilUs || !!enemy.timePause;
      const castAge = state.queue.nowUs - Math.max(enemy.graveCastUs ?? -Infinity, enemy.lastSpellUs ?? -Infinity);
      const casting = !hexed && !stopped && castAge < 500_000;
      const stone = enemy.stoneGaze;
      const frozenFrameUs = stone?.frozenFrameUs === undefined ? enemy.timePause?.frozenFrameUs :
        Math.min(stone.frozenFrameUs, enemy.timePause?.frozenFrameUs ?? Infinity);
      const frozen = frozenFrameUs !== undefined;
      const clip = frozen ? "Walk" : casting ? "Spell" : stopped || enemy.welfare ? "Stand" : "Walk";
      const lift = toWorld((enemy.torrentLift?.height ?? 0) + (enemy.ravageLift?.height ?? 0) + (enemy.impaleLift?.height ?? 0) + (enemy.sandLift?.height ?? 0) + (enemy.walrusLift?.height ?? 0) + (enemy.tornadoLift?.height ?? 0)) +
        visuals.lift + (enemy.welfare ? .07 + .055 * Math.sin((elapsed + enemy.id * 87) / 120) : 0);
      const modelTime = frozen ? frozenFrameUs / 1000 + enemy.id * 87 : casting ? castAge / 1000 : elapsed + enemy.id * 87;
      const action = visuals.model(camera, toWorld(enemy.x), toWorld(enemy.y), facing, modelTime, clip, visuals.size * (enemy.hookSoul?.scale ?? 1), lift,
        stone?.frozenFrameUs !== undefined && !stone.crystalline ? "stone" : undefined, !!enemy.replica || !!enemy.hookSoul,
        { instanceId: enemy.id, timeMs: elapsed, frozen });
      if (headTargets.has(enemy.id)) {
        const head = action.attachmentPoint("head");
        if (head) headPoints.set(enemy.id, head);
      }
      if (enemy.coldSnap) {
        const overhead = action.attachmentPoint("overhead") ?? action.attachmentPoint("head");
        if (overhead) overheadPoints.set(enemy.id, overhead);
      }
      if (rikiHitTargets.has(enemy.id)) {
        const chest = action.attachmentPoint("chest");
        if (chest) rikiChestPoints.set(enemy.id, chest);
      }
      const box = screenBounds(action.bounds, action.matrix);
      if (box) unitHitBoxes.set(enemy.id, box);
      if (frozen && stone?.crystalline) {
        const crystal = modelFor("AZ_ShuiJingShiHua");
        crystal?.model(camera, toWorld(enemy.x), toWorld(enemy.y), 0, elapsed, "Stand", crystal.size);
      }
      if (enemy.shadowWindSlow) {
        const wind = modelFor("X003");
        wind?.model(camera, toWorld(enemy.x), toWorld(enemy.y), facing, elapsed, "Stand", wind.size);
      }
      if (enemy.bristleGooSlow) {
        const goo = modelFor("B149");
        goo?.model(camera, toWorld(enemy.x), toWorld(enemy.y), facing, elapsed, "Stand", goo.size, lift + .62);
      }
      if (deathAuras.some(tower => (tower.x - enemy.x) ** 2 + (tower.y - enemy.y) ** 2 <= 700 ** 2) &&
          !enemy.abilities?.some(id => ["Amim", "ACm2", "ACm3", "ACmi", "AImu", "AImx", "T060", "Aloc"].includes(id))) {
        const aura = modelFor("A235");
        aura?.model(camera, toWorld(enemy.x), toWorld(enemy.y), 0, elapsed, "Stand", aura.size);
      }
      if (enemy.unitId === "m001") canvas.dataset.enemyModelFrame = String(action.frame);
      renderedEnemies.add(enemy.unitId);
      if (casting) castingEnemies.add(enemy.unitId);
    }
    const animations: NonNullable<Match["battleAnimations"]> = state.battleAnimations ?? (state.recentHits ?? []).flatMap(hit =>
      hit.deadUnitId ? [{ ...hit, unitId: hit.deadUnitId, kind: "death" as const }] : []);
    const renderedDeaths = [];
    const renderedRevives = [];
    const effectCounts = new Map<string, number>();
    for (const effect of animations) {
      if (effect.unitId === "DRAL") continue;
      const identity = `${effect.kind}:${effect.unitId}:${effect.atUs}:${effect.x}:${effect.y}:${effect.enemyId}:${effect.instanceId ?? ""}`;
      const ordinal = effectCounts.get(identity) ?? 0;
      effectCounts.set(identity, ordinal + 1);
      modelScope = `effect:${identity}:${ordinal}`;
      const age = elapsed - effect.atUs / 1000;
      if (effect.kind === "model-effect" && effect.unitId === "A234") {
        if (age < 0 || age >= 7000) continue;
        const marker = modelFor("A234");
        if (marker) for (let index = 1; index <= 18; index++) {
          const angle = index * Math.PI / 9;
          marker.model(camera, toWorld(effect.x + Math.cos(angle) * 600), toWorld(effect.y + Math.sin(angle) * 600),
            0, age, "Stand", marker.size);
        }
        continue;
      }
      if (effect.kind === "model-effect" && (effect.unitId === "T188" || effect.unitId === "A178G065")) {
        const attached = state.enemies.find(enemy => enemy.id === effect.enemyId);
        if (!attached || !canSeeEnemy(state, attached) || age < 0 || age >= (effect.durationUs ?? 1_000_000) / 1000) continue;
        const head = headPoints.get(attached.id);
        const visual = modelFor(effect.unitId);
        visual?.model(camera, head?.x ?? toWorld(attached.x), head?.z ?? toWorld(attached.y), 0, age, "Stand", visual.size, head?.y ?? .65);
        if (effect.unitId === "A178G065") {
          const origin = modelFor("A178G065-2");
          origin?.model(camera, toWorld(attached.x), toWorld(attached.y), 0, age, "Stand", origin.size);
        }
        continue;
      }
      if (effect.kind === "model-effect" && ["T205", "T198", "T199", "staraura", "AZ_diangun01_F_fx2"].includes(effect.unitId)) {
        const visual = modelFor(effect.unitId);
        const duration = effect.unitId === "T205" ? 1000 / 1.2 : (effect.durationUs ?? 600_000) / 1000;
        if (visual && age >= 0 && age < duration) {
          const progress = age / duration;
          const dx = (effect.target?.x ?? effect.x) - effect.x;
          const dy = (effect.target?.y ?? effect.y) - effect.y;
          visual.model(camera, toWorld(effect.x + dx * progress), toWorld(effect.y + dy * progress),
            Math.atan2(-dy, dx), age, "Stand", visual.size, effect.unitId === "T205" ? .5 : 0);
        }
        continue;
      }
      if (effect.kind === "model-effect" &&
          ["darkmending", "HAJT1", "fatesedict", "falsepromise", "HAJT3", "shenYuZhe", "HAJT2", "A178", "A178G065"].includes(effect.unitId)) {
        const attached = effect.enemyId !== undefined ? state.enemies.find(enemy => enemy.id === effect.enemyId) : undefined;
        if (effect.enemyId !== undefined && (!attached || !canSeeEnemy(state, attached))) continue;
        const visual = modelFor(effect.unitId);
        const point = attached ?? effect;
        const lift = effect.unitId === "darkmending" || effect.unitId === "HAJT1" ||
          effect.unitId === "falsepromise" || effect.unitId === "HAJT3" ? .65 : 0;
        if (visual && age >= 0 && age < (effect.durationUs ?? 1_000_000) / 1000)
          visual.model(camera, toWorld(point.x), toWorld(point.y), 0, age, "Stand", visual.size, lift);
        continue;
      }
      if (effect.kind === "model-effect" && ["H119", "T172", "T260", "H120", "T276", "T277", "T279"].includes(effect.unitId)) {
        const destination = effect.target;
        const speed = effect.unitId === "T276" ? 1.4 : effect.unitId === "T279" ? 1 : 3;
        const duration = effect.durationUs !== undefined ? effect.durationUs / 1000 :
          Math.max(1, Math.hypot((destination?.x ?? effect.x) - effect.x, (destination?.y ?? effect.y) - effect.y) / speed);
        const model = modelFor(effect.unitId);
        if (model && age >= 0 && age < duration) {
          const progress = age / duration;
          const dx = (destination?.x ?? effect.x) - effect.x;
          const dy = (destination?.y ?? effect.y) - effect.y;
          model.model(camera, toWorld(effect.x + dx * progress), toWorld(effect.y + dy * progress),
            Math.atan2(-dy, dx), age, "Stand", model.size, destination ? .75 : 0);
        }
        continue;
      }
      if (effect.kind === "model-effect" && ["T231", "N731", "netherinferno", "UndeadMineCircle", "FeralSpiritTarget"].includes(effect.unitId)) {
        const destination = effect.target;
        const duration = destination ? Math.max(1, Math.hypot(destination.x - effect.x, destination.y - effect.y) /
          (effect.unitId === "N731" ? 1.8 : 1)) : 650;
        const model = modelFor(effect.unitId);
        if (model && age >= 0 && age < duration) {
          const progress = age / duration;
          const x = effect.x + ((destination?.x ?? effect.x) - effect.x) * progress;
          const y = effect.y + ((destination?.y ?? effect.y) - effect.y) * progress;
          const lift = destination ? .2 + .2 * Math.sin(Math.PI * progress) : 0;
          model.model(camera, toWorld(x), toWorld(y), 0, age, "Stand", model.size, lift);
        }
        continue;
      }
      if (effect.kind === "model-effect" && ["T216", "T217", "T398", "calldown_flyup", "calldown_flydown", "jijie", "calldown_4", "VolcanoMissile"].includes(effect.unitId)) {
        const rocket = effect.unitId === "T216" || effect.unitId === "T217" || effect.unitId === "T398";
        const target = effect.target ?? effect;
        const duration = rocket ? Math.max(1, Math.hypot(target.x - effect.x, target.y - effect.y) / (effect.unitId === "T217" ? 1.6 : .9)) :
          effect.unitId === "calldown_flyup" ? 1000 : effect.unitId === "VolcanoMissile" ? 500 : 2000;
        if (age >= 0 && age < duration) {
          const progress = age / duration;
          const x = effect.x + (target.x - effect.x) * progress;
          const y = effect.y + (target.y - effect.y) * progress;
          const lift = rocket ? .2 + .2 * Math.sin(Math.PI * progress) : effect.unitId === "calldown_flyup" ? progress :
            effect.unitId === "calldown_flydown" ? 1 - progress : effect.unitId === "VolcanoMissile" ? toWorld(-150) : 0;
          const facing = Math.atan2(effect.y - target.y, target.x - effect.x);
          const visual = modelFor(effect.unitId);
          visual?.model(camera, toWorld(x), toWorld(y), facing, age, "Stand", visual.size, lift);
        }
        continue;
      }
      if (effect.kind === "model-effect" && effect.unitId === "T583") {
        const duration=effect.durationUs!/1000;
        if (age<0 || age>=duration) continue;
        const target=effect.target!,fraction=age/duration;
        const distance=Math.hypot(target.x-effect.x,target.y-effect.y);
        const arc=Number(mapObjects.abilities.T583.profile.Missilearc);
        const visual=modelFor("T583");
        visual?.model(camera,toWorld(effect.x+(target.x-effect.x)*fraction),toWorld(effect.y+(target.y-effect.y)*fraction),
          Math.atan2(effect.y-target.y,target.x-effect.x),age,"Stand",visual.size,toWorld(4*arc*distance*fraction*(1-fraction)));
        continue;
      }
      if (effect.kind === "model-effect" && (effect.unitId === "q055" || effect.unitId === "q058")) {
        if (age < 0 || age >= 780) continue;
        const target = effect.target!;
        const model = modelFor(effect.unitId);
        const fraction = Math.min(12, Math.floor(age / 60)) / 12;
        const x = effect.x + (target.x - effect.x) * fraction;
        const y = effect.y + (target.y - effect.y) * fraction;
        model?.model(camera, toWorld(x), toWorld(y), Math.atan2(effect.y - target.y, target.x - effect.x), age, "Stand", model.size, .18);
        continue;
      }
      if (effect.kind === "model-effect") {
        const attached = effect.enemyId === undefined ? undefined : state.enemies.find(enemy => enemy.id === effect.enemyId);
        if (effect.enemyId !== undefined && (!attached || !canSeeEnemy(state, attached))) continue;
        const ally = effect.allyId === undefined ? undefined : [...state.structures, ...(state.summons ?? [])].find(unit => unit.id === effect.allyId);
        if (effect.allyId !== undefined && !ally) continue;
        if ((effect.unitId === "alacrity" || effect.unitId === "alacrity-skin") && ally?.alacrity?.untilUs !== effect.atUs + effect.durationUs!) continue;
        if (effect.unitId === "centaur-inner-fire" && Math.max(ally?.centaurInnerFire?.untilUs ?? 0, ally?.centaurBerserk?.untilUs ?? 0) !== effect.atUs + effect.durationUs!) continue;
        if (effect.unitId === "A133" && ally?.pressTheAttack?.untilUs !== effect.atUs + effect.durationUs!) continue;
        if ((effect.unitId === "A179" || effect.unitId === "A179G065") && ally?.flameGuard?.startedUs !== effect.atUs) continue;
        const attachment = effect.attachment ? effect.allyId !== undefined ? allyAttachments.get(effect.allyId)?.[effect.attachment] :
          effect.attachment === "head" ? headPoints.get(attached!.id) : effect.attachment === "overhead" ? overheadPoints.get(attached!.id) :
            effect.attachment === "chest" ? rikiChestPoints.get(attached!.id) : undefined :
          effect.unitId === "riki-hit" || effect.unitId === "riki-hit-skin" ? rikiChestPoints.get(attached!.id) :
          effect.unitId === "cold-snap" || effect.unitId === "cold-snap-skin" ? overheadPoints.get(attached!.id) :
          effect.allyId === undefined ? undefined : effect.unitId === "alacrity" || effect.unitId === "alacrity-skin" ?
            allyAttachments.get(effect.allyId)?.overhead : allyAttachments.get(effect.allyId)?.origin;
        if (effect.unitId === "abyss-refraction" && (!attached?.abyssRefraction || attached.abyssRefraction.untilUs<=state.queue.nowUs)) continue;
        if (effect.unitId === "abyss-repulse-warning" && attached?.spellCastingUntilUs!==effect.atUs+effect.durationUs!) continue;
        if (effect.unitId === "ghoul-wounds" && attached?.openWounds?.untilUs !== effect.atUs + effect.durationUs!) continue;
        if (effect.unitId === "ancient-seal" && attached?.ancientSealUntilUs !== effect.atUs + effect.durationUs!) continue;
        if (effect.unitId === "T409" && attached?.illuminateBlindUntilUs !== effect.atUs + effect.durationUs!) continue;
        const dragonBreath = effect.unitId === "A008" || effect.unitId === "A008G077";
        const spin = effect.unitId === "T1837";
        const coupGround = effect.unitId.startsWith("PhantomAssassin_C");
        const coupWeapon = effect.unitId === "AZ_PA_C";
        const ghostShip = effect.unitId === "T079" || effect.unitId === "T080";
        const soulTravel = effect.unitId === "ice-blast-first" || effect.unitId === "ice-blast-second" || effect.unitId.startsWith("queen-dagger") || effect.unitId.startsWith("queen-scream") && effect.unitId !== "queen-scream-caster" || ghostShip || effect.unitId === "ChimaeraLightningMissile" || effect.unitId === "LightningBoltMissile" || effect.unitId === "T207" || effect.unitId === "T408" || effect.unitId === "T001" || effect.unitId === "T135" || effect.unitId === "T136" || effect.unitId === "A064" || effect.unitId === "T077";
        const manaBreak = effect.unitId === "SpellBreakerAttack" || effect.unitId === "AZ_D036";
        const duration = effect.durationUs !== undefined ? effect.durationUs / 1000 : spin ? 400 : dragonBreath ? 2000 : effect.unitId === "A132" ? 200 : ghostShip ? 1750 : effect.unitId === "A064" ? 1000 / 1.1 : effect.unitId === "T1946" ? 500 : effect.unitId === "FrostArmorTarget" ? 8000 : coupGround || coupWeapon || effect.unitId === "SJ_XF" || effect.unitId === "T131" ? 4000 : effect.unitId === "FaerieFire" ? 10000 : effect.unitId === "T098" ? 5000 : effect.unitId === "TauntCaster" ? 2000 : effect.unitId === "B137" ? 7000 :
          effect.unitId === "T051" || effect.unitId === "T051G041" ? 5000 : effect.unitId === "superdarkflash" ? 1500 :
          manaBreak ? 500 : soulTravel || ["DoomDeath", "MCXX1", "XiaoYuRenAtt", "Disenchant", "T664", "enchantment", "A084", "ShuiDaoHands"].includes(effect.unitId) ? 1000 : 800;
        if (age >= 0 && age < duration) {
          const visual = modelFor(effect.unitId);
          const facing = effect.target && (coupGround || coupWeapon || soulTravel || dragonBreath || effect.unitId === "q063" || effect.unitId === "conquest-melee") ?
            Math.atan2(effect.y - effect.target.y, effect.target.x - effect.x) + (coupGround ? Math.PI : 0) : 0;
          const point = soulTravel && effect.target ? {
            x: effect.x + (effect.target.x - effect.x) * age / duration,
            y: effect.y + (effect.target.y - effect.y) * age / duration,
          } : attached ?? ally ?? effect;
          visual?.model(camera, attachment?.x ?? toWorld(point.x), attachment?.z ?? toWorld(point.y), spin ? age / 60 : facing,
            effect.unitId === "A132" ? age * 4 : effect.unitId === "sun-strike-start-skin" ? age * 2.5 : effect.unitId === "light-strike-earthquake" || effect.unitId === "item-starfall" ? age * 2 : effect.unitId === "q078" ? age * .6 : age, "Stand", visual.size * (effect.scale ?? 1),
            attachment?.y ?? (effect.unitId.startsWith("walrus-hit") && attached ? toWorld((sourceUnits[attached.unitId]?.flyHeight ?? 0) +
              (attached.walrusLift?.height ?? 0) + (attached.torrentLift?.height ?? 0) + (attached.ravageLift?.height ?? 0) + (attached.impaleLift?.height ?? 0) + (attached.sandLift?.height ?? 0) + (attached.tornadoLift?.height ?? 0)) :
              effect.unitId.startsWith("fireworks-") ? toWorld(500) : effect.unitId === "willow-wisp" ? toWorld(250) : effect.unitId === "phoenix-ray-end-ice" ? -1.5 :
              effect.unitId === "Disenchant" || effect.unitId === "FaerieFire" || effect.unitId === "FarseerMissile" || coupWeapon ? .6 : 0), undefined, false, { instanceId: modelScope, timeMs: elapsed, opacity: effect.opacity });
          if (visual && effect.allyId !== undefined) renderedAllyEffects.push(`${effect.allyId}:${effect.unitId}:${(attachment?.x ?? toWorld(point.x)).toFixed(6)}:${(attachment?.z ?? toWorld(point.y)).toFixed(6)}`);
          if (visual && (effect.unitId === "riki-cloud" || effect.unitId === "riki-cloud-skin")) renderedRikiClouds.push(String(effect.instanceId));
        }
        continue;
      }
      if (age < 0) continue;
      if (effect.kind === "revive" && age < 600) renderedRevives.push(effect.unitId);
      if (effect.kind !== "death") continue;
      const visuals = modelFor(effect.unitId);
      if (!visuals || age >= (visuals.duration("Death") ?? 720)) continue;
      visuals.model(camera, toWorld(effect.x), toWorld(effect.y), 0, age, "Death", visuals.size);
      renderedDeaths.push(effect.unitId);
    }
    canvas.dataset.battleDeaths = renderedDeaths.join(",");
    canvas.dataset.allyEffects = renderedAllyEffects.join(",");
    canvas.dataset.rikiClouds = renderedRikiClouds.join(",");
    canvas.dataset.battleRevives = renderedRevives.join(",");
    canvas.dataset.renderedEnemies = [...renderedEnemies].join(",");
    canvas.dataset.castingEnemies = [...castingEnemies].join(",");
    for (const model of models.values()) model.endFrame();
    canvas.dataset.modelInstances = String([...models.values()].reduce((count, model) => count + model.instanceCount(), 0));
    // Command feedback belongs above the native models sharing this context.
    renderer.resetState();
    renderer.autoClear = false;
    renderer.render(targetingScene, camera);
    renderer.autoClear = true;
  };
  return Object.assign(render, { resetView, setView, rotateView, zoomView, pointAt, preloadMatch, retryModels, retryNativeModels,
    modelSource(asset: ModelId) { return models.get(asset)?.source; },
    minimapTerrain(): HTMLCanvasElement | undefined {
      return "minimapCanvas" in surface ? surface.minimapCanvas : undefined;
    },
    viewFootprint(): Point[] {
      const frustum = new THREE.Frustum().setFromProjectionMatrix(
        new THREE.Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
      let polygon = [[map.bounds.minX, map.bounds.minY], [map.bounds.maxX, map.bounds.minY],
        [map.bounds.maxX, map.bounds.maxY], [map.bounds.minX, map.bounds.maxY]]
        .map(([x, y]) => new THREE.Vector3(toWorld(x), 0, toWorld(y)));
      // At shallow pitch the top camera rays can point above the horizon.
      // Clip finite map ground against the frustum instead of dropping corners.
      for (const plane of frustum.planes) {
        const clipped: THREE.Vector3[] = [];
        for (let index = 0; index < polygon.length; index++) {
          const start = polygon[index], end = polygon[(index + 1) % polygon.length];
          const from = plane.distanceToPoint(start), to = plane.distanceToPoint(end);
          if (from >= 0) clipped.push(start);
          if ((from >= 0) !== (to >= 0)) clipped.push(start.clone().lerp(end, from / (from - to)));
        }
        polygon = clipped;
      }
      return polygon.map(point => ({ x: point.x / scale, y: point.z / scale }));
    },
    unitAt(point: { x: number; y: number }, allowedIds?: readonly number[]) {
      let nearest: number | undefined;
      let distance = Infinity;
      for (const [id, box] of unitHitBoxes) {
        if (allowedIds && !allowedIds.includes(id)) continue;
        if (point.x < box.left - 4 || point.x > box.right + 4 || point.y < box.top - 4 || point.y > box.bottom + 4) continue;
        const next = Math.hypot(point.x - (box.left + box.right) / 2, point.y - (box.top + box.bottom) / 2);
        if (next < distance) { nearest = id; distance = next; }
      }
      return nearest;
    },
    dispose() {
      disposed = true;
      nativeGeneration++;
      canvas.removeEventListener("webglcontextlost", onContextLost);
      canvas.removeEventListener("webglcontextrestored", onContextRestored);
      for (const model of models.values()) model.dispose();
      models.clear();
      histories.clear();
      sources.clear();
      requests.clear();
      lightning.dispose();
      if ("dispose" in surface) surface.dispose();
      const geometries = new Set<THREE.BufferGeometry>();
      const materials = new Set<THREE.Material>();
      const textures = new Set<THREE.Texture>();
      for (const surface of [scene, targetingScene]) surface.traverse(object => {
        if (!(object instanceof THREE.Mesh || object instanceof THREE.Line)) return;
        if (object instanceof THREE.InstancedMesh) object.dispose();
        geometries.add(object.geometry);
        for (const material of Array.isArray(object.material) ? object.material : [object.material]) {
          materials.add(material);
          for (const value of Object.values(material)) if (value instanceof THREE.Texture) textures.add(value);
        }
      });
      for (const geometry of geometries) geometry.dispose();
      for (const material of materials) material.dispose();
      for (const texture of textures) texture.dispose();
      for (const display of fingerDisplays.values()) display.remove();
      for (const display of walrusCaptions.values()) display.remove();
      renderer.dispose();
    },
    groundItemAt(point: { x: number; y: number }) {
      let nearest: number | undefined;
      let distance = Infinity;
      for (const [id, box] of groundHitBoxes) {
        if (point.x < box.left - 4 || point.x > box.right + 4 || point.y < box.top - 4 || point.y > box.bottom + 4) continue;
        const next = Math.hypot(point.x - (box.left + box.right) / 2, point.y - (box.top + box.bottom) / 2);
        if (next < distance) { nearest = id; distance = next; }
      }
      return nearest;
    },
    setOrbit(active: boolean) { orbit = active; canvas.dataset.orbit = String(active); },
    showTargetPreview(value?: M2TargetPreview) {
      targetPreview = value;
      canvas.dataset.targetShape = value?.shape?.type ?? "";
      canvas.dataset.targetCastRange = String(value?.castRange?.radius ?? "");
      canvas.dataset.targetEligible = value?.eligibleIds?.join(",") ?? "";
      canvas.dataset.targetUnit = String(value?.targetId ?? "");
      canvas.dataset.targetValid = value ? String(value.valid) : "";
    },
    showAttackRange(point: Point | undefined, range: number) {
      rangeRing.visible = !!point && range > 0;
      if (point && range > 0) {
        rangeRing.position.set(toWorld(point.x), .12, toWorld(point.y));
        rangeRing.scale.setScalar(toWorld(range));
      }
      const value = String(range);
      if (canvas.dataset.attackRange !== value) canvas.dataset.attackRange = value;
    },
    focusAt(point: Point) { focus.set(toWorld(point.x), 0, toWorld(point.y)); project(); },
    screenAt(point: Point, height = 1) {
      projectedPoint.set(toWorld(point.x), height, toWorld(point.y)).applyMatrix4(screenProjection);
      return { x: (projectedPoint.x + 1) * size.x / 2, y: (1 - projectedPoint.y) * size.y / 2 };
    }
  });
}
