// Socket: Spine (Bone 1) — Wine gourd hanging at right waist
float mapProp_gourd(vec3 pSpine, float curBest) {
  vec3 q = pSpine - vec3(-0.26, -0.02, 0.08);
  q.xy = rot2(0.22) * q.xy;
  float dB = length(q) - 0.22;
  if (dB > curBest + 0.04) return dB;

  float bot  = sdEllipsoid(q - vec3(0.0, -0.065, 0.0), vec3(0.075, 0.082, 0.075));
  float top  = sdEllipsoid(q - vec3(0.0,  0.045, 0.0), vec3(0.050, 0.055, 0.050));
  float cork = sdCappedCylinder(q - vec3(0.0, 0.105, 0.0), 0.018, 0.020);
  float band = sdTorus(q - vec3(0.0, -0.005, 0.0), vec2(0.044, 0.010));
  return min(smin(smin(bot, top, 0.032), cork, 0.010), band);
}
