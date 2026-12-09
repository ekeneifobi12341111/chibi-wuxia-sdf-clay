// =========================================================================
// MASTER SCULPT PASS 2: GARAGE-KIT LAYERED HANFU, BIJIA VEST, HANDS & BOOTS
// =========================================================================
float mapTorso(vec3 pSpine, vec3 pRoot, float curBest) {
  // Unconditional conservative bound: curBest is 1e5 on the first call, so the
  // old curBest-relative test never fired and the full ~45-primitive torso stack
  // ran on every march step.
  float dBound = length(pSpine - vec3(0.0, 0.16, 0.0)) - 0.50;
  if (dBound > 0.06) return dBound;

  // Inner chibi torso & neck with clean collar-neck separation recess
  float chest = sdRoundCone(pSpine, vec3(0.0, 0.02, 0.0), vec3(0.0, 0.34, 0.0), 0.210, 0.170);
  float belly = sdEllipsoid(pSpine - vec3(0.0, 0.09, 0.032), vec3(0.198, 0.180, 0.174));
  float neck  = sdCapsule(pSpine, vec3(0.0, 0.34, 0.0), vec3(0.0, 0.45, 0.0), 0.074);
  float torso = smin(chest, belly, 0.062);
  torso = smin(torso, neck, 0.038);

  // Crisp V-neck skin cavity so cross-collar reads as true separate cloth layer
  float vNeckCut = sdEllipsoid(pSpine - vec3(0.0, 0.338, 0.145), vec3(0.064, 0.074, 0.056));
  torso = smax(torso, -vNeckCut, 0.014);

  // Inner tunic skirt hem with organic cloth folds
  float skirt = sdRoundCone(pSpine, vec3(0.0, -0.138, 0.0), vec3(0.0, 0.06, 0.0), 0.242, 0.200);
  float drape = 0.0075 * sin(atan(pSpine.z, pSpine.x) * 7.0) * smoothstep(0.05, -0.13, pSpine.y);
  skirt += drape;
  torso = smin(torso, skirt, 0.038);

  // ---- Crisp Double-Edged Cross-Collar (交领右衽) ----
  float col1    = sdTaperedStroke(pSpine, vec3(-0.090, 0.378, 0.098), vec3( 0.078, 0.160, 0.192), 0.025, 0.028, 0.013);
  float col2    = sdTaperedStroke(pSpine, vec3( 0.088, 0.376, 0.092), vec3(-0.028, 0.236, 0.174), 0.022, 0.024, 0.012);
  float colBack = sdTorus(pSpine - vec3(0.0, 0.368, -0.005), vec2(0.096, 0.017));
  float collar  = smin(min(col1, col2), colBack, 0.012);
  torso = smin(torso, collar, 0.007);

  // ---- Tailored Sleeveless Vest (比甲) with Armholes, Hem Piping & Back Seam ----
  float vestOuter    = sdRoundCone(pSpine, vec3(0.0, -0.158, -0.005), vec3(0.0, 0.348, -0.005), 0.278, 0.210);
  float vestFrontGap = sdRoundBox(pSpine - vec3(0.0, 0.08, 0.226), vec3(0.068, 0.335, 0.18), 0.018);
  float sideSlit     = sdRoundBox(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.26, -0.13, 0.0), vec3(0.06, 0.082, 0.028), 0.009);
  float armholeCut   = sdEllipsoid(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.228, 0.295, 0.0), vec3(0.070, 0.108, 0.108));
  float vest = smax(vestOuter, -vestFrontGap, 0.014);
  vest = smax(vest, -sideSlit, 0.010);
  vest = smax(vest, -armholeCut, 0.014);
  // Subtle vertical center-back tailoring seam groove
  float backSeam = sdCapsule(pSpine, vec3(0.0, 0.32, -0.212), vec3(0.0, -0.14, -0.276), 0.008);
  vest = smax(vest, -backSeam, 0.006);

  float vestSh = sdEllipsoid(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.165, 0.338, -0.005), vec3(0.072, 0.052, 0.108));
  vest = smin(vest, vestSh, 0.022);

  // Raised lapel edge piping + bottom hem piping
  vec3 pSym = vec3(abs(pSpine.x), pSpine.y, pSpine.z);
  float lapelTrim = sdFlatStroke(pSym, vec3(0.090, 0.336, 0.136), vec3(0.096, -0.148, 0.220), 0.014, 0.0085);
  float hemTrim   = sdTorus(pSpine - vec3(0.0, -0.152, -0.005), vec2(0.276, 0.011));
  hemTrim = smax(hemTrim, -vestFrontGap, 0.010);
  hemTrim = smax(hemTrim, -sideSlit, 0.008);
  vest = smin(smin(vest, lapelTrim, 0.007), hemTrim, 0.007);
  torso = smin(torso, vest, 0.008);

  // Chinese frog-knot buttons (盘扣环 + 盘扣结)
  vec3 pBtn = vec3(abs(pSpine.x) - 0.114, pSpine.y, pSpine.z - 0.196);
  float b1 = min(sdCapsule(pBtn, vec3(-0.016, 0.235, -0.008), vec3(0.014, 0.235, -0.008), 0.0075), length(pBtn - vec3(-0.014, 0.235, -0.002)) - 0.011);
  float b2 = min(sdCapsule(pBtn, vec3(-0.016, 0.175,  0.008), vec3(0.014, 0.175,  0.008), 0.0075), length(pBtn - vec3(-0.014, 0.175,  0.014)) - 0.011);
  float b3 = min(sdCapsule(pBtn, vec3(-0.016, 0.115,  0.015), vec3(0.014, 0.115,  0.015), 0.0075), length(pBtn - vec3(-0.014, 0.115,  0.021)) - 0.011);
  torso = smin(torso, min(b1, min(b2, b3)), 0.0035);

  // ---- Multi-Fold Waist Sash, Buckled Leather Belt & Billowing Ribbon Tails ----
  vec3 pSash = pSpine - vec3(0.0, 0.055, 0.0);
  float sash = sdTorus(vec3(pSash.x * 0.94, pSash.y * 0.58, pSash.z * 1.04), vec2(0.222, 0.050));
  sash += 0.0055 * sin(pSash.y * 118.0);
  float strapY = pSash.y + pSash.x * 0.13;
  float strap  = sdTorus(vec3(pSash.x * 0.93, strapY * 1.15, pSash.z * 1.03), vec2(0.242, 0.014));
  // Belt buckle clasp + double-loop knot + beveled hanging sash ribbons
  float buckle = sdRoundBox(pSpine - vec3(-0.035, 0.060, 0.246), vec3(0.024, 0.020, 0.012), 0.005);
  float knot   = sdEllipsoid(pSpine - vec3(0.054, 0.030, 0.248), vec3(0.035, 0.026, 0.024));
  float tail1  = sdTaperedStroke(pSpine, vec3(0.058, 0.020, 0.250), vec3(0.076, -0.122, 0.260), 0.018, 0.023, 0.0075);
  float tail2  = sdTaperedStroke(pSpine, vec3(0.044, 0.022, 0.246), vec3(0.026, -0.100, 0.254), 0.015, 0.019, 0.0070);
  float beltAll = smin(sash, strap, 0.006);
  beltAll = smin(beltAll, min(buckle, min(knot, min(tail1, tail2))), 0.006);
  torso = smin(torso, beltAll, 0.008);

  // ---- Pleated Hip Pouch (香囊/腰包) with Drawstring Cord ----
  vec3 pPouch = pSpine - vec3(0.234, -0.028, 0.142);
  float pAng = atan(pPouch.z, pPouch.x);
  float pouchBody = sdEllipsoid(pPouch - vec3(0.0, -0.046, 0.0), vec3(0.058, 0.068, 0.052));
  pouchBody += 0.0035 * sin(pAng * 8.0) * smoothstep(-0.08, 0.01, pPouch.y);
  float pouchCord = sdTorus(pPouch - vec3(0.0, 0.022, 0.0), vec2(0.028, 0.008));
  float pouchTop  = sdEllipsoid(pPouch - vec3(0.0, 0.044, 0.0), vec3(0.038, 0.022, 0.034));
  float pouch = smin(smin(pouchBody, pouchTop, 0.015), pouchCord, 0.005);
  torso = smin(torso, pouch, 0.009);

  float pelvis = sdEllipsoid(pRoot - vec3(0.0, -0.04, 0.0), vec3(0.212, 0.125, 0.175));
  torso = smin(torso, pelvis, 0.050);
  return torso;
}

