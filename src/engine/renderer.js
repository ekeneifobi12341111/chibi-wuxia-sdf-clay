import { DEG_TO_RAD } from '../math/mat3.js';
import { compileProgram, loadShaderSource } from './shaderLoader.js';

export class SdfClayRenderer {
  constructor(canvas) {
    this.canvas = canvas;
    this.gl = canvas.getContext('webgl2', {
      antialias: false,
      alpha: false,
      depth: false,
      stencil: false,
      powerPreference: 'high-performance',
      preserveDrawingBuffer: false
    });
    if (!this.gl) {
      throw new Error('当前浏览器不支持 WebGL2，无法运行 SDF 片元着色器。');
    }
    this.prog = null;
    this.uLoc = null;
    this.currentScale = 1.0;
  }

  async init() {
    const [vsSrc, fsSrc] = await Promise.all([
      loadShaderSource('./shaders/fullscreen.vert.glsl'),
      loadShaderSource('./shaders/main_clay.frag.glsl')
    ]);
    const gl = this.gl;
    this.prog = compileProgram(gl, vsSrc, fsSrc);
    const vao = gl.createVertexArray();
    gl.bindVertexArray(vao);
    gl.useProgram(this.prog);

    this.uLoc = {
      res: gl.getUniformLocation(this.prog, 'uRes'),
      camPos: gl.getUniformLocation(this.prog, 'uCamPos'),
      camTarget: gl.getUniformLocation(this.prog, 'uCamTarget'),
      fov: gl.getUniformLocation(this.prog, 'uFov'),
      matMode: gl.getUniformLocation(this.prog, 'uMatMode'),
      lightAz: gl.getUniformLocation(this.prog, 'uLightAz'),
      aoStrength: gl.getUniformLocation(this.prog, 'uAOStrength'),
      showPlinth: gl.getUniformLocation(this.prog, 'uShowPlinth'),
      boundCenter: gl.getUniformLocation(this.prog, 'uBoundCenter'),
      boundRadius: gl.getUniformLocation(this.prog, 'uBoundRadius'),
      bonePos: gl.getUniformLocation(this.prog, 'uBonePos[0]'),
      boneInvRot: gl.getUniformLocation(this.prog, 'uBoneInvRot[0]')
    };
  }

  syncSize(state) {
    const rect = this.canvas.getBoundingClientRect();
    let scale;
    if (state.resMode === 'auto') {
      scale = state.camera.dragging ? 0.65 : Math.min(1.15, window.devicePixelRatio || 1);
    } else {
      const base = parseFloat(state.resMode) || 1.0;
      scale = state.camera.dragging ? Math.min(base, 0.75) : base;
    }
    this.currentScale = scale;

    const w = Math.max(2, Math.floor(rect.width * scale));
    const h = Math.max(2, Math.floor(rect.height * scale));
    if (this.canvas.width !== w || this.canvas.height !== h) {
      this.canvas.width = w;
      this.canvas.height = h;
      this.gl.viewport(0, 0, w, h);
    }
    return { rect, scale };
  }

  render(state, rig, camPos, fov) {
    const gl = this.gl;
    const u = this.uLoc;
    const bound = rig.getBoundCenter();

    gl.uniform2f(u.res, this.canvas.width, this.canvas.height);
    gl.uniform3f(u.camPos, camPos[0], camPos[1], camPos[2]);
    gl.uniform3f(u.camTarget, state.camera.target[0], state.camera.target[1], state.camera.target[2]);
    gl.uniform1f(u.fov, fov);
    gl.uniform1i(u.matMode, state.matMode);
    gl.uniform1f(u.lightAz, state.lightAzDeg * DEG_TO_RAD);
    gl.uniform1f(u.aoStrength, state.aoStrength);
    gl.uniform1f(u.showPlinth, state.showPlinth ? 1.0 : 0.0);
    gl.uniform3f(u.boundCenter, bound[0], bound[1], bound[2]);
    gl.uniform1f(u.boundRadius, 1.32);
    gl.uniform3fv(u.bonePos, rig.posFlat);
    gl.uniformMatrix3fv(u.boneInvRot, false, rig.invRotFlat);

    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
}
