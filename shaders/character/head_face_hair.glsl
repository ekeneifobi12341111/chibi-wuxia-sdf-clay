// =========================================================================
// HEAD, PARAMETRIC FACIAL EXPRESSIONS (uExpr), LAYERED HAIR & BACK PONYTAIL
// uExpr = (eyeOpen, mouthOpen, browAngry, mouthPout)
// =========================================================================
float mapHeadAndHair(vec3 pHead, float curBest) {
  vec3 q = pHead - vec3(0.0, 0.345, 0.01);

  float dBound = length(q - vec3(0.0, 0.04, -0.02)) - 0.62;
  if (dBound > curBest + 0.06) return dBound;

  vec3 qs = vec3(abs(q.x), q.y, q.z);

  // ---- Sculpted Chibi Head & Plump Cheeks ----
  float skull  = sdEllipsoid(q, vec3(0.335, 0.305, 0.315));
  float cheeks = sdEllipsoid(qs - vec3(0.155, -0.085, 0.125), vec3(0.195, 0.155, 0.195));
  float chin   = sdEllipsoid(q  - vec3(0.0,  -0.175, 0.165), vec3(0.135, 0.088, 0.125));
  float head   = smin(skull, cheeks, 0.105);
  head = smin(head, chin, 0.085);

  // Small round chibi ears with inner hollow
  float earOuter  = sdEllipsoid(qs - vec3(0.352, -0.058, -0.015), vec3(0.062, 0.088, 0.052));
  float earHollow = sdEllipsoid(qs - vec3(0.365, -0.062,  0.018), vec3(0.038, 0.052, 0.036));
  float ear = smax(earOuter, -earHollow, 0.018);
  head = smin(head, ear, 0.028);

  // ---- Parametric Facial Features (Back-half culled) ----
  if (q.z > 0.02) {
    float eyeOpen   = uExpr.x;
    float mouthOpen = uExpr.y;
    float browAngry = uExpr.z;
    float mouthPout = uExpr.w;

    float browSoft = sdEllipsoid(qs - vec3(0.135, 0.005, 0.295), vec3(0.085, 0.052, 0.045));
    head = smax(head, -browSoft * 0.55, 0.055);

    float nose = sdEllipsoid(q - vec3(0.0, -0.042, 0.312), vec3(0.028, 0.021, 0.028));
    head = smin(head, nose, 0.026);

    // Eyes: closed crescent (eyeOpen=0) OR sculpted open anime eyeball (eyeOpen=1)
    vec3 eyeA = vec3(0.072, -0.004 + eyeOpen * 0.018, 0.304);
    vec3 eyeM = vec3(0.145,  0.024 + eyeOpen * 0.032, 0.290);
    vec3 eyeB = vec3(0.214, -0.014 + eyeOpen * 0.010, 0.252);
    float eyeLash  = sdHairLock(qs, eyeA, eyeM, eyeB, 0.010, 0.014, 0.009);
    float eyeFlick = sdRoundCone(qs, eyeB, vec3(0.232, -0.002 + eyeOpen * 0.012, 0.238), 0.0085, 0.003);
    eyeLash = smin(eyeLash, eyeFlick, 0.008);

    if (eyeOpen > 0.25) {
      // Sculpted eye socket + convex eyeball + subtle iris ring
      float eyeSocket = sdEllipsoid(qs - vec3(0.142, 0.002, 0.285), vec3(0.068, 0.058 * eyeOpen, 0.045));
      head = smax(head, -eyeSocket, 0.012);
      float eyeball = sdEllipsoid(qs - vec3(0.142, 0.002, 0.280), vec3(0.058, 0.052 * eyeOpen, 0.042));
      head = smin(head, eyeball, 0.008);
    } else {
      float eyeCrease = sdHairLock(qs, eyeA - vec3(0.0, 0.014, -0.002), eyeM - vec3(0.0, 0.015, -0.002), eyeB - vec3(0.0, 0.013, -0.002), 0.009, 0.010, 0.007);
      head = smax(head, -eyeCrease, 0.008);
    }
    head = smin(head, eyeLash, 0.008);

    float cheekPuff = sdEllipsoid(qs - vec3(0.155, -0.060, 0.268), vec3(0.095, 0.048, 0.055));
    head = smin(head, cheekPuff, 0.042);

    // Eyebrows: parametric furrow (browAngry lowers inner brow and lifts outer brow)
    vec3 brA = vec3(0.046, 0.072 - browAngry * 0.028, 0.314);
    vec3 brM = vec3(0.132, 0.118 - browAngry * 0.006, 0.295);
    vec3 brB = vec3(0.218, 0.112 + browAngry * 0.020, 0.244);
    float brow = sdHairLock(qs, brA, brM, brB, 0.020 + browAngry * 0.004, 0.022, 0.011);
    head = smin(head, brow, 0.009);

    // Mouth: closed smile / open joyful laugh / focused pout
    if (mouthOpen > 0.25) {
      float mCav = sdEllipsoid(q - vec3(0.0, -0.118, 0.312), vec3(0.062, 0.042 * mouthOpen, 0.048));
      // Flatten upper lip of D-shaped laugh
      mCav = smax(mCav, (q.y + 0.095), 0.010);
      head = smax(head, -mCav, 0.008);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.158, 0.300), vec3(0.056, 0.018, 0.024));
      head = smin(head, lowerLip, 0.018);
    } else if (mouthPout > 0.25) {
      vec3 pmA = vec3(-0.048, -0.122, 0.304);
      vec3 pmM = vec3( 0.000, -0.106, 0.315);
      vec3 pmB = vec3( 0.048, -0.122, 0.304);
      float poutGroove = sdHairLock(q, pmA, pmM, pmB, 0.007, 0.008, 0.007);
      head = smax(head, -poutGroove, 0.006);
    } else {
      vec3 smA = vec3(-0.076, -0.104, 0.298);
      vec3 smM = vec3( 0.000, -0.123, 0.313);
      vec3 smB = vec3( 0.076, -0.104, 0.298);
      float smileGroove = sdHairLock(q, smA, smM, smB, 0.007, 0.0085, 0.007);
      head = smax(head, -smileGroove, 0.006);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.140, 0.304), vec3(0.055, 0.018, 0.024));
      head = smin(head, lowerLip, 0.022);
    }
  }

  // ---- Voluminous Spiky-Layered Hair ----
  float hairCap = sdEllipsoid(q - vec3(0.0, 0.068, -0.032), vec3(0.372, 0.332, 0.352));
  float faceCut = sdEllipsoid(q - vec3(0.0, -0.045, 0.225), vec3(0.295, 0.235, 0.235));
  float hair    = smax(hairCap, -faceCut, 0.055);
  float neckCut = sdEllipsoid(q - vec3(0.0, -0.34, 0.08), vec3(0.30, 0.19, 0.28));
  hair = smax(hair, -neckCut, 0.045);

  float b1 = sdHairLock(q, vec3(-0.01, 0.27, 0.21), vec3(-0.04, 0.18, 0.31), vec3(-0.02, 0.08, 0.325), 0.058, 0.040, 0.008);
  float b2 = sdHairLock(q, vec3( 0.02, 0.28, 0.20), vec3( 0.08, 0.19, 0.31), vec3( 0.05, 0.09, 0.328), 0.055, 0.038, 0.008);
  float b3 = sdHairLock(q, vec3(-0.04, 0.28, 0.19), vec3(-0.17, 0.22, 0.28), vec3(-0.26, 0.09, 0.255), 0.062, 0.046, 0.010);
  float b4 = sdHairLock(q, vec3( 0.04, 0.28, 0.19), vec3( 0.18, 0.21, 0.28), vec3( 0.27, 0.08, 0.250), 0.062, 0.046, 0.010);
  hair = smin(hair, b1, 0.035);
  hair = smin(hair, b2, 0.035);
  hair = smin(hair, b3, 0.035);
  hair = smin(hair, b4, 0.035);

  float crest1 = sdHairLock(q, vec3( 0.00, 0.33,  0.04), vec3(-0.14, 0.43,  0.04), vec3(-0.30, 0.42,  0.00), 0.072, 0.048, 0.009);
  float crest2 = sdHairLock(q, vec3( 0.02, 0.33,  0.02), vec3( 0.16, 0.43,  0.01), vec3( 0.33, 0.39, -0.03), 0.070, 0.046, 0.009);
  float crest3 = sdHairLock(q, vec3(-0.02, 0.34, -0.02), vec3( 0.05, 0.46, -0.02), vec3( 0.18, 0.47, -0.06), 0.062, 0.038, 0.007);
  hair = smin(hair, crest1, 0.042);
  hair = smin(hair, crest2, 0.042);
  hair = smin(hair, crest3, 0.040);

  float asym = (q.x >= 0.0) ? 0.012 : -0.010;
  vec3 qh = vec3(abs(q.x), q.y + asym, q.z);
  float s1 = sdHairLock(qh, vec3(0.18, 0.29,  0.06), vec3(0.36,  0.28,  0.01), vec3(0.50,  0.33, -0.05), 0.072, 0.048, 0.009);
  float s2 = sdHairLock(qh, vec3(0.24, 0.18,  0.10), vec3(0.42,  0.14,  0.02), vec3(0.56,  0.20, -0.05), 0.074, 0.048, 0.009);
  float s3 = sdHairLock(qh, vec3(0.27, 0.06,  0.05), vec3(0.43,  0.01, -0.03), vec3(0.54,  0.05, -0.10), 0.068, 0.044, 0.009);
  float s4 = sdHairLock(qh, vec3(0.29, 0.08,  0.16), vec3(0.33, -0.07,  0.15), vec3(0.28, -0.21,  0.12), 0.052, 0.036, 0.008);
  float s5 = sdHairLock(qh, vec3(0.18, 0.24, -0.18), vec3(0.34,  0.10, -0.28), vec3(0.43, -0.06, -0.30), 0.078, 0.054, 0.010);
  float s6 = sdHairLock(qh, vec3(0.14, 0.08, -0.26), vec3(0.24, -0.10, -0.33), vec3(0.26, -0.25, -0.29), 0.074, 0.048, 0.010);
  hair = smin(hair, s1, 0.042);
  hair = smin(hair, s2, 0.042);
  hair = smin(hair, s3, 0.040);
  hair = smin(hair, s4, 0.030);
  hair = smin(hair, s5, 0.045);
  hair = smin(hair, s6, 0.040);

  float bk1 = sdHairLock(q, vec3(0.0, 0.30, -0.14), vec3( 0.00,  0.16, -0.36), vec3( 0.00,  0.02, -0.44), 0.088, 0.062, 0.014);
  float bk2 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3(-0.07, -0.06, -0.37), vec3(-0.08, -0.24, -0.33), 0.080, 0.054, 0.012);
  float bk3 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3( 0.08, -0.06, -0.37), vec3( 0.09, -0.24, -0.33), 0.080, 0.054, 0.012);
  hair = smin(hair, bk1, 0.048);
  hair = smin(hair, bk2, 0.045);
  hair = smin(hair, bk3, 0.045);

  return smin(head, hair, 0.012);
}

