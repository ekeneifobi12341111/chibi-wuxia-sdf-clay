// Socket: Spine (Bone 1) — Giant carved Mid-Autumn mooncake hugged in front
float mapProp_mooncake(vec3 pSpine, float curBest) {
  vec3 q = pSpine - vec3(0.0, 0.16, 0.34);
  q.yz = rot2(1.42) * q.yz;
  float dB = length(q) - 0.34;
  if (dB > curBest + 0.05) return dB;

  float ang = atan(q.z, q.x);
  float r = length(q.xz);
  // Scalloped 12-lobe mooncake perimeter
  float scallop = 0.016 * cos(ang * 12.0);
  float cake = sdCappedCylinder(q, 0.065, 0.225 + scallop) - 0.018;
  // Carved floral relief on top face
  float rimRing = sdTorus(q - vec3(0.0, 0.072, 0.0), vec2(0.165, 0.011));
  float petal   = 0.008 * smoothstep(0.04, 0.15, r) * smoothstep(0.17, 0.12, r) * cos(ang * 8.0);
  float center  = length(q - vec3(0.0, 0.072, 0.0)) - 0.032;
  return min(smin(cake - petal * smoothstep(0.04, 0.08, q.y), rimRing, 0.008), center);
}
