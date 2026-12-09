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
  } else if (poseName === 'lie_hands_behind') {
    rootPos = [0.0, 0.44 + breath * 0.008, -0.04];
    rot[0]  = [-1.08, 0.16, 0.05];
    rot[1]  = [0.16 + breath * 0.02, -0.05, 0.03];
    rot[2]  = [0.34 + breath * 0.02, -0.14 + sway * 0.05, -0.10];
    rot[3]  = [-0.35 + breath * 0.05, 0.30 + sway * 0.08, 0.16];
    rot[4]  = [-0.35, -0.45, 0.92];
    rot[5]  = [0.15, 1.25, 0.55];
    rot[6]  = [-0.35, 0.45, -0.92];
    rot[7]  = [0.15, -1.25, -0.55];
    rot[8]  = [-0.42, -0.16, 0.14];
    rot[9]  = [0.36, 0, 0];
    rot[10] = [-0.62, 0.20, -0.12];
    rot[11] = [0.48, 0, 0];
  } else if (poseName === 'joyful_leap') {
    const hop = enableBreath ? Math.abs(Math.sin(timeSec * 3.0)) * 0.06 : 0.03;
    rootPos = [0.0, 0.72 + hop, 0.0];
    rot[0]  = [0.12, -0.18, -0.08];
    rot[1]  = [-0.08, 0.12, -0.06];
    rot[2]  = [-0.08, 0.12, 0.12];
    rot[3]  = [-0.25, -0.35 - sway * 0.15, 0.12];
    rot[4]  = [-0.15, 0.12, 0.92 + breath * 0.06];
    rot[5]  = [0, -0.15, 0.32];
    rot[6]  = [0.35, -0.35, 0.65];
    rot[7]  = [0, 0.45, 0.15];
    rot[8]  = [-0.55, 0.08, 0.08];
    rot[9]  = [0.65, 0, 0];
    rot[10] = [0.42, -0.06, -0.06];
    rot[11] = [0.55, 0, 0];
  } else if (poseName === 'heroic_summit') {
    rootPos = [0.0, 0.62 + breath * 0.008, 0.0];
    rot[0]  = [0.04, 0.12, 0.0];
    rot[1]  = [-0.04 + breath * 0.02, -0.06, 0.0];
    rot[2]  = [-0.06, -0.10, 0.04];
    rot[3]  = [-0.12, 0.22 + sway * 0.10, 0.05];
    // Left arm extended holding bamboo staff planted on cliff
    rot[4]  = [-0.12, 0.25, -0.08];
    rot[5]  = [0, 0.20, 0.12];
    // Right arm resting near waist gourd
    rot[6]  = [0.18, 0.22, 0.82];
    rot[7]  = [0, 0.55, 0.15];
    // Left leg planted high on summit step rock
    rot[8]  = [-0.72, 0.18, 0.12];
    rot[9]  = [0.78, 0, 0];
    // Right leg braced firmly below
    rot[10] = [0.12, -0.14, -0.08];
    rot[11] = [0.05, 0, 0];
  } else if (poseName === 'boat_wave_fan') {
    const bob = enableBreath ? Math.sin(timeSec * 2.2) * 0.025 : 0.0;
    const wave = enableBreath ? Math.sin(timeSec * 4.5) * 0.14 : 0.0;
    rootPos = [0.0, 0.42 + bob, 0.02];
    rot[0]  = [-0.12, 0.08, Math.sin(timeSec * 1.4) * 0.04];
    rot[1]  = [0.08, -0.08, 0.0];
    rot[2]  = [-0.06, 0.12, 0.10];
    rot[3]  = [-0.18, -0.35 + sway * 0.12, 0.08];
    rot[4]  = [-0.18, 0.15, 0.88 + wave];
    rot[5]  = [0, -0.12, 0.35 + wave];
    rot[6]  = [0.22, 0.25, 0.78];
    rot[7]  = [0, 0.42, 0.10];
    rot[8]  = [-1.18, 0.28, 0.18];
    rot[9]  = [0.85, 0, 0];
    rot[10] = [-1.18, -0.28, -0.18];
    rot[11] = [0.85, 0, 0];
  } else if (poseName === 'hug_two_hands') {
    rootPos = [0.0, 0.48 + breath * 0.008, 0.0];
    rot[1]  = [0.10 + breath * 0.02, 0.0, 0.0];
    rot[2]  = [0.08, sway * 0.08, 0.08];
    rot[3]  = [-0.10, -0.15 + sway * 0.08, 0.0];
    rot[4]  = [0.35, 0.65, -0.32];
    rot[5]  = [0, 0.68, 0.10];
    rot[6]  = [0.35, -0.65, 0.32];
    rot[7]  = [0, -0.68, -0.10];
    rot[8]  = [-1.15, 0.32, 0.18];
    rot[9]  = [0.95, 0, 0];
    rot[10] = [-1.15, -0.32, -0.18];
    rot[11] = [0.95, 0, 0];
  } else if (poseName === 'writing_desk') {
    const scribble = enableBreath ? Math.sin(timeSec * 12.0) * 0.08 : 0.0;
    rootPos = [0.0, 0.50, 0.0];
    rot[1]  = [0.32, 0.0, 0.0];
    rot[2]  = [0.22, 0.0, -0.05];
    rot[3]  = [-0.20, 0.25, 0.10];
    rot[4]  = [0.42, 0.52, -0.45];
    rot[5]  = [0.15, 0.55, 0.0];
    rot[6]  = [0.45, -0.58 + scribble, 0.42];
    rot[7]  = [0.22, -0.62 + scribble, 0.0];
    rot[8]  = [-1.10, 0.20, 0.10];
    rot[9]  = [0.90, 0, 0];
    rot[10] = [-1.10, -0.20, -0.10];
    rot[11] = [0.90, 0, 0];
  }

  return { rootPos, rot };
}
