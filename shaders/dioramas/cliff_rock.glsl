// 《庐山来都来了》 Sculpted terraced summit rock outcrop
float mapDiorama(vec3 p) {
  float dB = length(p - vec3(0.0, -0.05, 0.0)) - 1.15;
  if (dB > 0.25) return dB;

  // Main summit boulder + raised step for hero foot
  float mainRock = sdRoundBox(p - vec3(0.0, -0.22, 0.0), vec3(0.68, 0.22, 0.56), 0.09);
  float stepRock = sdRoundBox(p - vec3(0.18, -0.02, 0.16), vec3(0.24, 0.14, 0.24), 0.06);
  float sideRock = sdRoundBox(p - vec3(-0.36, -0.14, -0.18), vec3(0.32, 0.18, 0.30), 0.07);
  float rock = smin(mainRock, stepRock, 0.06);
  rock = smin(rock, sideRock, 0.07);
  // Subtle faceted rock chisel striations
  rock += 0.012 * sin(p.x * 11.0) * cos(p.z * 9.0) * sin(p.y * 14.0);
  return rock;
}
