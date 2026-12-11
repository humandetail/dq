import * as THREE from "three";
import type { Match } from "./game/m2/match.ts";
import definitions from "./assets/m2/lightning/index.json" with { type: "json" };
import fireArt from "./assets/m2/lightning/2b64d1829218c640a851.png";
import iceArt from "./assets/m2/lightning/671549a9993e188ab63c.png";
import soulArt from "./assets/m2/lightning/093ea5f7841eaab6badb.png";
import { readAsset } from "./m2-loading.ts";

export async function createM2Lightning(scene: THREE.Scene) {
  const materials = await Promise.all([fireArt, iceArt, soulArt, soulArt, iceArt].map(async (url, index) => {
    const bitmap = await createImageBitmap(new Blob([await readAsset(url, index===2 ? "吸魂链接" : "炙烤闪电")], { type: "image/png" }));
    const canvas = document.createElement("canvas");
    canvas.width = bitmap.width; canvas.height = bitmap.height;
    const context = canvas.getContext("2d")!;
    context.drawImage(bitmap, 0, 0); bitmap.close();
    const pixels = context.getImageData(0, 0, canvas.width, canvas.height);
    const texture = new THREE.DataTexture(pixels.data, pixels.width, pixels.height);
    texture.wrapS = THREE.RepeatWrapping;
    texture.magFilter = texture.minFilter = THREE.LinearFilter;
    texture.needsUpdate = true;
    const source = [definitions.AFOD, definitions.CHIM, definitions.HUISE, definitions.DRAL, definitions.CLPB][index];
    return new THREE.MeshBasicMaterial({ map: texture,
      color: new THREE.Color(source.R / 255, source.G / 255, source.B / 255),
      opacity: source.A / 255, transparent: true, blending: THREE.AdditiveBlending,
      side: THREE.DoubleSide, depthWrite: false });
  }));
  const rays = new Map<number, THREE.Mesh<THREE.BufferGeometry, THREE.MeshBasicMaterial>>();
  const start = new THREE.Vector3(), end = new THREE.Vector3(), direction = new THREE.Vector3();
  const view = new THREE.Vector3(), side = new THREE.Vector3(), center = new THREE.Vector3();
  return {
    draw(camera: THREE.Camera, state: Match | undefined) {
      const active = new Set<number>();
      const beams = (state?.structures ?? []).flatMap(tower => {
        if (!tower.sunRay) return [];
        const dx = Math.cos(tower.sunRay.angle), dy = Math.sin(tower.sunRay.angle);
        const ice = tower.sunRay.templateId === "G089";
        return [{ id: tower.id, material: ice ? 1 : 0, source: ice ? definitions.CHIM : definitions.AFOD,
          from: { x: (tower.x + dx * 60) / 100, y: 2, z: (tower.y + dy * 60) / 100 },
          to: { x: (tower.x + dx * 1440) / 100, y: 0, z: (tower.y + dy * 1440) / 100 }, length: 1380, copies: 4 }];
      });
      for (const soul of state?.enemies ?? []) if (soul.hookSoul?.linked) {
        const target = state!.enemies.find(enemy => enemy.id === soul.hookSoul!.targetId && enemy.hp > 0);
        if (target) beams.push({ id: -soul.id - 1, material: 2, source: definitions.HUISE,
          from: { x: soul.x / 100, y: .8, z: soul.y / 100 }, to: { x: target.x / 100, y: .8, z: target.y / 100 },
          length: Math.max(1, Math.hypot(target.x - soul.x, target.y - soul.y)), copies: 1 });
      }
      for (const queued of state?.queue.pending ?? []) {
        const event=queued.payload;
        if (event.type!=="abyss-drain") continue;
        const caster=state!.enemies.find(unit=>unit.id===event.enemyId);
        const target=state!.enemies.find(unit=>unit.id===event.targetId);
        if (!caster || !target) continue;
        beams.push({id:-1_000_000_000-caster.id,material:3,source:definitions.DRAL,
          from:{x:caster.x/100,y:4.5,z:caster.y/100},to:{x:target.x/100,y:1,z:target.y/100},
          length:Math.max(1,Math.hypot(target.x-caster.x,target.y-caster.y)),copies:1});
      }
      for (const [index,effect] of (state?.battleAnimations ?? []).entries()) {
        if (!effect.target || !["lina-laguna","lina-laguna-skin","shaman-fork-skin"].includes(effect.unitId) ||
            state!.queue.nowUs<effect.atUs || state!.queue.nowUs>=effect.atUs+effect.durationUs!) continue;
        const skin=effect.unitId!=="lina-laguna";
        beams.push({id:-2_000_000_000-index,material:skin?0:4,source:skin?definitions.AFOD:definitions.CLPB,
          from:{x:effect.x/100,y:1,z:effect.y/100},to:{x:effect.target.x/100,y:1,z:effect.target.y/100},
          length:Math.max(1,Math.hypot(effect.target.x-effect.x,effect.target.y-effect.y)),copies:1});
      }
      for (const beam of beams) {
        active.add(beam.id);
        const source = beam.source;
        const segments = Math.ceil(beam.length / source.AvgSegLen);
        let mesh = rays.get(beam.id);
        if (mesh && mesh.geometry.getAttribute("position").count !== (segments + 1) * 2) {
          scene.remove(mesh); mesh.geometry.dispose(); rays.delete(beam.id); mesh = undefined;
        }
        if (!mesh) {
          const geometry = new THREE.BufferGeometry();
          geometry.setAttribute("position", new THREE.BufferAttribute(new Float32Array((segments + 1) * 6), 3).setUsage(THREE.DynamicDrawUsage));
          geometry.setAttribute("uv", new THREE.BufferAttribute(new Float32Array((segments + 1) * 4), 2).setUsage(THREE.DynamicDrawUsage));
          const indices: number[] = [];
          // The Phoenix channel creates four coincident instances; soul drain creates one.
          for (let ray = 0; ray < beam.copies; ray++) for (let segment = 0; segment < segments; segment++) {
            const vertex = segment * 2;
            indices.push(vertex, vertex + 1, vertex + 2, vertex + 2, vertex + 1, vertex + 3);
          }
          geometry.setIndex(indices);
          mesh = new THREE.Mesh(geometry, materials[beam.material]);
          mesh.name = beam.material===3 ? `abyss-drain:${beam.id}` : beam.material===2 ? `hook-soul:${beam.id}` : `phoenix-ray:${beam.id}`;
          mesh.frustumCulled = false;
          scene.add(mesh); rays.set(beam.id, mesh);
        }
        start.set(beam.from.x, beam.from.y, beam.from.z);
        end.set(beam.to.x, beam.to.y, beam.to.z);
        direction.subVectors(end, start).normalize();
        view.subVectors(camera.position, start);
        side.crossVectors(direction, view).normalize();
        const positions = mesh.geometry.getAttribute("position"), uvs = mesh.geometry.getAttribute("uv");
        const time = state!.queue.nowUs / 1_000_000;
        for (let segment = 0; segment <= segments; segment++) {
          const fraction = segment / segments;
          // Warcraft's engine owns its lightning noise and texture clock. Use
          // deterministic game-time motion here so pause and restore agree.
          const noise = segment === 0 || segment === segments ? 0 :
            Math.sin(segment * 12.9898 + beam.id + time * 10) * source.NoiseScale * source.AvgSegLen / 100;
          center.lerpVectors(start, end, fraction).addScaledVector(side, noise);
          for (let edge = 0; edge < 2; edge++) {
            const width = (edge ? 1 : -1) * source.Width / 200;
            positions.setXYZ(segment * 2 + edge, center.x + side.x * width, center.y + side.y * width, center.z + side.z * width);
            uvs.setXY(segment * 2 + edge, fraction * beam.length / source.AvgSegLen * source.TexCoordScale - time * .5, edge);
          }
        }
        positions.needsUpdate = uvs.needsUpdate = true;
      }
      for (const [id, mesh] of rays) if (!active.has(id)) {
        scene.remove(mesh); mesh.geometry.dispose(); rays.delete(id);
      }
    },
    dispose() {
      for (const mesh of rays.values()) { scene.remove(mesh); mesh.geometry.dispose(); }
      rays.clear();
      for (const material of materials) { material.map!.dispose(); material.dispose(); }
    },
  };
}
