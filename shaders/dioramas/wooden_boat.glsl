// 《赤壁吹吹风》 Sculpted wooden skiff boat + stylized curling waves
float mapDiorama(vec3 p) {
  vec3 q = p - vec3(0.0, 0.18, 0.02);
  float dB = length(q) - 1.35;
  if (dB > 0.25) return dB;

  // Hull outer & inner carve (curved bow/stern rising along X)
  vec3 hb = q;
  hb.y -= 0.22 * hb.x * hb.x;
  float outerHull = sdEllipsoid(hb - vec3(0.0, 0.02, 0.0), vec3(0.95, 0.32, 0.46));
  float topCut    = hb.y - 0.14;
  outerHull = smax(outerHull, topCut, 0.025);
  float innerCarve = sdEllipsoid(hb - vec3(0.0, 0.10, 0.0), vec3(0.84, 0.28, 0.38));
  float boat = smax(outerHull, -innerCarve, 0.022);

  // Stylized wave base
  float waveBase = sdCappedCylinder(p - vec3(0.0, -0.08, 0.0), 0.05, 1.08) - 0.02;
  waveBase += 0.022 * sin(p.x * 7.0 + p.z * 3.0);
  return min(boat, waveBase);
}
