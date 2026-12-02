import { Matrix4, Vector3 } from "three";
import { model as mdx, type ModelRenderer } from "war3-model";

type Child = { key: string; path: string; bornMs: number; untilMs: number; matrix: Matrix4; velocity: Vector3; gravity: Vector3 };
type Instance = { used: number; timeMs: number; sequence: number; serial: number; emission: number[]; attachments: Map<number, Child>; particles: Child[] };
type Native = {
  rendererData: { nodes: { matrix: Float32Array }[] };
  interp: { animVectorVal(value: unknown, fallback: number): number };
};

// PREM emits complete child models; PRE2 is already handled by war3-model.
// This bridge only tracks the child lifetimes and source node transforms.
export function createModelDependencies(renderer: ModelRenderer, model: mdx.Model, paths: ReadonlySet<string>) {
  const native = renderer as unknown as Native;
  const instances = new Map<string | number, Instance>();
  const matrix = new Matrix4(), pivot = new Matrix4();
  const origin = new Vector3();
  let frame = 0;

  return {
    beginFrame() { frame++; },
    endFrame() { for (const [key, instance] of instances) if (instance.used !== frame) instances.delete(key); },
    reset() { instances.clear(); },
    snapshot() { return { instances: [...instances.entries()], frame }; },
    restore(snapshot: { instances: [string | number, Instance][]; frame: number }) {
      instances.clear();
      for (const [id, value] of snapshot.instances) instances.set(id, value);
      frame = snapshot.frame;
    },
    sample(id: string | number, sequence: number, parent: Matrix4, deltaMs: number, timeMs: number, animationMs: number) {
      let instance = instances.get(id);
      if (instance && timeMs < instance.timeMs) instance = undefined;
      const initial = !instance;
      if (!instance) {
        instance = { used: frame, timeMs, sequence, serial: 0, emission: model.ParticleEmitters.map(() => 0), attachments: new Map(), particles: [] };
        instances.set(id, instance);
      }
      instance.used = frame;
      instance.timeMs = timeMs;
      if (instance.sequence !== sequence) {
        instance.sequence = sequence;
      }
      for (const attachment of model.Attachments) {
        if (!attachment.Path || !paths.has(attachment.Path)) continue;
        if (native.interp.animVectorVal(attachment.Visibility, 1) <= 0) {
          instance.attachments.delete(attachment.ObjectId);
          continue;
        }
        const point = attachment.PivotPoint;
        matrix.copy(parent).multiply(pivot.fromArray(native.rendererData.nodes[attachment.ObjectId].matrix))
          .multiply(pivot.makeTranslation(point[0], point[1], point[2]));
        const existing = instance.attachments.get(attachment.ObjectId);
        if (existing) existing.matrix.copy(matrix);
        else instance.attachments.set(attachment.ObjectId, { key: `attachment:${attachment.ObjectId}:${instance.serial++}`,
          path: attachment.Path, bornMs: initial ? timeMs - animationMs : timeMs, untilMs: Infinity,
          matrix: matrix.clone(), velocity: new Vector3(), gravity: new Vector3() });
      }
      instance.particles = instance.particles.filter(particle => particle.untilMs > timeMs);
      for (const [index, emitter] of model.ParticleEmitters.entries()) {
        if (!paths.has(emitter.Path) || native.interp.animVectorVal(emitter.Visibility, 1) <= 0) continue;
        instance.emission[index] += native.interp.animVectorVal(emitter.EmissionRate, 0) * deltaMs;
        while (instance.emission[index] >= 1000) {
          instance.emission[index] -= 1000;
          const lifespan = native.interp.animVectorVal(emitter.LifeSpan, 0) * 1000;
          const speed = native.interp.animVectorVal(emitter.InitVelocity, 0);
          const latitude = Math.random() * native.interp.animVectorVal(emitter.Latitude, 0);
          const longitude = (Math.random() * 2 - 1) * native.interp.animVectorVal(emitter.Longitude, 0);
          const point = emitter.PivotPoint;
          matrix.copy(parent).multiply(pivot.fromArray(native.rendererData.nodes[emitter.ObjectId].matrix));
          origin.set(0, 0, 0).applyMatrix4(matrix);
          const velocity = new Vector3(Math.cos(longitude) * Math.sin(latitude) * speed,
            Math.sin(longitude) * Math.sin(latitude) * speed, Math.cos(latitude) * speed).applyMatrix4(matrix).sub(origin);
          const gravity = new Vector3(0, 0, -native.interp.animVectorVal(emitter.Gravity, 0)).applyMatrix4(parent)
            .sub(origin.set(0, 0, 0).applyMatrix4(parent));
          matrix.multiply(pivot.makeTranslation(point[0], point[1], point[2]));
          instance.particles.push({ key: `particle:${emitter.ObjectId}:${instance.serial++}`, path: emitter.Path,
            bornMs: timeMs, untilMs: timeMs + lifespan, matrix: matrix.clone(), velocity, gravity });
        }
      }
    },
    children(id: string | number, timeMs: number) {
      const instance = instances.get(id);
      if (!instance) return [];
      return [...instance.attachments.values(), ...instance.particles].filter(child => child.untilMs > timeMs).map(child => {
        const age = Math.max(0, timeMs - child.bornMs), seconds = age / 1000;
        const transform = child.matrix.clone();
        transform.elements[12] += child.velocity.x * seconds + .5 * child.gravity.x * seconds ** 2;
        transform.elements[13] += child.velocity.y * seconds + .5 * child.gravity.y * seconds ** 2;
        transform.elements[14] += child.velocity.z * seconds + .5 * child.gravity.z * seconds ** 2;
        return { key: `${id}/${child.key}`, path: child.path, age, transform };
      });
    },
  };
}
