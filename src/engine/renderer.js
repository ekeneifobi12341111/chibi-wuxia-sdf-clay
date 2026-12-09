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
    // Dynamic resolution state, driven by reportFrameTime().
    this.dynScale = 1.0;
    this.maxScale = 1.15;
    this.ftAvg = 16.7;
    this.targetFrameMs = 16.7;
    this.cooldown = 0;
    this.backoff = 30;
    this.probing = false;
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
    const dpr = window.devicePixelRatio || 1;
    let scale;
    if (state.resMode === 'auto') {
      // Real frame-time feedback: this.dynScale is driven by reportFrameTime().
      this.maxScale = Math.min(1.15, dpr);
      scale = Math.max(0.35, Math.min(this.maxScale, this.dynScale));
      if (state.camera.dragging) scale = Math.min(scale, 0.65);
    } else {
      const base = parseFloat(state.resMode) || 1.0;
      scale = state.camera.dragging ? Math.min(base, 0.75) : base;
    }

    // Absolute pixel budget. Raymarching cost is linear in pixel count, so on a
    // 4K window a nominal 1.0x would be ~8M fragments per frame. Cap the total so
    // a large window cannot overwhelm an integrated GPU regardless of scale.
    const MAX_PIXELS = 1.6e6;
    const px = rect.width * rect.height * scale * scale;
    if (px > MAX_PIXELS) scale *= Math.sqrt(MAX_PIXELS / px);

    const w = Math.max(2, Math.floor(rect.width * scale));
    const h = Math.max(2, Math.floor(rect.height * scale));
    if (this.canvas.width !== w || this.canvas.height !== h) {
      this.canvas.width = w;
      this.canvas.height = h;
      this.gl.viewport(0, 0, w, h);
    }
    return { rect, scale };
  }

  /**
   * Feed measured frame interval back into the dynamic resolution scale.
   * Returns true when the scale changed enough to warrant a resize.
   *
   * rAF is vsync-capped, so a steady 16.7ms does not mean we have headroom — it
   * means we are exactly at budget. The controller therefore treats "holding
   * vsync" as a cue to probe upward, and backs off with a growing cooldown when
   * a probe turns out to be too expensive, which prevents oscillation.
   */
  reportFrameTime(dtMs, state) {
    if (state.resMode !== 'auto' || state.camera.dragging) return false;
    this.ftAvg = this.ftAvg * 0.85 + dtMs * 0.15;
    const prev = this.dynScale;
    // Budget is relative to the target frame interval: a throttled animation
    // frame is legitimately ~42ms and must not be read as an overload.
    const budget = this.targetFrameMs;
    const over = this.ftAvg / budget;

    if (this.cooldown > 0) {
      this.cooldown--;
    } else if (over > 1.32) {
      // Well over budget: scale down proportionally, harder when far over.
      this.dynScale *= over > 2.4 ? 0.78 : 0.90;
      // If we just probed upward and immediately fell behind, that probe was too
      // aggressive: wait longer before trying again.
      if (this.probing) {
        this.backoff = Math.min(240, this.backoff * 2);
        this.probing = false;
      }
      this.cooldown = 20;
    } else if (over < 1.11 && this.dynScale < this.maxScale) {
      // Holding the target rate: try a little more resolution.
      this.dynScale *= 1.08;
      this.probing = true;
      this.cooldown = this.backoff;
    } else {
      this.probing = false;
    }

    this.dynScale = Math.max(0.35, Math.min(this.maxScale, this.dynScale));
    return Math.abs(this.dynScale - prev) > 0.03;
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