float mapArm(vec3 pUpper, vec3 pFore, float side, float curBest) {
  float dBound = min(
    length(pUpper - vec3(side * 0.10, 0.0, 0.0)) - 0.24,
    length(pFore  - vec3(side * 0.15, 0.0, 0.0)) - 0.30
  );
  if (dBound > 0.05) return dBound;

  // Wide Hanfu sleeve with natural gravity drape & rolled cuff lip
  float upperSleeve = sdRoundCone(pUpper, vec3(0.0), vec3(side * 0.19, 0.0, 0.0), 0.070, 0.095);
  // Subtle lower gravity-drape fullness on forearm bell-sleeve
  vec3 pf = pFore;
  float foreSleeve = sdRoundCone(pf, vec3(0.0), vec3(side * 0.165, -0.024, 0.0), 0.095, 0.132);
  foreSleeve += 0.004 * sin(pf.x * 54.0 + pf.z * 8.0) * smoothstep(0.16, 0.0, abs(pf.x));
  float cuffLip = sdTorus(vec3(pf.y + 0.024, pf.x - side * 0.164, pf.z), vec2(0.128, 0.014));
  foreSleeve = smin(foreSleeve, cuffLip, 0.009);
  float cuffHollow = sdEllipsoid(pf - vec3(side * 0.192, -0.016, 0.0), vec3(0.056, 0.100, 0.100));
  foreSleeve = smax(foreSleeve, -cuffHollow, 0.013);
  float sleeve = smin(upperSleeve, foreSleeve, 0.038);

  // Plump chibi wrist, palm pad & naturally tapered curved 5-fingered hand
  float wrist = sdCapsule(pf, vec3(side * 0.11, 0.0, 0.0), vec3(side * 0.218, 0.0, 0.0), 0.039);
  float palm  = sdEllipsoid(pf - vec3(side * 0.248, -0.005, 0.005), vec3(0.054, 0.041, 0.047));
  float thumbPad = sdEllipsoid(pf - vec3(side * 0.242, -0.014, 0.028), vec3(0.030, 0.022, 0.024));
  float thumb = sdRoundCone(pf, vec3(side * 0.238, -0.012,  0.034), vec3(side * 0.272, -0.026,  0.070), 0.0165, 0.0125);
  float f1    = sdRoundCone(pf, vec3(side * 0.278,  0.003,  0.028), vec3(side * 0.324, -0.012,  0.034), 0.0145, 0.0105);
  float f2    = sdRoundCone(pf, vec3(side * 0.283,  0.005,  0.008), vec3(side * 0.335, -0.012,  0.010), 0.0145, 0.0105);
  float f3    = sdRoundCone(pf, vec3(side * 0.279,  0.003, -0.012), vec3(side * 0.327, -0.013, -0.014), 0.0140, 0.0100);
  float f4    = sdRoundCone(pf, vec3(side * 0.270, -0.001, -0.030), vec3(side * 0.308, -0.014, -0.034), 0.0130, 0.0092);

  float hand = smin(smin(wrist, palm, 0.020), thumbPad, 0.016);
  hand = smin(hand, thumb, 0.012);
  hand = smin(hand, min(min(f1, f2), min(f3, f4)), 0.010);
  return min(sleeve, hand);
}

