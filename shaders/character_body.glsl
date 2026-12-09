// =========================================================================
// TORSO (TUNIC, VEST, SASH, POUCH), WIDE SLEEVES & HANDS, TROUSERS & BOOTS
// =========================================================================
float mapTorso(vec3 pSpine, vec3 pRoot, float curBest) {
  float dBound = length(pSpine - vec3(0.0, 0.16, 0.0)) - 0.48;
  if (dBound > curBest + 0.06) return dBound;

  float chest = sdRoundCone(pSpine, vec3(0.0, 0.02, 0.0), vec3(0.0, 0.34, 0.0), 0.215, 0.175);
  float belly = sdEllipsoid(pSpine - vec3(0.0, 0.09, 0.035), vec3(0.205, 0.185, 0.180));
  float neck  = sdCapsule(pSpine, vec3(0.0, 0.34, 0.0), vec3(0.0, 0.45, 0.0), 0.078);
  float torso = smin(chest, belly, 0.065);
  torso = smin(torso, neck, 0.045);

  float skirt = sdRoundCone(pSpine, vec3(0.0, -0.13, 0.0), vec3(0.0, 0.06, 0.0), 0.245, 0.205);
  float drape = 0.006 * sin(atan(pSpine.z, pSpine.x) * 6.0) * smoothstep(0.04, -0.12, pSpine.y);
  skirt += drape;
  torso = smin(torso, skirt, 0.045);

  // Cross-collar
  float col1    = sdCapsule(pSpine, vec3(-0.088, 0.375, 0.095), vec3( 0.075, 0.165, 0.188), 0.022);
  float col2    = sdCapsule(pSpine, vec3( 0.088, 0.375, 0.095), vec3(-0.025, 0.235, 0.172), 0.020);
  float colBack = sdTorus(pSpine - vec3(0.0, 0.365, -0.005), vec2(0.096, 0.018));
  float collar  = smin(min(col1, col2), colBack, 0.015);
  torso = smin(torso, collar, 0.012);

  // Sleeveless open-front vest (Bijia)
  float vestOuter    = sdRoundCone(pSpine, vec3(0.0, -0.15, -0.005), vec3(0.0, 0.345, -0.005), 0.275, 0.208);
  float vestFrontGap = sdRoundBox(pSpine - vec3(0.0, 0.08, 0.22), vec3(0.062, 0.32, 0.18), 0.025);
  float sideSlit     = sdRoundBox(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.26, -0.13, 0.0), vec3(0.06, 0.075, 0.032), 0.012);
  float vest = smax(vestOuter, -vestFrontGap, 0.020);
  vest = smax(vest, -sideSlit, 0.014);
  float vestSh = sdEllipsoid(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.175, 0.325, -0.005), vec3(0.078, 0.065, 0.115));
  vest = smin(vest, vestSh, 0.028);
  torso = smin(torso, vest, 0.014);

  // Vest buttons
  vec3 pBtn = vec3(abs(pSpine.x) - 0.112, pSpine.y, pSpine.z - 0.195);
  float bTop = length(pBtn - vec3(0.0, 0.235, -0.008)) - 0.012;
  float bMid = length(pBtn - vec3(0.0, 0.175,  0.008)) - 0.012;
  float bLow = length(pBtn - vec3(0.0, 0.115,  0.015)) - 0.012;
  torso = smin(torso, min(bTop, min(bMid, bLow)), 0.005);

  // Waist sash & diagonal belt strap
  vec3 pSash = pSpine - vec3(0.0, 0.055, 0.0);
  float sash = sdTorus(vec3(pSash.x * 0.94, pSash.y * 0.62, pSash.z * 1.04), vec2(0.218, 0.048));
  sash += 0.0035 * sin(pSash.y * 95.0);
  float strapY = pSash.y + pSash.x * 0.14;
  float strap  = sdTorus(vec3(pSash.x * 0.93, strapY * 1.1, pSash.z * 1.03), vec2(0.236, 0.015));
  float knot   = sdEllipsoid(pSpine - vec3(0.055, 0.028, 0.242), vec3(0.032, 0.024, 0.024));
  float tail   = sdRoundCone(pSpine, vec3(0.062, 0.020, 0.244), vec3(0.072, -0.105, 0.252), 0.016, 0.013);
  float beltAll = smin(sash, strap, 0.008);
  beltAll = smin(beltAll, min(knot, tail), 0.008);
  torso = smin(torso, beltAll, 0.010);

  // Hip pouch
  vec3 pPouch = pSpine - vec3(0.228, -0.028, 0.138);
  float pouchBody = sdEllipsoid(pPouch - vec3(0.0, -0.045, 0.0), vec3(0.058, 0.068, 0.052));
  float pouchNeck = sdCappedCylinder(pPouch - vec3(0.0, 0.022, 0.0), 0.018, 0.026);
  float pouchTop  = sdEllipsoid(pPouch - vec3(0.0, 0.042, 0.0), vec3(0.036, 0.020, 0.032));
  float pouch = smin(pouchBody, pouchNeck, 0.018);
  pouch = smin(pouch, pouchTop, 0.014);
  torso = smin(torso, pouch, 0.012);

  float pelvis = sdEllipsoid(pRoot - vec3(0.0, -0.04, 0.0), vec3(0.215, 0.125, 0.175));
  torso = smin(torso, pelvis, 0.055);
  return torso;
}

