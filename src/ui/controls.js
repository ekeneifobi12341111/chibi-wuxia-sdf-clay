import { CAM_PRESETS, DEFAULT_MANUAL_BONES } from '../state.js';

const BONE_SLIDERS = [
  ['bHeadY', 'vHeadY', 'headY'],
  ['bHeadX', 'vHeadX', 'headX'],
  ['bHeadZ', 'vHeadZ', 'headZ'],
  ['bTail',  'vTail',  'tail'],
  ['bSpineX','vSpineX','spineX'],
  ['bLSh',   'vLSh',   'lSh'],
  ['bRSh',   'vRSh',   'rSh'],
  ['bLElb',  'vLElb',  'lElb'],
  ['bRElb',  'vRElb',  'rElb'],
  ['bLHip',  'vLHip',  'lHip'],
  ['bRHip',  'vRHip',  'rHip']
];

export function bindStudioControls(state, { onResizeNeeded }) {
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

  const selectPose = (pose) => {
    state.pose = pose;
    document.querySelectorAll('#poseGrid .pill-btn').forEach((b) => {
      b.classList.toggle('active', b.dataset.pose === pose);
    });
    if (pose === 'lie') {
      state.showPlinth = false;
      document.getElementById('chkPlinth').checked = false;
      state.camera.targetYaw = 0.55;
      state.camera.targetPitch = 0.28;
      state.camera.targetDist = 2.85;
      state.camera.targetCenter = [0.0, 0.72, -0.05];
    } else {
      state.showPlinth = true;
      document.getElementById('chkPlinth').checked = true;
      state.camera.targetCenter = [0.0, 0.94, 0.0];
    }
  };

  document.querySelectorAll('#poseGrid .pill-btn').forEach((btn) => {
    btn.addEventListener('click', () => selectPose(btn.dataset.pose));
  });

  BONE_SLIDERS.forEach(([id, valId, key]) => {
    const el = document.getElementById(id);
    const out = document.getElementById(valId);
    el.addEventListener('input', () => {
      const v = parseFloat(el.value);
      state.manual[key] = v;
      out.textContent = v + '°';
      if (state.pose !== 'apose') selectPose('apose');
    });
  });

  document.getElementById('btnResetBones').addEventListener('click', () => {
    Object.assign(state.manual, DEFAULT_MANUAL_BONES);
    BONE_SLIDERS.forEach(([id, valId, key]) => {
      document.getElementById(id).value = DEFAULT_MANUAL_BONES[key];
      document.getElementById(valId).textContent = DEFAULT_MANUAL_BONES[key] + '°';
    });
    selectPose('apose');
  });

  document.querySelectorAll('#camBar .cam-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      const key = btn.dataset.cam;
      const p = CAM_PRESETS[key];
      if (!p) return;
      state.camera.targetYaw = p.yaw;
      state.camera.targetPitch = p.pitch;
      state.camera.targetDist = p.dist;
      state.camera.targetCenter = p.center.slice();
      if (key !== 'reset') {
        document.querySelectorAll('#camBar .cam-btn').forEach((b) => b.classList.remove('active'));
        btn.classList.add('active');
      }
    });
  });
}
