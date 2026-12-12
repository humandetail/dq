import * as THREE from "three";
import { ModelRenderer, model as mdx } from "war3-model";
import { gridSize, map, pathing, roadEdges, roadWidth, terrain, type Point, type Rect } from "./game/m2/map.ts";
import { loadM2ModelSource, type ModelId } from "./m2-models.ts";
import { readAsset } from "./m2-loading.ts";
import { createModelPlayback } from "./m2-model-playback.ts";
import { disposeM2Renderer } from "./m2-model-dispose.ts";
import { installM2ModelLighting, sampleM2Lighting } from "./m2-lighting.ts";
import bindings from "./assets/m2/bindings.json" with { type: "json" };
import grassAtlas from "./assets/original-map/terrain/grass.png";
import rockAtlas from "./assets/original-map/terrain/rock.png";
import marbleAtlas from "./assets/original-map/terrain/marble.png";

const world = (value: number) => value / 100;

type Placement = Point & { elevation: number; angle: number; scale: number | number[] };

async function terrainImage(url: string, label: string) {
  const image = new Image();
  const objectUrl = URL.createObjectURL(new Blob([await readAsset(url, label)], { type: "image/png" }));
  try {
    image.src = objectUrl;
    await image.decode();
    return image;
  } finally {
    URL.revokeObjectURL(objectUrl);
  }
}

async function addDoodads(scene: THREE.Scene, id: "terrain-tree" | "terrain-plant", placements: Placement[]) {
  const { model, textures, entry } = await loadM2ModelSource(id);
  const maps = new Map(textures.map(([name, image]) => {
    const texture = new THREE.DataTexture(image.data, image.width, image.height);
    texture.colorSpace = THREE.SRGBColorSpace;
    texture.generateMipmaps = true;
    texture.minFilter = THREE.LinearMipmapLinearFilter;
    texture.magFilter = THREE.LinearFilter;
    texture.needsUpdate = true;
    return [name, texture] as const;
  }));

  const transform = new THREE.Object3D();
  for (const part of model.Geosets) {
    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute("position", new THREE.BufferAttribute(part.Vertices, 3));
    geometry.setAttribute("normal", new THREE.BufferAttribute(part.Normals, 3));
    geometry.setAttribute("uv", new THREE.BufferAttribute(part.TVertices[0], 2));
    geometry.setIndex(new THREE.BufferAttribute(part.Faces, 1));
    geometry.rotateX(-Math.PI / 2);

    // Neither source model has animated nodes, geosets or texture tracks.
    // Keep instancing, including the tree's second blended edge layer.
    for (const layer of model.Materials[part.MaterialID].Layers) {
      const texture = maps.get(model.Textures[layer.TextureID as number].Image)!;
      const properties = {
        map: texture,
        alphaTest: layer.FilterMode === mdx.FilterMode.Transparent ? .75 : 0,
        transparent: layer.FilterMode === mdx.FilterMode.Blend,
        depthWrite: layer.FilterMode !== mdx.FilterMode.Blend && !(layer.Shading! & mdx.LayerShading.NoDepthSet),
        depthTest: !(layer.Shading! & mdx.LayerShading.NoDepthTest),
        side: layer.Shading! & mdx.LayerShading.TwoSided ? THREE.DoubleSide : THREE.FrontSide,
        opacity: layer.Alpha as number,
      };
      const material = layer.Shading! & mdx.LayerShading.Unshaded
        ? new THREE.MeshBasicMaterial(properties) : new THREE.MeshStandardMaterial({ ...properties, roughness: 1 });
      const instances = new THREE.InstancedMesh(geometry, material, placements.length);
      for (const [index, point] of placements.entries()) {
        transform.position.set(world(point.x), point.elevation, world(point.y));
        transform.rotation.y = point.angle;
        if (typeof point.scale === "number") transform.scale.setScalar(point.scale * entry.scale!);
        else transform.scale.set(world(point.scale[0]), world(point.scale[2]), world(point.scale[1]));
        transform.updateMatrix();
        instances.setMatrixAt(index, transform.matrix);
      }
      scene.add(instances);
    }
  }
}

