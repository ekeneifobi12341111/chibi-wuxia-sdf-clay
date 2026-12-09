// Socket: L_Forearm (Bone 5) — Open Chinese folding fan held in left hand
float mapProp_folding_fan(vec3 pFore, float curBest) {
  vec3 q = pFore - vec3(0.32, 0.02, 0.02);
  q.xy = rot2(-0.25) * q.xy;
  float dB = length(q - vec3(0.18, 0.0, 0.0)) - 0.44;
  if (dB > curBest + 0.05) return dB;

  float r = length(q.xy);
  float ang = atan(q.y, q.x);
  // Fan sector between -1.05 and +1.05 rad, radius 0.14 .. 0.39
  float pleats = 0.006 * sin(ang * 18.0);
  float leaf = max(abs(q.z - pleats) - 0.008, max(r - 0.39, 0.13 - r));
  leaf = smax(leaf, abs(ang) - 1.02, 0.018);
  // Outer bamboo guard sticks
  float stick1 = sdCapsule(q, vec3(0.0), vec3(cos(1.02), sin(1.02), 0.0) * 0.40, 0.013);
  float stick2 = sdCapsule(q, vec3(0.0), vec3(cos(-1.02), sin(-1.02), 0.0) * 0.40, 0.013);
  float pivot  = length(q) - 0.022;
  return min(leaf, min(pivot, min(stick1, stick2)));
}
