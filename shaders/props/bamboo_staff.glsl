// Socket: L_Forearm (Bone 5) — Tall segmented bamboo walking staff
float mapProp_bamboo_staff(vec3 pFore, float curBest) {
  vec3 q = pFore - vec3(0.30, 0.0, 0.02);
  float dB = length(q - vec3(0.0, -0.20, 0.0)) - 1.05;
  if (dB > curBest + 0.05) return dB;

  float shaft = sdCapsule(q, vec3(0.0, -0.95, 0.0), vec3(0.0, 0.32, 0.0), 0.024);
  // Bamboo node rings every 0.24 units
  float yNode = abs(fract(q.y * 4.2) - 0.5);
  float nodeBump = 0.006 * smoothstep(0.09, 0.0, yNode);
  return shaft - nodeBump;
}
