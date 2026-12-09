// =========================================================================
// REFINED SCULPT: LAYERED HANFU TUNIC, BIJIA VEST, PLEATED SASH, HANDS & BOOTS
// =========================================================================
float mapTorso(vec3 pSpine, vec3 pRoot, float curBest) {
  float dBound = length(pSpine - vec3(0.0, 0.16, 0.0)) - 0.50;
  if (dBound > curBest + 0.06) return dBound;

  // Inner chibi torso & neck
  float chest = sdRoundCone(pSpine, vec3(0.0, 0.02, 0.0), vec3(0.0, 0.34, 0.0), 0.212, 0.172);
  float belly = sdEllipsoid(pSpine - vec3(0.0, 0.09, 0.032), vec3(0.200, 0.182, 0.176));
  float neck  = sdCapsule(pSpine, vec3(0.0, 0.34, 0.0), vec3(0.0, 0.45, 0.0), 0.076);
  float torso = smin(chest, belly, 0.065);
  torso = smin(torso, neck, 0.042);

  // Subtle V-neck hollow at upper chest so cross-collar reads as true layered cloth
  float vNeckCut = sdEllipsoid(pSpine - vec3(0.0, 0.335, 0.145), vec3(0.062, 0.072, 0.055));
  torso = smax(torso, -vNeckCut, 0.018);

  // Inner tunic skirt hem with crisp cloth folds
  float skirt = sdRoundCone(pSpine, vec3(0.0, -0.135, 0.0), vec3(0.0, 0.06, 0.0), 0.242, 0.202);
  float drape = 0.007 * sin(atan(pSpine.z, pSpine.x) * 7.0) * smoothstep(0.05, -0.12, pSpine.y);
  skirt += drape;
  torso = smin(torso, skirt, 0.042);

  // ---- Crisp Flat-Beveled Cross-Collar (交领右衽) ----
  float col1    = sdFlatStroke(pSpine, vec3(-0.090, 0.378, 0.096), vec3( 0.076, 0.162, 0.190), 0.026, 0.013);
  float col2    = sdFlatStroke(pSpine, vec3( 0.088, 0.376, 0.092), vec3(-0.026, 0.236, 0.172), 0.023, 0.012);
  float colBack = sdTorus(pSpine - vec3(0.0, 0.368, -0.005), vec2(0.096, 0.017));
  float collar  = smin(min(col1, col2), colBack, 0.014);
  torso = smin(torso, collar, 0.009);

  // ---- Tailored Sleeveless Vest (比甲) with Armhole Cutouts & Lapel Trim ----
  float vestOuter    = sdRoundCone(pSpine, vec3(0.0, -0.155, -0.005), vec3(0.0, 0.348, -0.005), 0.276, 0.210);
  float vestFrontGap = sdRoundBox(pSpine - vec3(0.0, 0.08, 0.225), vec3(0.066, 0.33, 0.18), 0.020);
  float sideSlit     = sdRoundBox(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.26, -0.13, 0.0), vec3(0.06, 0.078, 0.030), 0.010);
  // Crisp armhole cutouts so sleeves visibly emerge from INSIDE the vest!
  float armholeCut   = sdEllipsoid(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.225, 0.295, 0.0), vec3(0.068, 0.105, 0.105));
  float vest = smax(vestOuter, -vestFrontGap, 0.016);
  vest = smax(vest, -sideSlit, 0.012);
  vest = smax(vest, -armholeCut, 0.016);
  float vestSh = sdEllipsoid(vec3(abs(pSpine.x), pSpine.y, pSpine.z) - vec3(0.165, 0.338, -0.005), vec3(0.072, 0.052, 0.108));
  vest = smin(vest, vestSh, 0.024);

  // Raised lapel edge trim along vest front opening
  vec3 pSym = vec3(abs(pSpine.x), pSpine.y, pSpine.z);
  float lapelTrim = sdFlatStroke(pSym, vec3(0.090, 0.335, 0.135), vec3(0.095, -0.145, 0.218), 0.014, 0.009);
  vest = smin(vest, lapelTrim, 0.008);
  torso = smin(torso, vest, 0.010);

  // Chinese frog-knot buttons (盘扣) on vest lapels
  vec3 pBtn = vec3(abs(pSpine.x) - 0.114, pSpine.y, pSpine.z - 0.194);
  float b1 = sdCapsule(pBtn, vec3(-0.015, 0.235, -0.008), vec3(0.014, 0.235, -0.008), 0.009);
  float b2 = sdCapsule(pBtn, vec3(-0.015, 0.175,  0.008), vec3(0.014, 0.175,  0.008), 0.009);
  float b3 = sdCapsule(pBtn, vec3(-0.015, 0.115,  0.015), vec3(0.014, 0.115,  0.015), 0.009);
  torso = smin(torso, min(b1, min(b2, b3)), 0.004);

  // ---- Multi-Fold Waist Sash, Leather Belt & Hanging Ribbon Tails ----
  vec3 pSash = pSpine - vec3(0.0, 0.055, 0.0);
  float sash = sdTorus(vec3(pSash.x * 0.94, pSash.y * 0.58, pSash.z * 1.04), vec2(0.220, 0.050));
  // 3 sculpted horizontal cloth wrap ridges
  sash += 0.005 * sin(pSash.y * 115.0);
  float strapY = pSash.y + pSash.x * 0.13;
  float strap  = sdTorus(vec3(pSash.x * 0.93, strapY * 1.15, pSash.z * 1.03), vec2(0.240, 0.014));
  // Sculpted sash knot + two layered beveled hanging ribbon tails
  float knot  = sdEllipsoid(pSpine - vec3(0.052, 0.030, 0.246), vec3(0.034, 0.025, 0.024));
  float tail1 = sdFlatStroke(pSpine, vec3(0.058, 0.020, 0.248), vec3(0.074, -0.115, 0.256), 0.019, 0.008);
  float tail2 = sdFlatStroke(pSpine, vec3(0.044, 0.022, 0.244), vec3(0.028, -0.095, 0.252), 0.016, 0.007);
  float beltAll = smin(sash, strap, 0.007);
  beltAll = smin(beltAll, min(knot, min(tail1, tail2)), 0.007);
  torso = smin(torso, beltAll, 0.009);

  // ---- Pleated Hip Pouch (香囊/腰包) with Drawstring Tie ----
  vec3 pPouch = pSpine - vec3(0.232, -0.028, 0.140);
  float pAng = atan(pPouch.z, pPouch.x);
  float pouchBody = sdEllipsoid(pPouch - vec3(0.0, -0.046, 0.0), vec3(0.058, 0.068, 0.052));
  pouchBody += 0.003 * sin(pAng * 8.0) * smoothstep(-0.08, 0.01, pPouch.y);
  float pouchCord = sdTorus(pPouch - vec3(0.0, 0.022, 0.0), vec2(0.028, 0.008));
  float pouchTop  = sdEllipsoid(pPouch - vec3(0.0, 0.044, 0.0), vec3(0.038, 0.022, 0.034));
  float pouch = smin(smin(pouchBody, pouchTop, 0.016), pouchCord, 0.006);
  torso = smin(torso, pouch, 0.010);

  float pelvis = sdEllipsoid(pRoot - vec3(0.0, -0.04, 0.0), vec3(0.212, 0.125, 0.175));
  torso = smin(torso, pelvis, 0.052);
  return torso;
}

