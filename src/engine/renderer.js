import { DEG_TO_RAD } from '../math/mat3.js';
import { EXPRESSIONS } from '../rig/expressions.js';
import { compileProgram, composeSceneShaders } from './shaderComposer.js';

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
    if (!this.gl) throw new Error('当前浏览器不支持 WebGL2。');

    this.vao = this.gl.createVertexArray();
    this.gl.bindVertexArray(this.vao);
    this.programCache = new Map();
    this.activeKey = null;
    this.activeEntry = null;
  }

  async activateScene(scene) {
    const key = `${scene.diorama}|${(scene.props || []).slice().sort().join(',')}`;
    if (this.activeKey === key) return;

    if (!this.programCache.has(key)) {
      const { vsSrc, fsSrc } = await composeSceneShaders(scene);
      const prog = compileProgram(this.gl, vsSrc, fsSrc);
      const gl = this.gl;
      const uLoc = {
        res: gl.getUniformLocation(prog, 'uRes'),
        camPos: gl.getUniformLocation(prog, 'uCamPos'),
        camTarget: gl.getUniformLocation(prog, 'uCamTarget'),
        fov: gl.getUniformLocation(prog, 'uFov'),
        matMode: gl.getUniformLocation(prog, 'uMatMode'),
        lightAz: gl.getUniformLocation(prog, 'uLightAz'),
        aoStrength: gl.getUniformLocation(prog, 'uAOStrength'),
        showPlinth: gl.getUniformLocation(prog, 'uShowPlinth'),
        boundCenter: gl.getUniformLocation(prog, 'uBoundCenter'),
        boundRadius: gl.getUniformLocation(prog, 'uBoundRadius'),
        expr: gl.getUniformLocation(prog, 'uExpr'),
        bonePos: gl.getUniformLocation(prog, 'uBonePos[0]'),
        boneInvRot: gl.getUniformLocation(prog, 'uBoneInvRot[0]')
      };
      this.programCache.set(key, { prog, uLoc });
    }

    this.activeKey = key;
    this.activeEntry = this.programCache.get(key);
    this.gl.useProgram(this.activeEntry.prog);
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
    if (!this.activeEntry) return;
    const gl = this.gl;
    const u = this.activeEntry.uLoc;
    const bound = rig.getBoundCenter();
    const exprVec = (EXPRESSIONS[state.expression] || EXPRESSIONS.content_smile).vec;

    gl.uniform2f(u.res, this.canvas.width, this.canvas.height);
    gl.uniform3f(u.camPos, camPos[0], camPos[1], camPos[2]);
    gl.uniform3f(u.camTarget, state.camera.target[0], state.camera.target[1], state.camera.target[2]);
    gl.uniform1f(u.fov, fov);
    gl.uniform1i(u.matMode, state.matMode);
    gl.uniform1f(u.lightAz, state.lightAzDeg * DEG_TO_RAD);
    gl.uniform1f(u.aoStrength, state.aoStrength);
    gl.uniform1f(u.showPlinth, state.showPlinth ? 1.0 : 0.0);
    gl.uniform3f(u.boundCenter, bound[0], bound[1], bound[2]);
    gl.uniform1f(u.boundRadius, 1.48);
    gl.uniform4f(u.expr, exprVec[0], exprVec[1], exprVec[2], exprVec[3]);
    gl.uniform3fv(u.bonePos, rig.posFlat);
    gl.uniformMatrix3fv(u.boneInvRot, false, rig.invRotFlat);

    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
}
