import type { ModelRenderer, model as mdx } from "war3-model";
import source from "./assets/m2/lighting.json" with { type: "json" };

type RGB = [number, number, number];
export type M2Light = { direction: RGB; color: RGB; intensity: number; ambientColor: RGB; ambientIntensity: number };
type Lighting = { timeOfDay: number; frame: number; terrain: M2Light; unit: M2Light };
type Track = typeof source.unit.color;
function colorAt(track: Track, frame: number): RGB {
  const index = track.findIndex(key => key.frame > frame);
  if (index < 0) return track[track.length - 1].value as RGB;
  if (index === 0) return track[0].value as RGB;
  const left = track[index - 1], right = track[index];
  const t = (frame - left.frame) / (right.frame - left.frame), squared = t * t;
  // Original Hermite keys use tangents directly, without a frame-duration factor.
  return left.value.map((value, axis) => value * (squared * (2 * t - 3) + 1) +
    left.out[axis] * (squared * (t - 2) + t) + right.in[axis] * squared * (t - 1) +
    right.value[axis] * squared * (3 - 2 * t)) as RGB;
}

let sampledTime: number;
let sampledLighting: Lighting;
export function sampleM2Lighting(timeMs: number): Lighting {
  if (timeMs === sampledTime) return sampledLighting;
  const timeOfDay = (6 + timeMs / 10000) % 24;
  const frame = source.unit.interval[0] + timeOfDay / 24 * (source.unit.interval[1] - source.unit.interval[0]);
  function sample(light: typeof source.unit): M2Light {
    return { direction: light.direction as RGB, color: colorAt(light.color, frame), intensity: light.intensity,
      ambientColor: colorAt(light.ambientColor, frame), ambientIntensity: light.ambientIntensity };
  }
  sampledTime = timeMs;
  return sampledLighting = { timeOfDay, frame, terrain: sample(source.terrain), unit: sample(source.unit) };
}

type NativeRenderer = {
  isHD: boolean; softwareSkinning: boolean; shaderProgram: WebGLProgram;
  model: mdx.Model; rendererData: { nodes: { matrix: Float32Array }[]; geosetAlpha: number[]; geosetAnims: mdx.GeosetAnim[] };
  interp: { animVectorVal(value: unknown, fallback: number): number;
    vec3(out: Float32Array, value: mdx.AnimVector): Float32Array | null };
  normalBuffer: WebGLBuffer[];
  initShaders(): void; setLayerProps(layer: mdx.Layer & {m2GeosetId?:number}, textureID: number): void;
  generateGeosetVertices(index: number): void;
};