float mapArm(vec3 pUpper, vec3 pFore, float side, float curBest) {
  float dBound = min(
    length(pUpper - vec3(side * 0.10, 0.0, 0.0)) - 0.23,
    length(pFore  - vec3(side * 0.15, 0.0, 0.0)) - 0.29
  );
  if (dBound > curBest + 0.05) return dBound;

  // Wide layered Hanfu sleeve with soft cloth drapery & rolled cuff hem
  float upperSleeve = sdRoundCone(pUpper, vec3(0.0), vec3(side * 0.19, 0.0, 0.0), 0.070, 0.094);
  float foreSleeve  = sdRoundCone(pFore,  vec3(0.0), vec3(side * 0.165, -0.020, 0.0), 0.094, 0.130);
  // Subtle fabric fold ripples near elbow
  foreSleeve += 0.0035 * sin(pFore.x * 52.0) * smoothstep(0.16, 0.0, abs(pFore.x));
  // Rolled cuff lip at sleeve opening
  float cuffLip = sdTorus(vec3(pFore.y + 0.020, pFore.x - side * 0.162, pFore.z), vec2(0.126, 0.014));
  foreSleeve = smin(foreSleeve, cuffLip, 0.010);
  // Deep sleeve opening hollow so wrist emerges cleanly from inside
  float cuffHollow = sdEllipsoid(pFore - vec3(side * 0.190, -0.014, 0.0), vec3(0.054, 0.098, 0.098));
  foreSleeve = smax(foreSleeve, -cuffHollow, 0.014);
  float sleeve = smin(upperSleeve, foreSleeve, 0.040);

  // Cute plump chibi wrist & naturally relaxed curved 5-fingered hand
  float wrist = sdCapsule(pFore, vec3(side * 0.11, 0.0, 0.0), vec3(side * 0.218, 0.0, 0.0), 0.040);
  float palm  = sdEllipsoid(pFore - vec3(side * 0.248, -0.004, 0.005), vec3(0.055, 0.042, 0.048));
  float thumb = sdCapsule(pFore, vec3(side * 0.236, -0.010,  0.032), vec3(side * 0.270, -0.024,  0.068), 0.0155);
  float f1    = sdCapsule(pFore, vec3(side * 0.278,  0.003,  0.028), vec3(side * 0.324, -0.010,  0.034), 0.0135);
  float f2    = sdCapsule(pFore, vec3(side * 0.283,  0.005,  0.008), vec3(side * 0.334, -0.010,  0.010), 0.0135);
  float f3    = sdCapsule(pFore, vec3(side * 0.279,  0.003, -0.012), vec3(side * 0.326, -0.011, -0.014), 0.0130);
  float f4    = sdCapsule(pFore, vec3(side * 0.270, -0.001, -0.030), vec3(side * 0.308, -0.012, -0.034), 0.0120);

  float hand = smin(wrist, palm, 0.022);
  hand = smin(hand, thumb, 0.013);
  hand = smin(hand, min(min(f1, f2), min(f3, f4)), 0.011);
  return min(sleeve, hand);
}