float mapArm(vec3 pUpper, vec3 pFore, float side, float curBest) {
  float dBound = min(
    length(pUpper - vec3(side * 0.10, 0.0, 0.0)) - 0.22,
    length(pFore  - vec3(side * 0.15, 0.0, 0.0)) - 0.28
  );
  if (dBound > curBest + 0.05) return dBound;

  float upperSleeve = sdRoundCone(pUpper, vec3(0.0), vec3(side * 0.19, 0.0, 0.0), 0.072, 0.095);
  float foreSleeve  = sdRoundCone(pFore,  vec3(0.0), vec3(side * 0.16, -0.018, 0.0), 0.095, 0.128);
  float cuffHollow  = sdEllipsoid(pFore - vec3(side * 0.185, -0.012, 0.0), vec3(0.048, 0.095, 0.095));
  foreSleeve = smax(foreSleeve, -cuffHollow, 0.016);
  float sleeve = smin(upperSleeve, foreSleeve, 0.042);

  float wrist = sdCapsule(pFore, vec3(side * 0.11, 0.0, 0.0), vec3(side * 0.215, 0.0, 0.0), 0.042);
  float palm  = sdEllipsoid(pFore - vec3(side * 0.245, -0.004, 0.005), vec3(0.056, 0.044, 0.048));
  float thumb = sdCapsule(pFore, vec3(side * 0.235, -0.010,  0.032), vec3(side * 0.268, -0.022,  0.068), 0.016);
  float f1    = sdCapsule(pFore, vec3(side * 0.275,  0.004,  0.028), vec3(side * 0.322, -0.002,  0.034), 0.014);
  float f2    = sdCapsule(pFore, vec3(side * 0.280,  0.006,  0.008), vec3(side * 0.332, -0.001,  0.010), 0.014);
  float f3    = sdCapsule(pFore, vec3(side * 0.276,  0.004, -0.012), vec3(side * 0.324, -0.003, -0.014), 0.0135);
  float f4    = sdCapsule(pFore, vec3(side * 0.268,  0.000, -0.030), vec3(side * 0.306, -0.006, -0.034), 0.0125);

  float hand = smin(wrist, palm, 0.024);
  hand = smin(hand, thumb, 0.014);
  hand = smin(hand, min(min(f1, f2), min(f3, f4)), 0.012);
  return min(sleeve, hand);
}

float mapLeg(vec3 pThigh, vec3 pShin, float curBest) {
  float dBound = min(
    length(pThigh - vec3(0.0, -0.12, 0.0)) - 0.24,
    length(pShin  - vec3(0.0, -0.15, 0.03)) - 0.26
  );
  if (dBound > curBest + 0.05) return dBound;

  float thighPant = sdRoundCone(pThigh, vec3(0.0, 0.02, 0.0), vec3(0.0, -0.22, 0.0), 0.128, 0.142);
  float pantPuff  = sdEllipsoid(pThigh - vec3(0.0, -0.19, 0.0), vec3(0.145, 0.105, 0.145));
  float fold = 0.004 * sin(atan(pThigh.z, pThigh.x) * 5.0);
  float pants = smin(thighPant, pantPuff, 0.055) + fold;

  float bootShaft = sdRoundCone(pShin, vec3(0.0, -0.02, 0.0), vec3(0.0, -0.24, 0.0), 0.088, 0.082);
  float bootCuff  = sdTorus(pShin - vec3(0.0, -0.028, 0.0), vec2(0.088, 0.016));
  float bootFoot  = sdEllipsoid(pShin - vec3(0.0, -0.245, 0.052), vec3(0.088, 0.062, 0.128));
  float bootSole  = sdEllipsoid(pShin - vec3(0.0, -0.276, 0.054), vec3(0.094, 0.030, 0.136));
  float boot = smin(bootShaft, bootFoot, 0.032);
  boot = smin(boot, bootCuff, 0.010);
  boot = smin(boot, bootSole, 0.008);
  boot = smax(boot, -(pShin.y + 0.30), 0.008);

  return smin(pants, boot, 0.012);
}
