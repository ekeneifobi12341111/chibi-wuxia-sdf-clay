float mapDiorama(vec3 p) {
  float pTop  = sdCappedCylinder(p - vec3(0.0, -0.045, 0.0), 0.042, 0.68) - 0.008;
  float pBase = sdCappedCylinder(p - vec3(0.0, -0.105, 0.0), 0.042, 0.74) - 0.008;
  return smin(pTop, pBase, 0.015);
}