async function addOriginalTerrain(scene: THREE.Scene, source: NonNullable<typeof terrain>, gl: WebGLRenderingContext | WebGL2RenderingContext) {
  const { columns, rows } = source;
  const samples = atob(source.ground);
  const variations = atob(source.groundVariation);
  const placements = (id: string) => source.doodads.filter(doodad => doodad.id === id).map(doodad => ({
    x: doodad.position[0], y: doodad.position[1], elevation: world(doodad.position[2]),
    angle: doodad.angleRadians, scale: doodad.scale,
  }));
  const trees = placements("D005"), plants = placements("D002");
  const leaves = placements("D006"), lights = placements("D007");
  // Fetch independent terrain art together; do not serialize foliage behind the ground atlas.
  const scenery = Promise.all([
    addDoodads(scene, "terrain-tree", trees), addDoodads(scene, "terrain-plant", plants),
  ]);
  const [atlases, , effects] = await Promise.all([
    Promise.all([terrainImage(grassAtlas, "草地贴图"), terrainImage(rockAtlas, "岩石贴图"), terrainImage(marbleAtlas, "石板贴图")]),
    scenery,
    Promise.all((["terrain-leaves", "terrain-glow"] as const).map(async (id, group) => {
      const { model, textures, entry, bounds } = await loadM2ModelSource(bindings[id].asset as ModelId);
      const renderer = new ModelRenderer(model);
      const lighting = installM2ModelLighting(renderer, gl);
      renderer.initGL(gl);
      for (const [name, pixels] of textures) renderer.setTextureImageData(name, [pixels]);
      const sequence = model.Sequences.findIndex(sequence => sequence.Name.trim() === entry.loop);
      return { renderer, model, textures, bounds, sequence, lighting, points: group === 0 ? leaves : lights,
        playback: createModelPlayback(renderer, model) };
    })),
  ]);
  // The main view samples the original atlases directly. The small canvas is
  // only the minimap; it no longer limits ground detail or allocates a giant
  // stitched texture to preserve the 64/128 px source tiles.
  const pixelsPerTile = 4;
  const width = (columns - 1) * pixelsPerTile, height = (rows - 1) * pixelsPerTile;
  const ground = document.createElement("canvas");
  ground.width = width;
  ground.height = height;
  const paint = ground.getContext("2d")!;
  // Share canopy shading at tile corners so masked road and grass layers meet seamlessly.
  const shade = new Float32Array(columns * rows).fill(1);
  for (const tree of trees) {
    const cx = (tree.x - map.bounds.minX) / 128;
    const cy = (tree.y - map.bounds.minY) / 128;
    const radius = tree.scale[0] * 1.35;
    for (let y = Math.max(0, Math.ceil(cy - radius)); y <= Math.min(rows - 1, cy + radius); y++) {
      for (let x = Math.max(0, Math.ceil(cx - radius)); x <= Math.min(columns - 1, cx + radius); x++) {
        const falloff = Math.max(0, 1 - ((x - cx) ** 2 + (y - cy) ** 2) / radius ** 2);
        const index = y * columns + x;
        shade[index] = Math.min(shade[index], 1 - .42 * falloff ** 2);
      }
    }
  }
  const groundLayers = atlases.map(() => [false, true].map(overlay => ({
    overlay, colors: [] as number[], positions: [] as number[], uvs: [] as number[], indices: [] as number[],
  })));
  for (let y = 0; y < rows - 1; y++) for (let x = 0; x < columns - 1; x++) {
    const corner = y * columns + x;
    const corners = [corner + columns + 1, corner + columns, corner + 1, corner];
    const masks = [0, 0, 0];
    corners.forEach((index, bit) => { masks[samples.charCodeAt(index)] |= 1 << bit; });
    const base = masks.findIndex(mask => mask !== 0);
    for (let material = base; material < masks.length; material++) {
      if (!masks[material]) continue;
      const atlas = atlases[material];
      const variation = variations.charCodeAt(corner);
      const extended = atlas.naturalWidth === atlas.naturalHeight * 2;
      const tile = material !== base ? masks[material] : extended && variation < 16 ? 16 + variation :
        (extended ? variation === 16 : variation !== 0) ? 15 : 0;
      const size = atlas.naturalHeight / 4;
      const column = (tile & 3) + (tile >= 16 ? 4 : 0);
      paint.drawImage(atlas, column * size, ((tile >> 2) & 3) * size, size, size,
        x * pixelsPerTile, y * pixelsPerTile, pixelsPerTile, pixelsPerTile);
      const layer = groundLayers[material][material === base ? 0 : 1];
      const vertex = layer.positions.length / 3;
      for (const index of [corner, corner + columns, corner + columns + 1, corner + 1]) {
        const light = shade[index];
        layer.colors.push(light, light, light);
      }
      const left = world(map.bounds.minX + x * 128), right = left + world(128);
      const bottom = world(map.bounds.minY + y * 128), top = bottom + world(128);
      layer.positions.push(left, -.012, bottom, left, -.012, top, right, -.012, top, right, -.012, bottom);
      // The GPU atlas has a half-tile border around every original tile so
      // mipmaps can smooth distant ground without mixing adjacent masks.
      const u0 = (column * size * 2 + size / 2 + .5) / (atlas.naturalWidth * 2);
      const u1 = u0 + (size - 1) / (atlas.naturalWidth * 2);
      const v0 = 1 - (((tile >> 2) & 3) * size * 2 + size / 2 + .5) / (atlas.naturalHeight * 2);
      const v1 = v0 - (size - 1) / (atlas.naturalHeight * 2);
      layer.uvs.push(u0, v0, u0, v1, u1, v1, u1, v0);
      layer.indices.push(vertex, vertex + 1, vertex + 2, vertex, vertex + 2, vertex + 3);
    }
  }
  for (const [index, layers] of groundLayers.entries()) {
    const atlas = atlases[index];
    const tileSize = atlas.naturalHeight / 4, border = tileSize / 2;
    const padded = document.createElement("canvas");
    padded.width = atlas.naturalWidth * 2;
    padded.height = atlas.naturalHeight * 2;
    const pad = padded.getContext("2d")!;
    pad.imageSmoothingEnabled = false;
    // Replicate edge texels, including alpha, without stretching tile content.
    const bands = [{ offset: 0, length: 1, target: 0, size: border },
      { offset: 0, length: tileSize, target: border, size: tileSize },
      { offset: tileSize - 1, length: 1, target: border + tileSize, size: border }];
    for (let row = 0; row < 4; row++) for (let column = 0; column < atlas.naturalWidth / tileSize; column++) {
      for (const horizontal of bands) for (const vertical of bands) pad.drawImage(atlas,
        column * tileSize + horizontal.offset, row * tileSize + vertical.offset, horizontal.length, vertical.length,
        column * tileSize * 2 + horizontal.target, row * tileSize * 2 + vertical.target, horizontal.size, vertical.size);
    }
    const texture = new THREE.CanvasTexture(padded);
    texture.colorSpace = THREE.SRGBColorSpace;
    texture.userData.sourceSize = [atlas.naturalWidth, atlas.naturalHeight];
    texture.anisotropy = 4;
    for (const layer of layers) {
      if (!layer.positions.length) continue;
      const geometry = new THREE.BufferGeometry();
      geometry.setAttribute("position", new THREE.Float32BufferAttribute(layer.positions, 3));
      geometry.setAttribute("uv", new THREE.Float32BufferAttribute(layer.uvs, 2));
      geometry.setAttribute("color", new THREE.Float32BufferAttribute(layer.colors, 3));
      geometry.setIndex(layer.indices);
      geometry.computeVertexNormals();
      const material = new THREE.MeshStandardMaterial({ map: texture, roughness: 1, vertexColors: true,
        transparent: layer.overlay, depthWrite: !layer.overlay,
        polygonOffset: layer.overlay, polygonOffsetFactor: -index, polygonOffsetUnits: -index });
      const mesh = new THREE.Mesh(geometry, material);
      mesh.name = `source-ground-${index}-${layer.overlay ? "transition" : "base"}`;
      mesh.renderOrder = index;
      scene.add(mesh);
    }
  }

  const overlay = document.createElement("canvas");
  overlay.width = overlay.height = 384;
  const overlayPaint = overlay.getContext("2d")!;
  const pixelsPerUnit = overlay.width / (map.bounds.maxX - map.bounds.minX);
  const allowed = new Path2D();
  allowed.rect(0, 0, overlay.width, overlay.height);
  for (const area of pathing!.build) {
    allowed.rect((area.minX - map.bounds.minX) * pixelsPerUnit, (area.minY - map.bounds.minY) * pixelsPerUnit,
      (area.maxX - area.minX) * pixelsPerUnit, (area.maxY - area.minY) * pixelsPerUnit);
  }
  overlayPaint.fillStyle = "rgba(161, 208, 107, .24)";
  overlayPaint.fill(allowed, "evenodd");
  const overlayTexture = new THREE.CanvasTexture(overlay);
  overlayTexture.colorSpace = THREE.SRGBColorSpace;
  overlayTexture.magFilter = overlayTexture.minFilter = THREE.NearestFilter;
  const overlayGeometry = new THREE.PlaneGeometry(world(map.bounds.maxX - map.bounds.minX),
    world(map.bounds.maxY - map.bounds.minY));
  overlayGeometry.rotateX(-Math.PI / 2);
  const buildOverlay = new THREE.Mesh(overlayGeometry,
    new THREE.MeshBasicMaterial({ map: overlayTexture, transparent: true, depthWrite: false }));
  buildOverlay.name = "source-build-overlay";
  buildOverlay.position.set(world((map.bounds.minX + map.bounds.maxX) / 2), .002,
    world((map.bounds.minY + map.bounds.maxY) / 2));
  buildOverlay.visible = false;
  buildOverlay.renderOrder = 3;
  scene.add(buildOverlay);

  // The command map starts at maxY, whereas the source atlas starts at minY.
  const minimapCanvas = document.createElement("canvas");
  minimapCanvas.width = minimapCanvas.height = 384;
  const minimapPaint = minimapCanvas.getContext("2d")!;
  minimapPaint.translate(0, 384);
  minimapPaint.scale(1, -1);
  minimapPaint.drawImage(ground, 0, 0, 384, 384);

  const nativeUp = new THREE.Matrix4().makeRotationX(-Math.PI / 2);
  const transform = new THREE.Matrix4();
  const inverse = new THREE.Matrix4();
  const view = new THREE.Matrix4();
  const normal = new THREE.Matrix3();
  const frustum = new THREE.Frustum();
  const viewProjection = new THREE.Matrix4();
  const boundsBox = new THREE.Box3();
  const modelScale = new THREE.Vector3();
  const position = new THREE.Vector3();
  const orientation = new THREE.Quaternion();
  const cameraPosition: [number, number, number] = [0, 0, 0];
  const cameraRotation: [number, number, number, number] = [0, 0, 0, 1];
  return { cellsX: columns - 1, cellsY: rows - 1, trees: trees.length, plants: plants.length, leaves: leaves.length, lights: lights.length,
    minimapCanvas,
    setBuildOverlay(visible: boolean) { buildOverlay.visible = visible; },
    restoreNativeModels() {
      // The old context owns the invalid handles. Recreate only GPU state,
      // retaining the parsed source and texture pixels already in this scene.
      for (const effect of effects) {
        const history = effect.playback.snapshot();
        effect.renderer = new ModelRenderer(effect.model);
        effect.lighting = installM2ModelLighting(effect.renderer, gl);
        effect.renderer.initGL(gl);
        for (const [name, pixels] of effect.textures) effect.renderer.setTextureImageData(name, [pixels]);
        effect.playback = createModelPlayback(effect.renderer, effect.model);
        effect.playback.restore(history);
      }
    },
    renderModels(camera: THREE.Camera, timeMs: number) {
      frustum.setFromProjectionMatrix(viewProjection.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
      for (const { points, renderer, model, bounds, sequence, playback, lighting } of effects) {
        playback.beginFrame();
        for (const [index, point] of points.entries()) {
          const scale = point.scale as number[];
          modelScale.set(world(scale[0]), world(scale[1]), world(scale[2]));
          transform.makeRotationY(point.angle).multiply(nativeUp).scale(modelScale)
            .setPosition(world(point.x), point.elevation, world(point.y));
          inverse.copy(transform).invert();
          position.copy(camera.position).applyMatrix4(inverse).toArray(cameraPosition);
          transform.decompose(position, orientation, modelScale);
          orientation.invert().multiply(camera.quaternion).toArray(cameraRotation);
          renderer.setCamera(cameraPosition, cameraRotation);
          playback.update(index, timeMs, sequence, timeMs, transform, model.Sequences[sequence].NonLooping);
          lighting(sampleM2Lighting(timeMs).terrain, normal.getNormalMatrix(transform).elements);
          view.multiplyMatrices(camera.matrixWorldInverse, transform);
          const hasHistory = model.ParticleEmitters.length || model.ParticleEmitters2.length || model.RibbonEmitters.length;
          boundsBox.min.fromArray(bounds.MinimumExtent);
          boundsBox.max.fromArray(bounds.MaximumExtent);
          if (hasHistory || frustum.intersectsBox(boundsBox.applyMatrix4(transform)))
            renderer.render(view.elements as never, camera.projectionMatrix.elements as never, {});
        }
        playback.endFrame();
      }
    },
    dispose() {
      for (const effect of effects) {
        effect.playback.reset();
        disposeM2Renderer(effect.renderer, gl);
      }
    },
  };
}

export async function addM2Terrain(scene: THREE.Scene, gl: WebGLRenderingContext | WebGL2RenderingContext) {
  if (terrain) return addOriginalTerrain(scene, terrain, gl);
  let state = 0x3a7e26;
  function random() {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return state / 2 ** 32;
  }

  function texture(base: string, accents: string[], stone = false) {
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = 256;
    const ctx = canvas.getContext("2d")!;
    ctx.fillStyle = base;
    ctx.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 5200; i++) {
      ctx.fillStyle = accents[Math.floor(random() * accents.length)];
      ctx.globalAlpha = .13 + random() * .38;
      ctx.fillRect(random() * 256, random() * 256, 1 + random() * 7, 1 + random() * 5);
    }
    if (stone) {
      ctx.globalAlpha = .26;
      ctx.strokeStyle = "#231c15";
      for (let y = 0; y < 256; y += 32) {
        for (let x = -32; x < 256; x += 56) ctx.strokeRect(x + (y % 64) / 2, y, 56, 32);
      }
    }
    const result = new THREE.CanvasTexture(canvas);
    result.colorSpace = THREE.SRGBColorSpace;
    result.wrapS = result.wrapT = THREE.RepeatWrapping;
    result.anisotropy = 4;
    return result;
  }

  const grass = texture("#46652b", ["#89994d", "#213b29", "#a5ab5e", "#3f5139"]);
  const clay = texture("#97805d", ["#c4a375", "#61573c", "#b39167", "#786647"]);
  const slate = texture("#597e34", ["#a6a075", "#454f35", "#827659"], true);
  const cliff = texture("#534738", ["#857364", "#38372a", "#637349"], true);
  const water = texture("#29494b", ["#526c59", "#31515a", "#415d5b"]);
  const surface = (image: THREE.Texture, u: number, v: number) => {
    const tiled = image.clone();
    tiled.repeat.set(Math.max(1, u), Math.max(1, v));
    return new THREE.MeshStandardMaterial({ map: tiled, roughness: 1 });
  };

  function slab(area: Rect, top: number, thickness: number, image: THREE.Texture) {
    const width = world(area.maxX - area.minX), depth = world(area.maxY - area.minY);
    const mesh = new THREE.Mesh(new THREE.BoxGeometry(width, thickness, depth), surface(image, width / 2, depth / 2));
    mesh.position.set(world((area.minX + area.maxX) / 2), top - thickness / 2, world((area.minY + area.maxY) / 2));
    scene.add(mesh);
  }

  slab({ minX: -1900, maxX: 1900, minY: -1800, maxY: 1800 }, -.65, .2, water);
  slab(map.bounds, -.036, .62, cliff);
  for (const obstacle of map.obstacles) slab(obstacle, .32, .35, cliff);

  const { minX, maxX, minY, maxY } = map.bounds;
  const cellsX = (maxX - minX) / gridSize, cellsY = (maxY - minY) / gridSize;
  const pixelsPerCell = 12;
  const pixelScale = pixelsPerCell / gridSize;
  const ground = document.createElement("canvas");
  ground.width = cellsX * pixelsPerCell;
  ground.height = cellsY * pixelsPerCell;
  const groundContext = ground.getContext("2d")!;
  const mask = document.createElement("canvas");
  mask.width = ground.width;
  mask.height = ground.height;
  const layer = mask.getContext("2d")!;
  const x = (value: number) => (value - minX) * pixelScale;
  const y = (value: number) => (value - minY) * pixelScale;
  function tile(context: CanvasRenderingContext2D, image: THREE.CanvasTexture) {
    const pattern = context.createPattern(image.image, "repeat")!;
    pattern.setTransform(new DOMMatrix().scale(200 * pixelScale / image.image.width));
    context.fillStyle = pattern;
    context.fillRect(0, 0, ground.width, ground.height);
  }
  function paint(image: THREE.CanvasTexture, draw: () => void) {
    layer.clearRect(0, 0, mask.width, mask.height);
    layer.save();
    layer.filter = "blur(1.5px)";
    draw();
    layer.filter = "none";
    layer.globalCompositeOperation = "source-in";
    tile(layer, image);
    layer.restore();
    groundContext.drawImage(mask, 0, 0);
  }
  tile(groundContext, grass);
  paint(slate, () => {
    for (const area of map.buildAreas)
      layer.fillRect(x(area.minX), y(area.minY), (area.maxX - area.minX) * pixelScale, (area.maxY - area.minY) * pixelScale);
  });
  paint(clay, () => {
    layer.lineWidth = roadWidth * pixelScale;
    layer.lineCap = "square";
    layer.beginPath();
    for (const [from, to] of roadEdges) {
      layer.moveTo(x(from.x), y(from.y));
      layer.lineTo(x(to.x), y(to.y));
    }
    layer.stroke();
  });
  const groundTexture = new THREE.CanvasTexture(ground);
  groundTexture.colorSpace = THREE.SRGBColorSpace;
  groundTexture.anisotropy = 4;
  const geometry = new THREE.PlaneGeometry(world(maxX - minX), world(maxY - minY), cellsX, cellsY);
  geometry.rotateX(-Math.PI / 2);
  const surfaceMesh = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({ map: groundTexture, roughness: 1 }));
  surfaceMesh.position.set(world((minX + maxX) / 2), -.012, world((minY + maxY) / 2));
  scene.add(surfaceMesh);

  const rock = new THREE.MeshStandardMaterial({ map: cliff, color: "#a99986", flatShading: true });
  const rockShape = new THREE.DodecahedronGeometry(.35, 0);
  const boundaryTrees = 26;
  const trees: Placement[] = [];
  const plants: Placement[] = [];
  const rocks = new THREE.InstancedMesh(rockShape, rock, boundaryTrees);
  const transform = new THREE.Object3D();
  function put(mesh: THREE.InstancedMesh, index: number) {
    transform.updateMatrix();
    mesh.setMatrixAt(index, transform.matrix);
  }
  for (const area of map.obstacles) {
    for (const fraction of [.22, .52, .8]) {
      const x = (area.minX + area.maxX) / 2 + (random() - .5) * 44;
      const y = area.minY + fraction * (area.maxY - area.minY);
      trees.push({ x, y, elevation: .32, angle: random() * Math.PI * 2, scale: 1.15 + random() * .25 });
      plants.push({ x, y, elevation: .33, angle: random() * Math.PI * 2, scale: 1.1 });
    }
  }
  for (let i = 0; i < boundaryTrees; i++) {
    const side = i % 2 ? -1 : 1;
    const x = side * (1340 + random() * 21);
    const y = minY + 75 + (maxY - minY - 150) * (Math.floor(i / 2) + random()) / (boundaryTrees / 2);
    trees.push({ x, y, elevation: -.012, angle: random() * Math.PI * 2, scale: .72 + random() * .28 });
    plants.push({ x: x - side * 9, y: y + 38, elevation: -.005, angle: random() * Math.PI * 2, scale: 1 });
    transform.position.set(world(x) + .16, .12, world(y) + .35);
    transform.scale.set(.5 + random(), .55, .5 + random());
    transform.rotation.y = random() * 6;
    put(rocks, i);
  }
  scene.add(rocks);

  const border = map.containment;
  const borderPoints: Point[] = [
    { x: border.minX, y: border.minY }, { x: border.maxX, y: border.minY },
    { x: border.maxX, y: border.maxY }, { x: border.minX, y: border.maxY },
  ];
  const stone = new THREE.MeshStandardMaterial({ color: "#b2a184", map: cliff });
  const post = new THREE.CylinderGeometry(.11, .17, .31, 6);
  const posts = new THREE.InstancedMesh(post, stone, borderPoints.length * 13);
  transform.rotation.y = 0;
  transform.scale.setScalar(1);
  for (let edge = 0; edge < borderPoints.length; edge++) {
    const a = borderPoints[edge], b = borderPoints[(edge + 1) % borderPoints.length];
    for (let i = 0; i < 13; i++) {
      transform.position.set(world(a.x + (b.x - a.x) * i / 13), .14, world(a.y + (b.y - a.y) * i / 13));
      put(posts, edge * 13 + i);
    }
  }
  scene.add(posts);

  const portalStone = new THREE.MeshStandardMaterial({ color: "#8c8171", map: cliff });
  const ember = new THREE.MeshStandardMaterial({ color: "#deba79", emissive: "#ae5d32", emissiveIntensity: .8 });
  for (const point of [map.entry, map.activityEntry]) {
    for (const x of [-.37, .37]) {
      const column = new THREE.Mesh(new THREE.BoxGeometry(.2, .62, .29), portalStone);
      column.position.set(world(point.x) + x, .32, world(point.y));
      scene.add(column);
      const flame = new THREE.Mesh(new THREE.OctahedronGeometry(.12), ember);
      flame.position.set(world(point.x) + x, .71, world(point.y));
      scene.add(flame);
    }
  }
  await Promise.all([addDoodads(scene, "terrain-tree", trees), addDoodads(scene, "terrain-plant", plants)]);
  const minimapCanvas = document.createElement("canvas");
  minimapCanvas.width = minimapCanvas.height = 384;
  const minimapPaint = minimapCanvas.getContext("2d")!;
  minimapPaint.translate(0, 384);
  minimapPaint.scale(1, -1);
  minimapPaint.drawImage(ground, 0, 0, 384, 384);
  return { cellsX, cellsY, trees: trees.length, plants: plants.length, minimapCanvas };
}
