// =========================================================================
// REFINED SCULPT: CHIBI HEAD, EXPRESSIVE FACE, LAYERED HAIR & BRAIDED PLAIT
// uExpr = (eyeOpen, mouthOpen, browAngry, mouthPout)
// =========================================================================
float mapHeadAndHair(vec3 pHead, float curBest) {
  vec3 q = pHead - vec3(0.0, 0.345, 0.01);

  float dBound = length(q - vec3(0.0, 0.04, -0.02)) - 0.64;
  if (dBound > curBest + 0.06) return dBound;

  vec3 qs = vec3(abs(q.x), q.y, q.z);

  // ---- 1A. Mochi-Soft Chibi Cranium, Cheekbones & Jawline ----
  float skull  = sdEllipsoid(q - vec3(0.0, 0.015, -0.005), vec3(0.328, 0.298, 0.312));
  // Lower outer plump cheeks (signature wide Q-version silhouette)
  float cheeks = sdEllipsoid(qs - vec3(0.162, -0.088, 0.128), vec3(0.192, 0.150, 0.192));
  // Gentle zygomatic (upper cheek) fullness catching studio light
  float upperCh = sdEllipsoid(qs - vec3(0.152, -0.046, 0.215), vec3(0.115, 0.072, 0.098));
  float chin    = sdEllipsoid(q  - vec3(0.0,  -0.172, 0.168), vec3(0.128, 0.082, 0.120));
  float head    = smin(skull, cheeks, 0.112);
  head = smin(head, upperCh, 0.065);
  head = smin(head, chin, 0.082);

  // ---- 1B. Sculpted Ears (Helix Rim + Concha Hollow + Tragus) ----
  float earBase   = sdEllipsoid(qs - vec3(0.348, -0.056, -0.012), vec3(0.058, 0.088, 0.050));
  float earHollow = sdEllipsoid(qs - vec3(0.358, -0.058,  0.022), vec3(0.036, 0.056, 0.034));
  float earHelix  = sdTorus(vec3(qs.y + 0.056, qs.x - 0.352, qs.z + 0.008), vec2(0.052, 0.013));
  float earTragus = length(qs - vec3(0.335, -0.072, 0.026)) - 0.016;
  float ear = smax(earBase, -earHollow, 0.016);
  ear = smin(ear, earHelix, 0.014);
  ear = smin(ear, earTragus, 0.012);
  head = smin(head, ear, 0.026);

  // ---- 1C. Parametric Facial Features (Culled on back half) ----
  if (q.z > 0.03) {
    float eyeOpen   = uExpr.x;
    float mouthOpen = uExpr.y;
    float browAngry = uExpr.z;
    float mouthPout = uExpr.w;

    // Subtle orbital softness around eyes
    float orbit = sdEllipsoid(qs - vec3(0.138, 0.004, 0.292), vec3(0.082, 0.048, 0.042));
    head = smax(head, -orbit * 0.50, 0.052);

    // Delicate upturned chibi button nose + subtle nose bridge
    float noseBridge = sdCapsule(q, vec3(0.0, -0.008, 0.306), vec3(0.0, -0.040, 0.314), 0.014);
    float noseTip    = sdEllipsoid(q - vec3(0.0, -0.044, 0.316), vec3(0.024, 0.017, 0.024));
    head = smin(head, smin(noseBridge, noseTip, 0.016), 0.024);

    // Eyes: Crisp Crescent Lash Ribbon (closed) OR Sculpted Anime Eyeball + Iris (open)
    vec3 eyeA = vec3(0.072, -0.006 + eyeOpen * 0.018, 0.304);
    vec3 eyeM = vec3(0.144,  0.023 + eyeOpen * 0.032, 0.292);
    vec3 eyeB = vec3(0.212, -0.013 + eyeOpen * 0.010, 0.252);
    float lash1 = sdFlatStroke(qs, eyeA, eyeM, 0.0125, 0.0065);
    float lash2 = sdFlatStroke(qs, eyeM, eyeB, 0.0115, 0.0065);
    float eyeFlick = sdRoundCone(qs, eyeB, vec3(0.232, 0.001 + eyeOpen * 0.012, 0.236), 0.008, 0.0025);
    float eyeLash = smin(smin(lash1, lash2, 0.012), eyeFlick, 0.007);

    if (eyeOpen > 0.25) {
      float eyeSocket = sdEllipsoid(qs - vec3(0.142, 0.002, 0.285), vec3(0.068, 0.058 * eyeOpen, 0.046));
      head = smax(head, -eyeSocket, 0.010);
      float eyeball = sdEllipsoid(qs - vec3(0.142, 0.002, 0.281), vec3(0.058, 0.052 * eyeOpen, 0.042));
      // Subtle sculpted iris ring + pupil dimple so white clay eyes look alive
      float irisRing = sdTorus(vec3(qs.x - 0.140, qs.z - 0.318, qs.y - 0.002), vec2(0.028, 0.004));
      float catchLight = length(qs - vec3(0.126, 0.016, 0.320)) - 0.009;
      eyeball = smax(eyeball, -irisRing, 0.004);
      eyeball = smin(eyeball, catchLight, 0.004);
      head = smin(head, eyeball, 0.007);
    } else {
      // Delicate eyelid crease right under lash + subtle upper eyelid fold
      float eyeCrease = sdFlatStroke(qs, eyeA - vec3(0.0, 0.013, 0.0), eyeB - vec3(0.0, 0.012, 0.0), 0.008, 0.005);
      head = smax(head, -eyeCrease, 0.007);
    }
    head = smin(head, eyeLash, 0.006);

    // Bold, clean flat-beveled brush eyebrows (hugging brow bone, not round worms!)
    vec3 brA = vec3(0.044, 0.072 - browAngry * 0.028, 0.311);
    vec3 brM = vec3(0.130, 0.116 - browAngry * 0.006, 0.296);
    vec3 brB = vec3(0.216, 0.110 + browAngry * 0.020, 0.244);
    float bSeg1 = sdFlatStroke(qs, brA, brM, 0.021 + browAngry * 0.003, 0.009);
    float bSeg2 = sdFlatStroke(qs, brM, brB, 0.015, 0.008);
    float brow  = smin(bSeg1, bSeg2, 0.014);
    head = smin(head, brow, 0.008);

    // Mouth: sculpted smile / open D-laugh / focused pout with cheek dimples
    if (mouthOpen > 0.25) {
      float mCav = sdEllipsoid(q - vec3(0.0, -0.118, 0.312), vec3(0.062, 0.044 * mouthOpen, 0.048));
      mCav = smax(mCav, (q.y + 0.094), 0.009);
      head = smax(head, -mCav, 0.007);
      // Cute tongue cushion inside open laugh
      float tongue = sdEllipsoid(q - vec3(0.0, -0.145, 0.295), vec3(0.036, 0.018, 0.026));
      head = smin(head, tongue, 0.008);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.160, 0.298), vec3(0.056, 0.017, 0.022));
      head = smin(head, lowerLip, 0.016);
    } else if (mouthPout > 0.25) {
      float p1 = sdFlatStroke(q, vec3(-0.046, -0.122, 0.304), vec3(0.0, -0.106, 0.315), 0.0065, 0.005);
      float p2 = sdFlatStroke(q, vec3(0.0, -0.106, 0.315), vec3(0.046, -0.122, 0.304), 0.0065, 0.005);
      head = smax(head, -smin(p1, p2, 0.008), 0.005);
    } else {
      float s1 = sdFlatStroke(q, vec3(-0.074, -0.102, 0.298), vec3(0.0, -0.122, 0.314), 0.0065, 0.005);
      float s2 = sdFlatStroke(q, vec3(0.0, -0.122, 0.314), vec3(0.074, -0.102, 0.298), 0.0065, 0.005);
      float dimple = length(qs - vec3(0.078, -0.098, 0.295)) - 0.009;
      head = smax(head, -min(smin(s1, s2, 0.009), dimple), 0.005);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.138, 0.304), vec3(0.052, 0.016, 0.022));
      head = smin(head, lowerLip, 0.020);
    }
  }

  // ---- 1D. Sculpted Voluminous Spiky-Layered Hair ----
  float hairCap = sdEllipsoid(q - vec3(0.0, 0.070, -0.032), vec3(0.370, 0.330, 0.350));
  float faceCut = sdEllipsoid(q - vec3(0.0, -0.046, 0.228), vec3(0.292, 0.232, 0.232));
  float hair    = smax(hairCap, -faceCut, 0.052);
  float neckCut = sdEllipsoid(q - vec3(0.0, -0.34, 0.08), vec3(0.30, 0.19, 0.28));
  hair = smax(hair, -neckCut, 0.042);

  // Sculpted central crown parting groove (中分发旋)
  float partGroove = sdCapsule(q, vec3(0.0, 0.28, 0.22), vec3(0.0, 0.39, 0.02), 0.026);
  hair = smax(hair, -partGroove, 0.022);

  // Forehead bangs (asymmetric natural layered flow)
  float b1 = sdHairLock(q, vec3(-0.01, 0.27, 0.21), vec3(-0.04, 0.18, 0.31), vec3(-0.02, 0.08, 0.326), 0.056, 0.038, 0.007);
  float b2 = sdHairLock(q, vec3( 0.02, 0.28, 0.20), vec3( 0.08, 0.19, 0.31), vec3( 0.05, 0.09, 0.328), 0.052, 0.036, 0.007);
  float b3 = sdHairLock(q, vec3(-0.04, 0.28, 0.19), vec3(-0.17, 0.22, 0.28), vec3(-0.26, 0.09, 0.256), 0.060, 0.044, 0.009);
  float b4 = sdHairLock(q, vec3( 0.04, 0.28, 0.19), vec3( 0.18, 0.21, 0.28), vec3( 0.27, 0.08, 0.252), 0.060, 0.044, 0.009);
  // Secondary temple wispy strands
  float b5 = sdHairLock(q, vec3(-0.18, 0.22, 0.24), vec3(-0.28, 0.12, 0.22), vec3(-0.33, -0.02, 0.18), 0.038, 0.026, 0.006);
  float b6 = sdHairLock(q, vec3( 0.18, 0.22, 0.24), vec3( 0.28, 0.12, 0.22), vec3( 0.33, -0.02, 0.18), 0.038, 0.026, 0.006);
  hair = smin(hair, b1, 0.030);
  hair = smin(hair, b2, 0.030);
  hair = smin(hair, b3, 0.032);
  hair = smin(hair, b4, 0.032);
  hair = smin(hair, b5, 0.024);
  hair = smin(hair, b6, 0.024);

  // Crown sweeping crest locks
  float crest1 = sdHairLock(q, vec3( 0.00, 0.33,  0.04), vec3(-0.14, 0.43,  0.04), vec3(-0.31, 0.42,  0.00), 0.070, 0.046, 0.008);
  float crest2 = sdHairLock(q, vec3( 0.02, 0.33,  0.02), vec3( 0.16, 0.43,  0.01), vec3( 0.34, 0.39, -0.03), 0.068, 0.044, 0.008);
  float crest3 = sdHairLock(q, vec3(-0.02, 0.34, -0.02), vec3( 0.05, 0.46, -0.02), vec3( 0.19, 0.47, -0.06), 0.060, 0.036, 0.006);
  hair = smin(hair, crest1, 0.038);
  hair = smin(hair, crest2, 0.038);
  hair = smin(hair, crest3, 0.036);

  // Layered side flares (organic L/R asymmetry)
  float asym = (q.x >= 0.0) ? 0.012 : -0.010;
  vec3 qh = vec3(abs(q.x), q.y + asym, q.z);
  float s1 = sdHairLock(qh, vec3(0.18, 0.29,  0.06), vec3(0.36,  0.28,  0.01), vec3(0.51,  0.33, -0.05), 0.070, 0.046, 0.008);
  float s2 = sdHairLock(qh, vec3(0.24, 0.18,  0.10), vec3(0.42,  0.14,  0.02), vec3(0.56,  0.20, -0.05), 0.072, 0.046, 0.008);
  float s3 = sdHairLock(qh, vec3(0.27, 0.06,  0.05), vec3(0.43,  0.01, -0.03), vec3(0.54,  0.05, -0.10), 0.066, 0.042, 0.008);
  float s4 = sdHairLock(qh, vec3(0.29, 0.08,  0.16), vec3(0.33, -0.07,  0.15), vec3(0.28, -0.21,  0.12), 0.048, 0.034, 0.007);
  float s5 = sdHairLock(qh, vec3(0.18, 0.24, -0.18), vec3(0.34,  0.10, -0.28), vec3(0.43, -0.06, -0.30), 0.074, 0.050, 0.009);
  float s6 = sdHairLock(qh, vec3(0.14, 0.08, -0.26), vec3(0.24, -0.10, -0.33), vec3(0.26, -0.25, -0.29), 0.070, 0.044, 0.009);
  hair = smin(hair, s1, 0.038);
  hair = smin(hair, s2, 0.038);
  hair = smin(hair, s3, 0.036);
  hair = smin(hair, s4, 0.026);
  hair = smin(hair, s5, 0.042);
  hair = smin(hair, s6, 0.036);

  // Back crown & nape locks
  float bk1 = sdHairLock(q, vec3(0.0, 0.30, -0.14), vec3( 0.00,  0.16, -0.36), vec3( 0.00,  0.02, -0.44), 0.084, 0.058, 0.012);
  float bk2 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3(-0.07, -0.06, -0.37), vec3(-0.08, -0.24, -0.33), 0.076, 0.050, 0.010);
  float bk3 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3( 0.08, -0.06, -0.37), vec3( 0.09, -0.24, -0.33), 0.076, 0.050, 0.010);
  hair = smin(hair, bk1, 0.044);
  hair = smin(hair, bk2, 0.040);
  hair = smin(hair, bk3, 0.040);

  return smin(head, hair, 0.010);
}

