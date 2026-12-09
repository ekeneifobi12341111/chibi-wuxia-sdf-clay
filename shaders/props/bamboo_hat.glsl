// Socket: Head bone (Bone 2) — Wide woven bamboo hat tilted jauntily back
float mapProp_bamboo_hat(vec3 pHead, float curBest) {
  vec3 q = pHead - vec3(0.0, 0.67, -0.10);
  q.yz = rot2(-0.34) * q.yz;
  float dB = length(q) - 0.72;
  if (dB > curBest + 0.05) return dB;

  float r = length(q.xz);
  // Conical woven dome with gently drooping rim
  float coneH = 0.24 - r * 0.42 - 0.04 * r * r;
  float shell = abs(q.y - coneH) - 0.020;
  float rim   = r - 0.62;
  float hat   = smax(shell, rim, 0.022);
  // Crown knob & woven rim ring
  float knob  = sdEllipsoid(q - vec3(0.0, 0.24, 0.0), vec3(0.085, 0.045, 0.085));
  float rimT  = sdTorus(q - vec3(0.0, -0.035, 0.0), vec2(0.615, 0.020));
  // Subtle concentric bamboo weave grooves
  hat += 0.0025 * sin(r * 75.0);
  return smin(smin(hat, knob, 0.025), rimT, 0.015);
}