// war3-model 4.0.1 SD has no light uniforms and leaves normals unskinned.
// Patch only its main SD program at its synchronous initialization boundary.
export function installM2ModelLighting(renderer: ModelRenderer, gl: WebGLRenderingContext | WebGL2RenderingContext) {
  const native = renderer as unknown as NativeRenderer;
  let light = sampleM2Lighting(0).unit;
  let diffuse = light.color.map(value => value * light.intensity);
  let ambient = light.ambientColor.map(value => value * light.ambientIntensity);
  let normalMatrix: readonly number[] = [1, 0, 0, 0, 1, 0, 0, 0, 1];
  let opacity = 1;
  let vertexColor: readonly number[] = [1,1,1];
  const geosetColor = new Float32Array(3);
  const combinedColor = new Float32Array(3);
  const uniforms: Record<string, WebGLUniformLocation | null> = {};
  const initialize = native.initShaders.bind(native);
  native.initShaders = () => {
    const shaderSource = gl.shaderSource;
    if (!native.isHD) gl.shaderSource = function(shader, text) {
      if (text.includes('uniform mat4 uNodesMatrices[') && text.includes('attribute vec4 aGroup;')) {
        text = text.replace('vec4 sum = uNodesMatrices[int(aGroup[0])] * position;',
          'mat4 skin = uNodesMatrices[int(aGroup[0])];\n    vec4 sum = skin * position;');
        for (let index = 1; index < 4; index++) text = text.replace(
          `sum += uNodesMatrices[int(aGroup[${index}])] * position;`,
          `skin += uNodesMatrices[int(aGroup[${index}])];\n        sum += uNodesMatrices[int(aGroup[${index}])] * position;`);
        text = text.replace('vNormal = aNormal;', `mat3 bone = mat3(skin);
    vec3 cofactor = cross(bone[1], bone[2]);
    float determinant = dot(bone[0], cofactor);
    vNormal = mat3(cofactor, cross(bone[2], bone[0]), cross(bone[0], bone[1])) * aNormal * sign(determinant);`);
      }
      if (text.includes('uniform float uWireframe;') && text.includes('uniform float uReplaceableType;')) {
        text = text.replace('uniform float uWireframe;', `uniform float uWireframe;
uniform mat3 uM2NormalMatrix;
uniform vec3 uM2Direction;
uniform vec3 uM2Diffuse;
uniform vec3 uM2Ambient;
uniform float uM2Unshaded;
uniform float uM2Opacity;
uniform float uM2FilterMode;
uniform vec3 uM2VertexColor;`);
        text = text.replace('    // hand-made alpha-test', `    if (uM2Unshaded < 0.5) {
        vec3 normal = uM2NormalMatrix * vNormal;
        float magnitude = length(normal);
        float diffuse = magnitude > 0.0 ? max(dot(normal / magnitude, uM2Direction), 0.0) : 0.0;
        gl_FragColor.rgb *= clamp(uM2Ambient + uM2Diffuse * diffuse, 0.0, 1.0);
    }
    gl_FragColor.rgb *= uM2VertexColor;
    // hand-made alpha-test`);
        text = text.replace(`    if (gl_FragColor[3] < uDiscardAlphaLevel) {
        discard;
    }`, `    if (gl_FragColor[3] < uDiscardAlphaLevel) {
        discard;
    }
    if (uM2FilterMode == 3.0) gl_FragColor.rgb *= uM2Opacity;
    if (uM2FilterMode == 5.0) gl_FragColor.rgb = mix(vec3(1.0), gl_FragColor.rgb, uM2Opacity);
    if (uM2FilterMode == 6.0) gl_FragColor.rgb = mix(vec3(0.5), gl_FragColor.rgb, uM2Opacity);
    gl_FragColor.a *= uM2Opacity;`);
      }
      shaderSource.call(gl, shader, text);
    };
    try { initialize(); } finally { gl.shaderSource = shaderSource; }
    if (!native.isHD) for (const name of ['NormalMatrix', 'Direction', 'Diffuse', 'Ambient', 'Unshaded', 'Opacity', 'FilterMode', 'VertexColor'])
      uniforms[name] = gl.getUniformLocation(native.shaderProgram, `uM2${name}`);
  };
  const setLayer = native.setLayerProps.bind(native);
  native.setLayerProps = (layer, textureID) => {
    setLayer(layer, textureID);
    const geosetAlpha = layer.m2GeosetId === undefined ? 1 : native.rendererData.geosetAlpha[layer.m2GeosetId];
    const alpha = opacity * native.interp.animVectorVal(layer.Alpha, 1) * geosetAlpha;
    geosetColor.fill(1);
    const animation = layer.m2GeosetId === undefined ? undefined : native.rendererData.geosetAnims[layer.m2GeosetId];
    if (animation && animation.Flags & 2) { // GeosetAnimFlags.Color
      if (animation.Color instanceof Float32Array) geosetColor.set(animation.Color);
      else native.interp.vec3(geosetColor, animation.Color);
    }
    for (let channel = 0; channel < 3; channel++) combinedColor[channel] = vertexColor[channel] * geosetColor[channel];
    if (alpha < 1 && (layer.FilterMode ?? 0) <= 1) {
      gl.enable(gl.BLEND);
      gl.blendFuncSeparate(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA, gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      gl.depthMask(false);
    }
    gl.uniformMatrix3fv(uniforms.NormalMatrix, false, normalMatrix);
    gl.uniform3fv(uniforms.Direction, light.direction);
    gl.uniform3fv(uniforms.Diffuse, diffuse);
    gl.uniform3fv(uniforms.Ambient, ambient);
    gl.uniform1f(uniforms.Unshaded, layer.Shading! & 1 ? 1 : 0);
    gl.uniform1f(uniforms.Opacity, alpha);
    gl.uniform1f(uniforms.FilterMode, layer.FilterMode ?? 0);
    gl.uniform3fv(uniforms.VertexColor, combinedColor);
  };
  // The library's software fallback skins positions only. Share its matrices and
  // existing normal buffers; no additional GL objects or lifecycle are created.
  const skinVertices = native.generateGeosetVertices.bind(native);
  const normals = new Map<number, Float32Array>();
  const matrix = new Float32Array(9);
  native.generateGeosetVertices = index => {
    skinVertices(index);
    const geoset = native.model.Geosets[index];
    if (!normals.has(index)) normals.set(index, new Float32Array(geoset.Normals.length));
    const output = normals.get(index)!;
    for (let offset = 0; offset < output.length; offset += 3) {
      matrix.fill(0);
      for (const bone of geoset.Groups[geoset.VertexGroup[offset / 3]]) {
        const node = native.rendererData.nodes[bone].matrix;
        for (let column = 0; column < 3; column++) for (let row = 0; row < 3; row++)
          matrix[column * 3 + row] += node[column * 4 + row];
      }
      const [a, b, c, d, e, f, g, h, i] = matrix;
      const [x, y, z] = geoset.Normals.subarray(offset, offset + 3);
      const sign = Math.sign(a * (e * i - f * h) + b * (f * g - d * i) + c * (d * h - e * g));
      output[offset] = ((e * i - f * h) * x + (h * c - i * b) * y + (b * f - c * e) * z) * sign;
      output[offset + 1] = ((f * g - d * i) * x + (i * a - g * c) * y + (c * d - a * f) * z) * sign;
      output[offset + 2] = ((d * h - e * g) * x + (g * b - h * a) * y + (a * e - b * d) * z) * sign;
    }
    gl.bindBuffer(gl.ARRAY_BUFFER, native.normalBuffer[index]);
    gl.bufferData(gl.ARRAY_BUFFER, output, gl.DYNAMIC_DRAW);
  };
  return (sample: M2Light, modelNormalMatrix: readonly number[], modelOpacity = 1, modelVertexColor: readonly number[] = [1,1,1]) => {
    if (light !== sample) {
      diffuse = sample.color.map(value => value * sample.intensity);
      ambient = sample.ambientColor.map(value => value * sample.ambientIntensity);
    }
    light = sample;
    normalMatrix = modelNormalMatrix;
    opacity = modelOpacity;
    vertexColor = modelVertexColor;
  };
}