// =========================================================================
// SIGNATURE 3-STRAND CHUBBY BACK BRAID (麻花辫) + CINCHED HAIR TIE + TUFT
// =========================================================================
float mapPonytail(vec3 pTail, float curBest) {
  float dBound = length(pTail - vec3(0.0, -0.17, -0.10)) - 0.36;
  if (dBound > curBest + 0.05) return dBound;

  // Tilt braid slightly backward along natural nape curve
  vec3 pb = pTail;
  pb.yz = rot2(-0.48) * pb.yz;

  // 4 alternating woven braid lobes along y = 0.0 .. -0.22
  float braid = 1e5;
  for (int i = 0; i < 4; i++) {
    float fi = float(i);
    float y  = -0.025 - fi * 0.048;
    float s  = (mod(fi, 2.0) < 0.5) ? 1.0 : -1.0;
    float sz = 1.0 - fi * 0.06;
    float l1 = sdEllipsoid(pb - vec3( s * 0.024, y,        0.008), vec3(0.040, 0.036, 0.038) * sz);
    float l2 = sdEllipsoid(pb - vec3(-s * 0.024, y - 0.022,-0.008), vec3(0.038, 0.034, 0.036) * sz);
    braid = smin(braid, smin(l1, l2, 0.018), 0.018);
  }

  // Cinched cloth hair-tie wrap ring near bottom of braid
  float tie = sdTorus(pb - vec3(0.0, -0.215, 0.0), vec2(0.036, 0.015));

  // Fluffy paintbrush-like flared hair tuft below the tie
  vec3 pt = pb - vec3(0.0, -0.225, 0.0);
  float tCenter = sdHairLock(pt, vec3( 0.00, 0.0,  0.00), vec3( 0.00, -0.075, -0.01), vec3( 0.00, -0.165,  0.02), 0.036, 0.058, 0.009);
  float tLeft   = sdHairLock(pt, vec3(-0.01, 0.0,  0.00), vec3(-0.048,-0.070,  0.01), vec3(-0.065,-0.145,  0.02), 0.028, 0.038, 0.007);
  float tRight  = sdHairLock(pt, vec3( 0.01, 0.0,  0.00), vec3( 0.048,-0.070, -0.01), vec3( 0.068,-0.145, -0.01), 0.028, 0.038, 0.007);
  float tBack   = sdHairLock(pt, vec3( 0.00, 0.0, -0.01), vec3( 0.00, -0.065, -0.045), vec3( 0.00, -0.140, -0.06), 0.028, 0.038, 0.007);

  float tuft = smin(smin(tCenter, tLeft, 0.020), smin(tRight, tBack, 0.020), 0.020);
  return smin(smin(braid, tuft, 0.012), tie, 0.008);
}
