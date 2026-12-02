import type { ModelRenderer } from "war3-model";

type NativeResources = {
  destroyShaderProgramObject(shader: object | undefined): void;
  vertexBuffer: WebGLBuffer[];
  normalBuffer: WebGLBuffer[];
  texCoordBuffer: WebGLBuffer[];
  indexBuffer: WebGLBuffer[];
  wireframeIndexBuffer: WebGLBuffer[];
  groupBuffer: WebGLBuffer[];
  skinWeightBuffer: WebGLBuffer[];
  tangentBuffer: WebGLBuffer[];
  particlesController: { emitters: Record<string, WebGLBuffer | undefined>[] };
  ribbonsController: { emitters: Record<string, WebGLBuffer | undefined>[] };
  rendererData: { textures: Record<string, WebGLTexture> };
};

export function disposeM2Renderer(renderer: ModelRenderer, gl: WebGLRenderingContext | WebGL2RenderingContext) {
  const native = renderer as unknown as NativeResources;
  // war3-model 4.0.1 destroys optional HD shader objects even for SD models.
  // Its destroy() also omits the model's geometry buffers and uploaded textures.
  const destroyShader = native.destroyShaderProgramObject.bind(native);
  native.destroyShaderProgramObject = shader => { if (shader) destroyShader(shader); };
  for (const emitter of native.particlesController.emitters) {
    for (const key of ["headVertexBuffer", "tailVertexBuffer", "headTexCoordBuffer", "tailTexCoordBuffer", "colorBuffer", "indexBuffer"])
      if (emitter[key]) gl.deleteBuffer(emitter[key]!);
  }
  for (const emitter of native.ribbonsController.emitters) {
    if (emitter.vertexBuffer) gl.deleteBuffer(emitter.vertexBuffer);
    if (emitter.texCoordBuffer) gl.deleteBuffer(emitter.texCoordBuffer);
  }
  renderer.destroy();
  for (const buffers of [native.vertexBuffer, native.normalBuffer, native.texCoordBuffer, native.indexBuffer,
    native.wireframeIndexBuffer, native.groupBuffer, native.skinWeightBuffer, native.tangentBuffer]) {
    for (const buffer of buffers) gl.deleteBuffer(buffer);
    buffers.length = 0;
  }
  for (const texture of Object.values(native.rendererData.textures)) gl.deleteTexture(texture);
  native.rendererData.textures = {};
}
