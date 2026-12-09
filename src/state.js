export const DEFAULT_MANUAL_BONES = {
  headY: 0, headX: 0, headZ: 0, tail: 0, spineX: 0,
  lSh: -42, rSh: -42, lElb: 0, rElb: 0, lHip: 0, rHip: 0
};

export const CAM_PRESETS = {
  threeq: { yaw: 0.42,   pitch: 0.12, dist: 3.15, center: [0.0, 0.94, 0.0] },
  front:  { yaw: 0.00,   pitch: 0.03, dist: 3.10, center: [0.0, 0.94, 0.0] },
  side:   { yaw: 1.5708, pitch: 0.03, dist: 3.10, center: [0.0, 0.94, 0.0] },
  back:   { yaw: 3.1416, pitch: 0.04, dist: 3.10, center: [0.0, 0.94, 0.0] },
  face:   { yaw: 0.14,   pitch: 0.06, dist: 1.72, center: [0.0, 1.38, 0.05] },
  reset:  { yaw: 0.42,   pitch: 0.12, dist: 3.15, center: [0.0, 0.94, 0.0] }
};

export function createInitialState() {
  return {
    sceneId: 'apose',
    pose: 'apose',
    expression: 'content_smile',
    matMode: 0,
    // Default to adaptive: on integrated GPUs a fixed 1.0x full-window march can
    // take seconds per frame, whereas the controller finds a usable scale fast.
    resMode: 'auto',
    lightAzDeg: 38,
    aoStrength: 1.0,
    showPlinth: true,
    turntable: false,
    showSkeleton: false,
    breath: true,
    manual: { ...DEFAULT_MANUAL_BONES },
    camera: {
      yaw: 0.42, pitch: 0.12, dist: 3.15,
      target: [0.0, 0.94, 0.0],
      targetYaw: 0.42, targetPitch: 0.12, targetDist: 3.15,
      targetCenter: [0.0, 0.94, 0.0],
      dragging: false
    }
  };
}
