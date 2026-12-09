import { OrbitCameraController } from './engine/camera.js';
import { SdfClayRenderer } from './engine/renderer.js';
import { RigOverlay2D } from './rig/overlay2d.js';
import { SkeletonRig } from './rig/skeleton.js';
import { SCENE_REGISTRY } from './scenes/registry.js';
import { createInitialState } from './state.js';
import { bindStudioControls } from './ui/controls.js';

function showError(msg) {
  const el = document.getElementById('errBanner');
  el.style.display = 'block';
  el.textContent = msg;
}

async function bootstrap() {
  const state = createInitialState();
  const glCanvas = document.getElementById('glCanvas');
  const rigCanvas = document.getElementById('rigCanvas');
  const stageEl = document.getElementById('stage');
  const fpsEl = document.getElementById('fpsVal');
  const scaleEl = document.getElementById('scaleVal');

  const renderer = new SdfClayRenderer(glCanvas);
  await renderer.activateScene(SCENE_REGISTRY[state.sceneId]);

  const rig = new SkeletonRig();
  const overlay = new RigOverlay2D(rigCanvas);

  const syncSizes = () => {
    const { rect, scale } = renderer.syncSize(state);
    overlay.syncSize(rect);
    scaleEl.textContent = scale.toFixed(2) + 'x';
  };

  const cameraCtrl = new OrbitCameraController(stageEl, state, syncSizes);
  bindStudioControls(state, {
    onResizeNeeded: syncSizes,
    onSceneChange: (scene) => {
      renderer.activateScene(scene).catch((err) => showError(err?.message || String(err)));
    }
  });
  window.addEventListener('resize', syncSizes);
  syncSizes();

  let lastFrame = performance.now();
  let fpsAccum = 0;
  let fpsCount = 0;
  let idleFrames = 0;
  let animBudget = 0;
  let lastRender = performance.now();
  const FOV = 1.55;

  // Cheap fingerprint of everything that can change the image. When it repeats
  // and the rig is not animating, the frame is redundant and we skip the march
  // entirely — the single biggest saving on an integrated GPU.
  // Camera *targets* are used rather than damped values: the damping converges
  // exponentially and never compares exactly equal, which would defeat this.
  const cam = state.camera;
  const fingerprint = () => {
    let h = cam.targetYaw + cam.targetPitch * 3.1 + cam.targetDist * 7.7
          + cam.targetCenter[0] * 11.3 + cam.targetCenter[1] * 13.7 + cam.targetCenter[2] * 17.9;
    h += state.matMode * 1.7 + state.lightAzDeg * 0.013 + state.aoStrength * 5.3;
    h += (state.showPlinth ? 1 : 0) + (state.showSkeleton ? 2 : 0);
    for (const k in state.manual) h += state.manual[k] * 0.37;
    h += renderer.canvas.width * 0.001 + renderer.canvas.height * 0.0017;
    return h;
  };
  let lastPrint = NaN;
  let lastSceneKey = '';

  function frame(now) {
    const rawDt = now - lastFrame;
    const dt = Math.min(0.05, rawDt * 0.001);
    lastFrame = now;

    const camPos = cameraCtrl.update(dt);
    // Breathing is a ~0.33 Hz motion, so redrawing it at 24 FPS is visually
    // indistinguishable from 60 while cutting the march cost by ~60%. Camera
    // motion and turntable always render at full rate.
    const slowAnim = state.breath && !state.turntable;
    const print = fingerprint();
    const sceneKey = renderer.activeKey || '';

    // Skip only when nothing at all moved: no animation, camera settled, same
    // parameters, same canvas size. A scene switch always forces a redraw.
    const still = !state.breath && !state.turntable && cameraCtrl.settled
      && print === lastPrint && sceneKey === lastSceneKey;
    if (still) {
      idleFrames++;
      if (idleFrames > 2) {
        requestAnimationFrame(frame);
        return;
      }
    } else {
      idleFrames = 0;
    }
    lastPrint = print;
    lastSceneKey = sceneKey;

    if (slowAnim) {
      animBudget += dt;
      if (animBudget < 1 / 24) {
        requestAnimationFrame(frame);
        return;
      }
      animBudget = 0;
    }

    fpsAccum += dt;
    fpsCount++;
    if (fpsAccum >= 0.4) {
      fpsEl.textContent = Math.round(fpsCount / fpsAccum);
      fpsAccum = 0;
      fpsCount = 0;
    }

    rig.update(state, now * 0.001);
    renderer.render(state, rig, camPos, FOV);
    overlay.draw(state.showSkeleton, rig.worldPos, camPos, state.camera.target, FOV);

    // Measure the interval between *rendered* frames, not rAF ticks: when the
    // breath throttle skips frames, the rAF interval says nothing about cost.
    const renderDt = now - lastRender;
    lastRender = now;
    // Throttled animation frames are expected to be ~42ms apart; tell the
    // controller so it does not mistake the throttle for an overloaded GPU.
    renderer.targetFrameMs = slowAnim ? 1000 / 24 : 1000 / 60;
    if (renderer.reportFrameTime(renderDt, state)) {
      const { scale } = renderer.syncSize(state);
      scaleEl.textContent = scale.toFixed(2) + 'x';
    }

    requestAnimationFrame(frame);
  }

  requestAnimationFrame(frame);
}

bootstrap().catch((err) => showError(err?.message || String(err)));
