// Socket: Spine (Bone 1) — Compact travel satchel on back
float mapProp_backpack(vec3 pSpine, float curBest) {
  vec3 q = pSpine - vec3(0.0, 0.15, -0.25);
  float dB = length(q) - 0.28;
  if (dB > curBest + 0.04) return dB;

  float body = sdRoundBox(q, vec3(0.13, 0.14, 0.08), 0.045);
  float flap = sdRoundBox(q - vec3(0.0, 0.06, -0.04), vec3(0.135, 0.065, 0.065), 0.032);
  float roll = sdCapsule(q, vec3(-0.15, 0.17, -0.01), vec3(0.15, 0.17, -0.01), 0.045);
  return smin(smin(body, flap, 0.018), roll, 0.015);
}