float mapLeg(vec3 pThigh, vec3 pShin, float curBest) {
  float dBound = min(
    length(pThigh - vec3(0.0, -0.12, 0.0)) - 0.26,
    length(pShin  - vec3(0.0, -0.15, 0.03)) - 0.27
  );
  if (dBound > 0.05) return dBound;

  // Baggy lantern trousers ballooning over boot top with gathered tuck-in pleats
  float thighPant = sdRoundCone(pThigh, vec3(0.0, 0.02, 0.0), vec3(0.0, -0.22, 0.0), 0.128, 0.146);
  float pantPuff  = sdEllipsoid(pThigh - vec3(0.0, -0.198, 0.0), vec3(0.150, 0.100, 0.150));
  float pleat = 0.006 * sin(atan(pThigh.z, pThigh.x) * 6.0) * smoothstep(-0.04, -0.22, pThigh.y);
  float pants = smin(thighPant, pantPuff, 0.050) + pleat;

  // Wuxia cloth boots: rolled cuff, front vamp seam, ankle folds, heel cap & sole welt
  float bootShaft = sdRoundCone(pShin, vec3(0.0, -0.02, 0.0), vec3(0.0, -0.24, 0.0), 0.088, 0.082);
  bootShaft += 0.0032 * sin(pShin.y * 82.0) * smoothstep(-0.24, -0.09, pShin.y);
  float bootCuff  = sdTorus(pShin - vec3(0.0, -0.025, 0.0), vec2(0.092, 0.017));
  float vampSeam  = sdCapsule(pShin, vec3(0.0, -0.035, 0.088), vec3(0.0, -0.215, 0.098), 0.007);
  float bootFoot  = sdEllipsoid(pShin - vec3(0.0, -0.242, 0.055), vec3(0.088, 0.060, 0.132));
  float heelCap   = sdEllipsoid(pShin - vec3(0.0, -0.242, -0.058), vec3(0.084, 0.048, 0.046));
  float bootSole  = sdEllipsoid(pShin - vec3(0.0, -0.275, 0.056), vec3(0.097, 0.030, 0.140));
  float boot = smin(smin(bootShaft, bootFoot, 0.028), heelCap, 0.016);
  boot = smin(boot, vampSeam, 0.005);
  boot = smin(boot, bootCuff, 0.008);
  boot = smin(boot, bootSole, 0.005);
  boot = smax(boot, -(pShin.y + 0.30), 0.006);

  return smin(pants, boot, 0.009);
}
