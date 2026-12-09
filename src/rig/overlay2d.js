import { cross3, dot3, normalize3, sub3 } from '../math/mat3.js';
import { BONE_DEFS } from './skeleton.js';

export class RigOverlay2D {
  constructor(canvas) {
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
  }

  syncSize(rect) {
    const dpr = window.devicePixelRatio || 1;
    const rw = Math.max(2, Math.floor(rect.width * dpr));
    const rh = Math.max(2, Math.floor(rect.height * dpr));
    if (this.canvas.width !== rw || this.canvas.height !== rh) {
      this.canvas.width = rw;
      this.canvas.height = rh;
    }
  }

  draw(visible, worldPos, camPos, camTarget, fov) {
    const { width: w, height: h } = this.canvas;
    const ctx = this.ctx;
    ctx.clearRect(0, 0, w, h);
    if (!visible) return;

    const dpr = window.devicePixelRatio || 1;
    const cw = normalize3(sub3(camTarget, camPos));
    const cu = normalize3(cross3(cw, [0, 1, 0]));
    const cv = cross3(cu, cw);

    const project = (pt) => {
      const rel = sub3(pt, camPos);
      const z = dot3(rel, cw);
      if (z <= 0.05) return null;
      const x = (dot3(rel, cu) / z) * fov;
      const y = (dot3(rel, cv) / z) * fov;
      return [w * 0.5 + x * h, h * 0.5 - y * h];
    };

    const pts = worldPos.map(project);
    ctx.save();
    ctx.lineCap = 'round';

    for (let i = 1; i < BONE_DEFS.length; i++) {
      const a = pts[BONE_DEFS[i].parent];
      const b = pts[i];
      if (!a || !b) continue;
      ctx.strokeStyle = 'rgba(214, 182, 140, 0.85)';
      ctx.lineWidth = 2.4 * dpr;
      ctx.beginPath();
      ctx.moveTo(a[0], a[1]);
      ctx.lineTo(b[0], b[1]);
      ctx.stroke();
    }

    ctx.font = `${Math.round(10 * dpr)}px sans-serif`;
    for (let i = 0; i < BONE_DEFS.length; i++) {
      const p = pts[i];
      if (!p) continue;
      ctx.fillStyle = i === 0 ? '#f59e0b' : '#f8fafc';
      ctx.strokeStyle = '#14161a';
      ctx.lineWidth = 1.8 * dpr;
      ctx.beginPath();
      ctx.arc(p[0], p[1], (i === 0 ? 5.2 : 3.8) * dpr, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();

      ctx.fillStyle = 'rgba(248, 250, 252, 0.86)';
      ctx.fillText(BONE_DEFS[i].name, p[0] + 7 * dpr, p[1] + 3 * dpr);
    }
    ctx.restore();
  }
}
