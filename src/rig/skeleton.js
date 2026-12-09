import { mat3FromEulerXYZ, mat3Identity, mat3Mul, mat3MulVec, mat3Transpose } from '../math/mat3.js';
import { evaluatePose } from './poses.js';

export const BONE_DEFS = [
  { name: 'Root',       parent: -1, offset: [ 0.00,  0.60,  0.00] },
  { name: 'Spine',      parent:  0, offset: [ 0.00,  0.02,  0.00] },
  { name: 'Head',       parent:  1, offset: [ 0.00,  0.43,  0.00] },
  { name: 'Ponytail',   parent:  2, offset: [ 0.00,  0.145,-0.32] },
  { name: 'L_UpperArm', parent:  1, offset: [ 0.195, 0.325, 0.00] },
  { name: 'L_Forearm',  parent:  4, offset: [ 0.19,  0.00,  0.00] },
  { name: 'R_UpperArm', parent:  1, offset: [-0.195, 0.325, 0.00] },
  { name: 'R_Forearm',  parent:  6, offset: [-0.19,  0.00,  0.00] },
  { name: 'L_Thigh',    parent:  0, offset: [ 0.135,-0.06,  0.00] },
  { name: 'L_Shin',     parent:  8, offset: [ 0.00, -0.24,  0.00] },
  { name: 'R_Thigh',    parent:  0, offset: [-0.135,-0.06,  0.00] },
  { name: 'R_Shin',     parent: 10, offset: [ 0.00, -0.24,  0.00] }
];

export class SkeletonRig {
  constructor() {
    this.worldPos = Array.from({ length: BONE_DEFS.length }, () => [0, 0, 0]);
    this.worldRot = Array.from({ length: BONE_DEFS.length }, () => mat3Identity());
    this.posFlat = new Float32Array(BONE_DEFS.length * 3);
    this.invRotFlat = new Float32Array(BONE_DEFS.length * 9);
  }

  update(state, timeSec) {
    const { rootPos, rot } = evaluatePose(state.pose, state.manual, timeSec, state.breath);

    for (let i = 0; i < BONE_DEFS.length; i++) {
      const def = BONE_DEFS[i];
      const localR = mat3FromEulerXYZ(rot[i][0], rot[i][1], rot[i][2]);
      if (def.parent < 0) {
        this.worldPos[i] = rootPos.slice();
        this.worldRot[i] = localR;
      } else {
        const pPos = this.worldPos[def.parent];
        const pRot = this.worldRot[def.parent];
        const off = mat3MulVec(pRot, def.offset);
        this.worldPos[i] = [pPos[0] + off[0], pPos[1] + off[1], pPos[2] + off[2]];
        this.worldRot[i] = mat3Mul(pRot, localR);
      }

      const invR = mat3Transpose(this.worldRot[i]);
      this.posFlat[i * 3 + 0] = this.worldPos[i][0];
      this.posFlat[i * 3 + 1] = this.worldPos[i][1];
      this.posFlat[i * 3 + 2] = this.worldPos[i][2];
      for (let k = 0; k < 9; k++) {
        this.invRotFlat[i * 9 + k] = invR[k];
      }
    }
  }

  getBoundCenter() {
    return [
      0.5 * (this.worldPos[0][0] + this.worldPos[2][0]),
      0.5 * (this.worldPos[0][1] + this.worldPos[2][1]) + 0.08,
      0.5 * (this.worldPos[0][2] + this.worldPos[2][2])
    ];
  }
}
