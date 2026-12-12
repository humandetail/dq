import * as THREE from "three";
import unitVisuals from "./assets/m2/unit-visuals.json" with { type: "json" };
import shadowArt from "./assets/original-map/terrain/shadow.png";
import flyerArt from "./assets/original-map/terrain/shadowflyer.png";
import { readAsset } from "./m2-loading.ts";

type Shadow = { type: "Shadow" | "ShadowFlyer"; width: number; height: number; x: number; y: number };
type Unit = { unitId: string; x: number; y: number; shop?: boolean };
const shopShadow: Shadow = { type: "Shadow", width: 210, height: 165, x: 105, y: 82.5 };
const merchantShadow: Shadow = { type: "Shadow", width: 92, height: 76, x: 46, y: 38 };

export async function createM2Shadows(scene: THREE.Scene) {
  const geometry = new THREE.PlaneGeometry(1, 1);
  geometry.rotateX(-Math.PI / 2);
  const groups = await Promise.all(([shadowArt, flyerArt]).map(async (url, index) => {
    const bitmap = await createImageBitmap(new Blob([await readAsset(url, "单位阴影")], { type: "image/png" }));
    const canvas = document.createElement("canvas");
    canvas.width = bitmap.width;
    canvas.height = bitmap.height;
    const context = canvas.getContext("2d")!;
    context.drawImage(bitmap, 0, 0);
    bitmap.close();
    const pixels = context.getImageData(0, 0, canvas.width, canvas.height);
    const texture = new THREE.DataTexture(pixels.data, pixels.width, pixels.height);
    texture.magFilter = texture.minFilter = THREE.LinearFilter;
    texture.needsUpdate = true;
    const material = new THREE.MeshBasicMaterial({ map: texture, transparent: true, depthWrite: false });
    const mesh = new THREE.InstancedMesh(geometry, material, 32);
    mesh.name = index ? "source-flyer-shadows" : "source-unit-shadows";
    mesh.count = 0;
    mesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    mesh.frustumCulled = false;
    scene.add(mesh);
    return { type: index ? "ShadowFlyer" : "Shadow", mesh, capacity: 32, points: [] as (Unit & { shadow: Shadow })[] };
  }));
  const transform = new THREE.Object3D();
  return (units: readonly Unit[]) => {
    for (const group of groups) group.points.length = 0;
    for (const unit of units) {
      const shadow = (unitVisuals as Record<string, { shadow?: Shadow }>)[unit.unitId]?.shadow ??
        (unit.shop ? (unit.unitId === "w013" || unit.unitId === "w021" ? merchantShadow : shopShadow) : undefined);
      if (shadow) groups[shadow.type === "Shadow" ? 0 : 1].points.push({ ...unit, shadow });
    }
    for (const group of groups) {
      if (group.points.length > group.capacity) {
        const previous = group.mesh;
        group.capacity = 2 ** Math.ceil(Math.log2(group.points.length));
        group.mesh = new THREE.InstancedMesh(geometry, previous.material, group.capacity);
        group.mesh.name = previous.name;
        group.mesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
        group.mesh.frustumCulled = false;
        scene.remove(previous);
        previous.dispose();
        scene.add(group.mesh);
      }
      for (const [index, { x, y, shadow }] of group.points.entries()) {
        // Object-editor shadow dimensions and offsets are world units,
        // independent of the visual model's height normalization.
        transform.position.set((x - shadow.x + shadow.width / 2) / 100, .006,
          (y - shadow.y + shadow.height / 2) / 100);
        transform.scale.set(shadow.width / 100, 1, shadow.height / 100);
        transform.updateMatrix();
        group.mesh.setMatrixAt(index, transform.matrix);
      }
      group.mesh.count = group.points.length;
      group.mesh.instanceMatrix.needsUpdate = true;
    }
  };
}
