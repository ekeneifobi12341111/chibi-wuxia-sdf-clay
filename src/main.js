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
  const FOV = 1.55;

  function frame(now) {
    const dt = Math.min(0.05, (now - lastFrame) * 0.001);
    lastFrame = now;
    fpsAccum += dt;
    fpsCount++;
    if (fpsAccum >= 0.4) {
      fpsEl.textContent = Math.round(fpsCount / fpsAccum);
      fpsAccum = 0;
      fpsCount = 0;
    }

    const camPos = cameraCtrl.update(dt);
    rig.update(state, now * 0.001);
    renderer.render(state, rig, camPos, FOV);
    overlay.draw(state.showSkeleton, rig.worldPos, camPos, state.camera.target, FOV);
    requestAnimationFrame(frame);
  }

  requestAnimationFrame(frame);
}

bootstrap().catch((err) => showError(err?.message || String(err)));
