import { EXPRESSIONS } from '../rig/expressions.js';
import { SCENE_REGISTRY } from '../scenes/registry.js';
import { CAM_PRESETS, DEFAULT_MANUAL_BONES } from '../state.js';

const BONE_SLIDERS = [
  ['bHeadY', 'vHeadY', 'headY'], ['bHeadX', 'vHeadX', 'headX'], ['bHeadZ', 'vHeadZ', 'headZ'],
  ['bTail',  'vTail',  'tail'],  ['bSpineX','vSpineX','spineX'],
  ['bLSh',   'vLSh',   'lSh'],   ['bRSh',   'vRSh',   'rSh'],
  ['bLElb',  'vLElb',  'lElb'],  ['bRElb',  'vRElb',  'rElb'],
  ['bLHip',  'vLHip',  'lHip'],  ['bRHip',  'vRHip',  'rHip']
];

export function bindStudioControls(state, { onResizeNeeded, onSceneChange }) {
  const drawer = document.getElementById('drawer');
  const refCard = document.getElementById('refCard');
  const btnPanelToggle = document.getElementById('btnPanelToggle');
  const btnRefToggle = document.getElementById('btnRefToggle');
  const btnRigOverlay = document.getElementById('btnRigOverlay');
  const chkSkeleton = document.getElementById('chkSkeleton');

  btnPanelToggle.addEventListener('click', () => {
    const collapsed = drawer.classList.toggle('collapsed');
    btnPanelToggle.classList.toggle('active', !collapsed);
  });
  btnRefToggle.addEventListener('click', () => {
    const hidden = refCard.classList.toggle('hidden');
    btnRefToggle.classList.toggle('active', !hidden);
  });

  const setSkeletonVisible = (visible) => {
    state.showSkeleton = visible;
    chkSkeleton.checked = visible;
    btnRigOverlay.classList.toggle('active', visible);
  };
  btnRigOverlay.addEventListener('click', () => setSkeletonVisible(!state.showSkeleton));
  chkSkeleton.addEventListener('change', (e) => setSkeletonVisible(e.target.checked));

  document.querySelectorAll('.ref-tab').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.ref-tab').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      const isTurn = btn.dataset.ref === 'turnaround';
      document.getElementById('refImgTurnaround').style.display = isTurn ? 'block' : 'none';
      document.getElementById('refImgCutout').style.display = isTurn ? 'none' : 'block';
    });
  });

  document.querySelectorAll('.tab-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.tab-btn').forEach((b) => b.classList.remove('active'));
      document.querySelectorAll('.tab-pane').forEach((p) => p.classList.remove('active'));
      btn.classList.add('active');
      document.getElementById('pane-' + btn.dataset.tab).classList.add('active');
    });
  });

  // Data-driven Scene buttons from SCENE_REGISTRY
  const sceneGrid = document.getElementById('poseGrid');
  sceneGrid.innerHTML = '';
  Object.values(SCENE_REGISTRY).forEach((sc) => {
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'pill-btn' + (sc.id === state.sceneId ? ' active' : '');
    btn.dataset.scene = sc.id;
    btn.textContent = sc.label;
    btn.addEventListener('click', () => selectScene(sc.id));
    sceneGrid.appendChild(btn);
  });

  // Data-driven Expression buttons from EXPRESSIONS
  const exprGrid = document.getElementById('exprGrid');
  exprGrid.innerHTML = '';
  Object.entries(EXPRESSIONS).forEach(([key, meta]) => {
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'pill-btn' + (key === state.expression ? ' active' : '');
    btn.dataset.expr = key;
    btn.textContent = meta.label;
    btn.addEventListener('click', () => {
      state.expression = key;
      exprGrid.querySelectorAll('.pill-btn').forEach((b) => b.classList.toggle('active', b.dataset.expr === key));
    });
    exprGrid.appendChild(btn);
  });

  function selectScene(sceneId) {
    const sc = SCENE_REGISTRY[sceneId];
    if (!sc) return;
    state.sceneId = sc.id;
    state.pose = sc.pose;
    state.expression = sc.expression;
    state.showPlinth = true;
    document.getElementById('chkPlinth').checked = true;
    if (sc.camera) {
      state.camera.targetYaw = sc.camera.yaw;
      state.camera.targetPitch = sc.camera.pitch;
      state.camera.targetDist = sc.camera.dist;
      state.camera.targetCenter = sc.camera.center.slice();
    }
    sceneGrid.querySelectorAll('.pill-btn').forEach((b) => b.classList.toggle('active', b.dataset.scene === sc.id));
    exprGrid.querySelectorAll('.pill-btn').forEach((b) => b.classList.toggle('active', b.dataset.expr === sc.expression));
    onSceneChange(sc);
  }

  document.querySelectorAll('#matGrid .pill-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('#matGrid .pill-btn').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      state.matMode = parseInt(btn.dataset.mat, 10);
    });
  });

  document.querySelectorAll('#resGrid .pill-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('#resGrid .pill-btn').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      state.resMode = btn.dataset.res;
      onResizeNeeded();
    });
  });

  document.getElementById('rngLightAz').addEventListener('input', (e) => {
    state.lightAzDeg = parseFloat(e.target.value);
    document.getElementById('valLightAz').textContent = state.lightAzDeg + '°';
  });
  document.getElementById('rngAO').addEventListener('input', (e) => {
    state.aoStrength = parseFloat(e.target.value) / 100;
    document.getElementById('valAO').textContent = state.aoStrength.toFixed(2);
  });
  document.getElementById('chkPlinth').addEventListener('change', (e) => { state.showPlinth = e.target.checked; });
  document.getElementById('chkTurntable').addEventListener('change', (e) => { state.turntable = e.target.checked; });
  document.getElementById('chkBreath').addEventListener('change', (e) => { state.breath = e.target.checked; });

  BONE_SLIDERS.forEach(([id, valId, key]) => {
    const el = document.getElementById(id);
    const out = document.getElementById(valId);
    el.addEventListener('input', () => {
      state.manual[key] = parseFloat(el.value);
      out.textContent = el.value + '°';
      if (state.sceneId !== 'apose') selectScene('apose');
    });
  });

  document.getElementById('btnResetBones').addEventListener('click', () => {
    Object.assign(state.manual, DEFAULT_MANUAL_BONES);
    BONE_SLIDERS.forEach(([id, valId, key]) => {
      document.getElementById(id).value = DEFAULT_MANUAL_BONES[key];
      document.getElementById(valId).textContent = DEFAULT_MANUAL_BONES[key] + '°';
    });
    selectScene('apose');
  });

  document.querySelectorAll('#camBar .cam-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      const p = CAM_PRESETS[btn.dataset.cam];
      if (!p) return;
      state.camera.targetYaw = p.yaw;
      state.camera.targetPitch = p.pitch;
      state.camera.targetDist = p.dist;
      state.camera.targetCenter = p.center.slice();
      if (btn.dataset.cam !== 'reset') {
        document.querySelectorAll('#camBar .cam-btn').forEach((b) => b.classList.remove('active'));
        btn.classList.add('active');
      }
    });
  });
}