float mapPonytail(vec3 pTail, float curBest) {
  float dBound = length(pTail - vec3(0.0, -0.14, -0.08)) - 0.30;
  if (dBound > curBest + 0.05) return dBound;

  vec3 pRing = pTail;
  float tie = sdTorus(vec3(pRing.x, pRing.z * 0.7 + pRing.y * 0.7, pRing.y * 0.7 - pRing.z * 0.7), vec2(0.046, 0.018));

  float tCenter = sdHairLock(pTail, vec3( 0.00,  0.00,  0.00), vec3( 0.00, -0.12, -0.09), vec3( 0.00, -0.29, -0.06), 0.044, 0.066, 0.010);
  float tLeft   = sdHairLock(pTail, vec3(-0.01, -0.01,  0.00), vec3(-0.07, -0.13, -0.07), vec3(-0.10, -0.26, -0.02), 0.036, 0.046, 0.008);
  float tRight  = sdHairLock(pTail, vec3( 0.01, -0.01,  0.00), vec3( 0.07, -0.12, -0.08), vec3( 0.11, -0.25, -0.04), 0.036, 0.046, 0.008);
  float tBack   = sdHairLock(pTail, vec3( 0.00,  0.00, -0.01), vec3( 0.02, -0.10, -0.14), vec3( 0.03, -0.22, -0.17), 0.038, 0.048, 0.008);

  float tail = smin(tCenter, tLeft, 0.026);
  tail = smin(tail, tRight, 0.026);
  tail = smin(tail, tBack, 0.026);
  return smin(tail, tie, 0.010);
}
