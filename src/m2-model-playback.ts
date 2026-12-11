import { Matrix4, Vector3 } from "three";
import { model as mdx, type ModelRenderer } from "war3-model";

type Particle = { pos: Float32Array; speed: Float32Array; lifeSpan: number };
type ParticleHistory = { emission: number; squirtFrame: number; particles: Particle[] };
type RibbonHistory = { emission: number; creationTimes: number[]; vertices: Float32Array };
type ParticleEmitter = ParticleHistory & { props: mdx.ParticleEmitter2 & { LifeSpan: number } };
type RibbonEmitter = RibbonHistory & { props: mdx.RibbonEmitter & { LifeSpan: number; EmissionRate: number }; capacity: number; texCoords: Float32Array };
type RendererNode = { matrix: Float32Array };

// war3-model 4.0.1 exposes no instance-state API. Keep this version-specific
// bridge here: geometry, textures, shaders and emitter GPU buffers stay shared.
type RendererInternals = {
  rendererData: { globalSequencesFrames: number[]; nodes: RendererNode[]; rootNode: RendererNode; materialLayerTextureID: number[][] };
  updateNode(node: RendererNode): void;
  interp: { animVectorVal(value: unknown, fallback: number): number };
  particlesController: { emitters: ParticleEmitter[]; update(delta: number): void; particleStorage: Particle[] };
  ribbonsController: {
    emitters: RibbonEmitter[];
    update(delta: number): void;
    appendVertices(emitter: RibbonEmitter): void;
    resizeEmitterBuffers(emitter: RibbonEmitter, size: number): void;
    updateEmitterTexCoords(emitter: RibbonEmitter, now: number): void;
  };
};
type Instance = {
  timeMs: number; visualTimeMs: number; animationMs: number; sequence: number; lastUsed: number;
  globals: number[]; particles: ParticleHistory[]; ribbons: RibbonHistory[]; transform: Matrix4;
};

