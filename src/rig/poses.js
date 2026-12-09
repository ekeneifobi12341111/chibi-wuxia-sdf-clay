import { DEG_TO_RAD } from '../math/mat3.js';

export function evaluatePose(poseName, manual, timeSec, enableBreath) {
  const breath = enableBreath ? Math.sin(timeSec * 2.1) : 0.0;
  const sway   = enableBreath ? Math.sin(timeSec * 1.15) : 0.0;

  const rot = Array.from({ length: 12 }, () => [0, 0, 0]);
  let rootPos = [0.0, 0.60, 0.0];

  if (poseName === 'apose') {
    rot[1]  = [manual.spineX * DEG_TO_RAD, 0, 0];
    rot[2]  = [manual.headX * DEG_TO_RAD + breath * 0.015, manual.headY * DEG_TO_RAD, manual.headZ * DEG_TO_RAD];
    rot[3]  = [-0.08 + breath * 0.03, manual.tail * DEG_TO_RAD + sway * 0.04, 0];
    rot[4]  = [0, 0, manual.lSh * DEG_TO_RAD + breath * 0.015];
    rot[5]  = [0, -manual.lElb * DEG_TO_RAD, 0];
    rot[6]  = [0, 0, -manual.rSh * DEG_TO_RAD - breath * 0.015];
    rot[7]  = [0, manual.rElb * DEG_TO_RAD, 0];
    rot[8]  = [-manual.lHip * DEG_TO_RAD, 0.08, 0.04];
    rot[10] = [-manual.rHip * DEG_TO_RAD, -0.08, -0.04];
  } else if (poseName === 'idle') {
    rootPos = [0.0, 0.60 + breath * 0.008, 0.0];
    rot[0]  = [0, sway * 0.04, 0];
    rot[1]  = [breath * 0.025 + manual.spineX * DEG_TO_RAD, sway * 0.05, sway * 0.02];
    rot[2]  = [0.04 + breath * 0.03 + manual.headX * DEG_TO_RAD, sway * 0.14 + manual.headY * DEG_TO_RAD, sway * 0.06 + manual.headZ * DEG_TO_RAD];
    rot[3]  = [-0.10 + breath * 0.06, -sway * 0.16 + manual.tail * DEG_TO_RAD, 0];
    rot[4]  = [0.08, -0.10, -0.82 + breath * 0.03];
    rot[5]  = [0, -0.28, -0.12];
    rot[6]  = [0.08, 0.10, 0.82 - breath * 0.03];
    rot[7]  = [0, 0.28, 0.12];
    rot[8]  = [-0.05, 0.12, 0.05];
    rot[10] = [-0.05, -0.12, -0.05];
  } else if (poseName === 'lie') {
    rootPos = [0.0, 0.56 + breath * 0.008, -0.05];
    rot[0]  = [-1.08, 0.18, 0.06];
    rot[1]  = [0.16 + breath * 0.02, -0.06, 0.04];
    rot[2]  = [0.34 + breath * 0.02, -0.14 + sway * 0.05, -0.12];
    rot[3]  = [-0.35 + breath * 0.05, 0.32 + sway * 0.08, 0.18];
    rot[4]  = [-0.35, -0.45, 0.92];
    rot[5]  = [0.15, 1.25, 0.55];
    rot[6]  = [-0.35, 0.45, -0.92];
    rot[7]  = [0.15, -1.25, -0.55];
    rot[8]  = [-0.42, -0.16, 0.14];
    rot[9]  = [0.36, 0, 0];
    rot[10] = [-0.62, 0.20, -0.12];
    rot[11] = [0.48, 0, 0];
  } else if (poseName === 'wave') {
    const waveOsc = Math.sin(timeSec * 5.2);
    rootPos = [0.0, 0.60 + Math.abs(breath) * 0.01, 0.0];
    rot[1]  = [-0.05, -0.10, -0.06];
    rot[2]  = [-0.04, 0.10, 0.12 + waveOsc * 0.03];
    rot[3]  = [-0.10, -0.18 - waveOsc * 0.08, 0];
    rot[4]  = [-0.12, 0.15, 0.85 + waveOsc * 0.14];
    rot[5]  = [0, -0.18, 0.45 + waveOsc * 0.22];
    rot[6]  = [0.10, 0.15, 0.88];
    rot[7]  = [0, 0.35, 0.12];
    rot[8]  = [-0.06, 0.14, 0.06];
    rot[10] = [0.04, -0.12, -0.06];
  }

  return { rootPos, rot };
}