float mapLeg(vec3 pThigh, vec3 pShin, float curBest) {
  float dBound = min(
    length(pThigh - vec3(0.0, -0.12, 0.0)) - 0.25,
    length(pShin  - vec3(0.0, -0.15, 0.03)) - 0.27
  );
  if (dBound > curBest + 0.05) return dBound;

  // Baggy lantern trousers with gathered tuck-in pleats overhanging boot top
  float thighPant = sdRoundCone(pThigh, vec3(0.0, 0.02, 0.0), vec3(0.0, -0.22, 0.0), 0.128, 0.144);
  float pantPuff  = sdEllipsoid(pThigh - vec3(0.0, -0.195, 0.0), vec3(0.148, 0.102, 0.148));
  float pleat = 0.0055 * sin(atan(pThigh.z, pThigh.x) * 6.0) * smoothstep(-0.04, -0.22, pThigh.y);
  float pants = smin(thighPant, pantPuff, 0.052) + pleat;

  // Cloth wuxia boots: rolled cuff, subtle ankle fold, crisp welt & rounded sole
  float bootShaft = sdRoundCone(pShin, vec3(0.0, -0.02, 0.0), vec3(0.0, -0.24, 0.0), 0.088, 0.082);
  // Subtle ankle cloth crease
  bootShaft += 0.003 * sin(pShin.y * 78.0) * smoothstep(-0.24, -0.10, pShin.y);
  float bootCuff  = sdTorus(pShin - vec3(0.0, -0.026, 0.0), vec2(0.090, 0.017));
  float bootFoot  = sdEllipsoid(pShin - vec3(0.0, -0.242, 0.054), vec3(0.088, 0.060, 0.130));
  // Crisp sole welt groove + thick cream-trim sole platform
  float bootSole  = sdEllipsoid(pShin - vec3(0.0, -0.275, 0.056), vec3(0.096, 0.030, 0.138));
  float boot = smin(bootShaft, bootFoot, 0.030);
  boot = smin(boot, bootCuff, 0.009);
  boot = smin(boot, bootSole, 0.006);
  boot = smax(boot, -(pShin.y + 0.30), 0.007);

  return smin(pants, boot, 0.010);
}