export function createModelPlayback(renderer: ModelRenderer, model: mdx.Model) {
  const native = renderer as unknown as RendererInternals;
  const particles = native.particlesController;
  const ribbons = native.ribbonsController;
  const emitterNodes = new Set([native.rendererData.rootNode]);
  for (const emitter of [...model.ParticleEmitters2, ...model.RibbonEmitters]) {
    let node: (typeof model.Nodes)[number] | undefined = model.Nodes[emitter.ObjectId];
    while (node) {
      emitterNodes.add(native.rendererData.nodes[node.ObjectId]);
      node = node.Parent == null ? undefined : model.Nodes[node.Parent];
    }
  }
  let emitterPoseOnly = false;
  const updateNode = native.updateNode.bind(native);
  if ((particles.emitters.length || ribbons.emitters.length) && !model.ParticleEmitters.length) native.updateNode = node => {
    if (!emitterPoseOnly || emitterNodes.has(node)) updateNode(node);
  };
  const animatedTextures = model.Materials.flatMap((material, materialIndex) =>
    material.Layers.flatMap((layer, layerIndex) => typeof layer.TextureID === "number" ? [] : [[materialIndex, layerIndex]]));
  const lifespanMs = Math.max(0, ...particles.emitters.map(emitter => emitter.props.LifeSpan * 1000),
    ...ribbons.emitters.map(emitter => emitter.props.LifeSpan * 1000),
    ...model.ParticleEmitters.map(emitter => (typeof emitter.LifeSpan === "number" ? emitter.LifeSpan :
      Math.max(0, ...emitter.LifeSpan.Keys.map(key => key.Vector[0]))) * 1000));
  const updateParticles = particles.update.bind(particles);
  const instances = new Map<string | number, Instance>();
  const relative = new Matrix4();
  const position = new Vector3();
  let frameNumber = 0;
  let deltaMs = 0;
  let simulationMs = 0;
  particles.update = () => updateParticles(deltaMs);
  // The upstream ribbon lifetime uses Date.now(). Rendering a paused match
  // would expire it, and 4x would still age at 1x. Use the same game clock as PRE2.
  ribbons.update = () => {
    for (const emitter of ribbons.emitters) {
      const expired = emitter.creationTimes.findIndex(time => time + emitter.props.LifeSpan * 1000 >= simulationMs);
      const remove = expired < 0 ? emitter.creationTimes.length : expired;
      if (remove) {
        emitter.creationTimes.splice(0, remove);
        emitter.vertices.copyWithin(0, remove * 6);
      }
      if (native.interp.animVectorVal(emitter.props.Visibility, 1) > 0) {
        emitter.emission += emitter.props.EmissionRate * deltaMs;
        while (emitter.emission >= 1000) {
          emitter.emission -= 1000;
          // A simulation step can emit several samples. Their births are spaced
          // by the source rate; stamping every sample at the step end extends
          // their lives and can exceed the native lifetime-sized GPU buffers.
          const bornAt = simulationMs - emitter.emission / emitter.props.EmissionRate;
          if (bornAt + emitter.props.LifeSpan * 1000 < simulationMs) continue;
          ribbons.resizeEmitterBuffers(emitter, emitter.creationTimes.length + 1);
          ribbons.appendVertices(emitter);
          emitter.creationTimes.push(bornAt);
        }
      }
      if (emitter.creationTimes.length) ribbons.updateEmitterTexCoords(emitter, simulationMs);
    }
  };

  function reset() {
    instances.clear();
    particles.particleStorage.length = 0;
    for (const emitter of particles.emitters) emitter.particles = [];
    for (const emitter of ribbons.emitters) emitter.creationTimes = [];
  }

  return {
    beginFrame() { frameNumber++; },
    endFrame() {
      for (const [id, instance] of instances) if (instance.lastUsed !== frameNumber) instances.delete(id);
      // Removed instances must not remain reachable via the shared controller.
      for (const emitter of particles.emitters) emitter.particles = [];
      for (const emitter of ribbons.emitters) emitter.creationTimes = [];
      particles.particleStorage.length = 0;
    },
    reset,
    snapshot() { return { instances: [...instances.entries()], frameNumber }; },
    restore(snapshot: { instances: [string | number, Instance][]; frameNumber: number }) {
      instances.clear();
      for (const [id, value] of snapshot.instances) instances.set(id, value);
      frameNumber = snapshot.frameNumber;
    },
    get instanceCount() { return instances.size; },
    update(id: string | number, timeMs: number, sequence: number, animationMs: number,
      transform: Matrix4, clamp: boolean, frozen = false,
      sample?: (deltaMs: number, timeMs: number, animationMs: number) => void, beforeUpdate?: () => void) {
      let instance = instances.get(id);
      if (!instance || timeMs < instance.timeMs) {
        const warmup = frozen ? 0 : Math.min(Math.max(0, animationMs), Math.max(0, timeMs), lifespanMs);
        instance = { timeMs: timeMs - warmup, visualTimeMs: timeMs - warmup,
          animationMs: animationMs - warmup, sequence, lastUsed: frameNumber,
          globals: model.GlobalSequences.map(period => period ? (timeMs - warmup) % period : 0),
          particles: particles.emitters.map(() => ({ emission: 0, squirtFrame: -1, particles: [] })),
          ribbons: ribbons.emitters.map(() => ({ emission: 0, creationTimes: [], vertices: new Float32Array() })),
          transform: transform.clone() };
        instances.set(id, instance);
      }
      instance.lastUsed = frameNumber;
      relative.copy(transform).invert().multiply(instance.transform);
      for (let index = 0; index < particles.emitters.length; index++) {
        const emitter = particles.emitters[index], history = instance.particles[index];
        Object.assign(emitter, history);
        if (!(emitter.props.Flags & mdx.ParticleEmitter2Flags.ModelSpace)) for (const particle of emitter.particles) {
          position.fromArray(particle.pos).applyMatrix4(relative).toArray(particle.pos);
          const e = relative.elements, [x, y, z] = particle.speed;
          particle.speed.set([e[0] * x + e[4] * y + e[8] * z, e[1] * x + e[5] * y + e[9] * z, e[2] * x + e[6] * y + e[10] * z]);
        }
      }
      for (let index = 0; index < ribbons.emitters.length; index++) {
        const emitter = ribbons.emitters[index], history = instance.ribbons[index];
        emitter.emission = history.emission;
        emitter.creationTimes = history.creationTimes;
        ribbons.resizeEmitterBuffers(emitter, history.creationTimes.length);
        if (history.vertices.length) emitter.vertices.set(history.vertices);
        for (let offset = 0; offset < history.vertices.length; offset += 3)
          position.fromArray(emitter.vertices, offset).applyMatrix4(relative).toArray(emitter.vertices, offset);
      }
      native.rendererData.globalSequencesFrames = instance.globals;
      const elapsed = frozen ? 0 : timeMs - instance.timeMs;
      // A hidden tab may jump many seconds. Older particles cannot survive
      // past their source lifespan; do not replay minutes of invisible frames.
      const simulated = Math.min(elapsed, Math.max(100, lifespanMs));
      const skipped = elapsed - simulated;
      if (skipped > 0) {
        // No old particle can survive this gap. Start at the final lifespan
        // window instead of advancing stale history by only that window.
        for (const emitter of particles.emitters) {
          emitter.particles = [];
          emitter.emission = 0;
          emitter.squirtFrame = -1;
        }
        for (const emitter of ribbons.emitters) {
          emitter.creationTimes = [];
          emitter.emission = 0;
        }
        for (let index = 0; index < instance.globals.length; index++) {
          const period = model.GlobalSequences[index];
          instance.globals[index] = period ? (instance.globals[index] + skipped) % period : 0;
        }
      }
      const needsHistory = particles.emitters.length || ribbons.emitters.length || model.ParticleEmitters.length || sample;
      const steps = needsHistory ? Math.max(1, Math.ceil(simulated / 32)) : 1;
      const [start, end] = model.Sequences[sequence].Interval;
      const duration = Math.max(1, end - start);
      const continued = instance.sequence === sequence && animationMs >= instance.animationMs;
      for (let step = 1; step <= steps; step++) {
        deltaMs = simulated / steps;
        simulationMs = instance.visualTimeMs + elapsed - simulated + step * deltaMs;
        const fraction = elapsed ? (skipped + step * deltaMs) / elapsed : 1;
        const age = continued ? instance.animationMs + (animationMs - instance.animationMs) * fraction :
          Math.max(0, animationMs - simulated + step * deltaMs);
        for (let index = 0; index < instance.globals.length; index++) {
          const period = model.GlobalSequences[index];
          instance.globals[index] = period ? (instance.globals[index] + deltaMs) % period : 0;
        }
        renderer.setSequence(sequence);
        renderer.setFrame(start + (clamp ? Math.min(Math.max(0, age), duration) : age % duration));
        beforeUpdate?.();
        // Intermediate particle/ribbon samples do not draw mesh bones. Keep
        // full poses for the final sample and for consumers of sample callbacks.
        emitterPoseOnly = step < steps && !sample && !beforeUpdate && !model.ParticleEmitters.length;
        renderer.update(0); // Nodes sample the requested frame; controllers receive deltaMs above.
        sample?.(deltaMs, simulationMs, age);
      }
      // KMTF interpolates into a uint32, not a fractional texture array key.
      // Apply in shared playback so portraits and battlefield draws agree.
      for (const [material, layer] of animatedTextures)
        native.rendererData.materialLayerTextureID[material][layer] >>>= 0;
      for (let index = 0; index < particles.emitters.length; index++) {
        const { emission, squirtFrame, particles: values } = particles.emitters[index];
        instance.particles[index] = { emission, squirtFrame, particles: values };
      }
      for (let index = 0; index < ribbons.emitters.length; index++) {
        const { emission, creationTimes, vertices } = ribbons.emitters[index];
        instance.ribbons[index] = { emission, creationTimes,
          vertices: creationTimes.length ? vertices.slice(0, creationTimes.length * 6) : new Float32Array() };
      }
      instance.timeMs = timeMs;
      instance.visualTimeMs += elapsed;
      instance.sequence = sequence;
      instance.animationMs = animationMs;
      instance.transform.copy(transform);
      return { particles: instance.particles.reduce((sum, emitter) => sum + emitter.particles.length, 0),
        ribbons: instance.ribbons.reduce((sum, emitter) => sum + emitter.creationTimes.length, 0),
        globalFrames: [...instance.globals], visualTimeMs: instance.visualTimeMs };
    },
  };
}
