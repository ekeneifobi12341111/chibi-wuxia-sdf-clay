export class OrbitCameraController {
  constructor(stageEl, state, onDragChange) {
    this.stageEl = stageEl;
    this.state = state;
    this.onDragChange = onDragChange;
    this.dragBtn = 0;
    this.lastX = 0;
    this.lastY = 0;
    this.bindEvents();
  }

  bindEvents() {
    const cam = this.state.camera;
    this.stageEl.addEventListener('contextmenu', (e) => e.preventDefault());
    this.stageEl.addEventListener('pointerdown', (e) => {
      cam.dragging = true;
      this.dragBtn = e.button;
      this.lastX = e.clientX;
      this.lastY = e.clientY;
      this.stageEl.setPointerCapture(e.pointerId);
      this.onDragChange();
    });
    this.stageEl.addEventListener('pointermove', (e) => {
      if (!cam.dragging) return;
      const dx = e.clientX - this.lastX;
      const dy = e.clientY - this.lastY;
      this.lastX = e.clientX;
      this.lastY = e.clientY;
      if (this.dragBtn === 2 || e.shiftKey) {
        const panSpeed = 0.0022 * cam.targetDist;
        const cy = Math.cos(cam.targetYaw), sy = Math.sin(cam.targetYaw);
        cam.targetCenter[0] -= dx * panSpeed * cy;
        cam.targetCenter[2] += dx * panSpeed * sy;
        cam.targetCenter[1] = Math.max(0.1, Math.min(2.0, cam.targetCenter[1] + dy * panSpeed));
      } else {
        cam.targetYaw -= dx * 0.0075;
        cam.targetPitch = Math.max(-1.15, Math.min(1.25, cam.targetPitch + dy * 0.0075));
      }
    });
    const endDrag = () => {
      if (!cam.dragging) return;
      cam.dragging = false;
      this.onDragChange();
    };
    this.stageEl.addEventListener('pointerup', endDrag);
    this.stageEl.addEventListener('pointercancel', endDrag);
    this.stageEl.addEventListener('wheel', (e) => {
      e.preventDefault();
      cam.targetDist = Math.max(1.25, Math.min(6.4, cam.targetDist * (1 + e.deltaY * 0.001)));
    }, { passive: false });
  }

  update(dt) {
    const cam = this.state.camera;
    if (this.state.turntable && !cam.dragging) cam.targetYaw += dt * 0.42;
    const lerp = 1.0 - Math.exp(-dt * 12.0);
    cam.yaw += (cam.targetYaw - cam.yaw) * lerp;
    cam.pitch += (cam.targetPitch - cam.pitch) * lerp;
    cam.dist += (cam.targetDist - cam.dist) * lerp;
    for (let i = 0; i < 3; i++) cam.target[i] += (cam.targetCenter[i] - cam.target[i]) * lerp;

    // Exponential damping never reaches the target exactly, so expose an explicit
    // settled flag. The render loop uses it to know when it may stop redrawing.
    const eps = 1e-4;
    this.settled = !cam.dragging && !this.state.turntable
      && Math.abs(cam.targetYaw - cam.yaw) < eps
      && Math.abs(cam.targetPitch - cam.pitch) < eps
      && Math.abs(cam.targetDist - cam.dist) < eps
      && Math.abs(cam.targetCenter[0] - cam.target[0]) < eps
      && Math.abs(cam.targetCenter[1] - cam.target[1]) < eps
      && Math.abs(cam.targetCenter[2] - cam.target[2]) < eps;

    const cp = Math.cos(cam.pitch), sp = Math.sin(cam.pitch);
    const cy = Math.cos(cam.yaw), sy = Math.sin(cam.yaw);
    return [
      cam.target[0] + cam.dist * cp * sy,
      cam.target[1] + cam.dist * sp,
      cam.target[2] + cam.dist * cp * cy
    ];
  }
}
