// 《西湖躺平中》 Giant cupped lotus leaf bowl + sculpted lotus blossom accent
float mapDiorama(vec3 p) {
  vec3 q = p - vec3(0.0, 0.22, -0.06);
  float dB = length(q) - 1.38;
  if (dB > 0.25) return dB;

  float r = length(q.xz);
  float ang = atan(q.z, q.x);
  // Cupped parabolic leaf bowl with wavy scalloped margin
  float wave = 0.045 * sin(ang * 9.0) * smoothstep(0.35, 1.05, r);
  float bowlY = 0.34 * r * r - 0.22 + wave;
  float shell = abs(q.y - bowlY) - 0.026;
  float edge  = r - (1.06 + 0.055 * sin(ang * 9.0));
  float leaf  = smax(shell, edge, 0.030);
  // Radial leaf veins
  leaf -= 0.006 * abs(cos(ang * 9.0)) * smoothstep(0.15, 0.95, r) * smoothstep(0.06, 0.0, abs(q.y - bowlY));

  // Water ripple plinth underneath
  float water = sdCappedCylinder(p - vec3(0.0, -0.08, 0.0), 0.035, 1.18) - 0.012;
  water += 0.008 * sin(length(p.xz) * 16.0);
  return min(leaf, water);
}
