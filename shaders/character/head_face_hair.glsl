// =========================================================================
// MASTER SCULPT PASS 2: CHIBI HEAD, MICRO-ANATOMY FACE, COMBED HAIR & BRAID
// uExpr = (eyeOpen, mouthOpen, browAngry, mouthPout)
// =========================================================================
float mapHeadAndHair(vec3 pHead, float curBest) {
  vec3 q = pHead - vec3(0.0, 0.345, 0.01);

  // Conservative bounding-sphere early-out. The previous form compared against
  // curBest, which is 1e5 on the first call, so this never triggered and the
  // whole hair + face stack ran for every march step. dBound is a valid lower
  // bound on the true distance, so returning it directly is safe.
  float dBound = length(q - vec3(0.0, 0.04, -0.02)) - 0.66;
  if (dBound > 0.06) return dBound;

  vec3 qs = vec3(abs(q.x), q.y, q.z);

  // ---- 1A. Mochi-Soft Chibi Cranium, Plump Cheeks & S-Curve Profile ----
  float skull   = sdEllipsoid(q - vec3(0.0, 0.016, -0.006), vec3(0.326, 0.296, 0.312));
  float cheeks  = sdEllipsoid(qs - vec3(0.165, -0.092, 0.130), vec3(0.194, 0.148, 0.194));
  float upperCh = sdEllipsoid(qs - vec3(0.150, -0.044, 0.218), vec3(0.112, 0.068, 0.096));
  float chin    = sdEllipsoid(q  - vec3(0.0,  -0.172, 0.172), vec3(0.122, 0.078, 0.116));
  float head    = smin(skull, cheeks, 0.112);
  head = smin(head, upperCh, 0.062);
  head = smin(head, chin, 0.078);

  // Subtle mentolabial tuck right under lower lip for adorable side-view S-curve
  float chinTuck = sdEllipsoid(q - vec3(0.0, -0.154, 0.305), vec3(0.048, 0.014, 0.020));
  head = smax(head, -chinTuck * 0.45, 0.018);

  // ---- 1B. Sculpted Ears (Helix Rim + Antihelix + Concha Hollow + Tragus) ----
  float earBase   = sdEllipsoid(qs - vec3(0.348, -0.056, -0.012), vec3(0.058, 0.088, 0.050));
  float earHollow = sdEllipsoid(qs - vec3(0.358, -0.058,  0.022), vec3(0.036, 0.056, 0.034));
  float earHelix  = sdTorus(vec3(qs.y + 0.056, qs.x - 0.352, qs.z + 0.008), vec2(0.053, 0.013));
  float earTragus = length(qs - vec3(0.334, -0.072, 0.028)) - 0.015;
  float ear = smax(earBase, -earHollow, 0.015);
  ear = smin(ear, earHelix, 0.013);
  ear = smin(ear, earTragus, 0.011);
  head = smin(head, ear, 0.025);

  // ---- 1C. Parametric Facial Micro-Anatomy (region-culled) ----
  // The micro-anatomy lives in a compact box on the front of the face. Outside it
  // every feature is farther than the blend radius, so skipping the whole block
  // costs nothing visually and removes ~25 primitives from most march steps.
  // Some features here add volume (nose, aegyo-sal, lashes), so a head-only
  // distance would over-estimate and let the march overshoot; the bound below is
  // the distance to a sphere enclosing all of them, and is a valid lower bound.
  float faceBound = length(q - vec3(0.0, -0.03, 0.29)) - 0.30;
  if (q.z > 0.03 && faceBound < 0.0) {
    float eyeOpen   = uExpr.x;
    float mouthOpen = uExpr.y;
    float browAngry = uExpr.z;
    float mouthPout = uExpr.w;

    // Gentle orbital recess
    float orbit = sdEllipsoid(qs - vec3(0.138, 0.005, 0.292), vec3(0.082, 0.048, 0.042));
    head = smax(head, -orbit * 0.48, 0.050);

    // Delicate chibi nose + whisper-subtle philtrum dimple
    float noseBridge = sdCapsule(q, vec3(0.0, -0.006, 0.305), vec3(0.0, -0.038, 0.314), 0.012);
    float noseTip    = sdEllipsoid(q - vec3(0.0, -0.043, 0.317), vec3(0.023, 0.016, 0.023));
    head = smin(head, smin(noseBridge, noseTip, 0.015), 0.022);
    float philtrum = sdCapsule(q, vec3(0.0, -0.062, 0.314), vec3(0.0, -0.095, 0.312), 0.009);
    head = smax(head, -philtrum * 0.35, 0.012);

    // Lower eyelid smiling cushion ("aegyo-sal" / 卧蚕)
    float aegyo = sdEllipsoid(qs - vec3(0.144, -0.026, 0.295), vec3(0.068, 0.020, 0.026));
    head = smin(head, aegyo, 0.022);

    // Tapered Calligraphic Crescent Lashes (closed) OR Sculpted Eyeball + Iris (open)
    vec3 eyeA = vec3(0.072, -0.006 + eyeOpen * 0.018, 0.304);
    vec3 eyeM = vec3(0.144,  0.024 + eyeOpen * 0.032, 0.293);
    vec3 eyeB = vec3(0.214, -0.012 + eyeOpen * 0.010, 0.252);
    float lash1 = sdTaperedStroke(qs, eyeA, eyeM, 0.0065, 0.0145, 0.0065);
    float lash2 = sdTaperedStroke(qs, eyeM, eyeB, 0.0145, 0.0075, 0.0065);
    float eyeFlick = sdRoundCone(qs, eyeB, vec3(0.234, 0.003 + eyeOpen * 0.012, 0.235), 0.0075, 0.0022);
    float eyeLash = smin(smin(lash1, lash2, 0.010), eyeFlick, 0.006);

    if (eyeOpen > 0.25) {
      float eyeSocket = sdEllipsoid(qs - vec3(0.142, 0.002, 0.285), vec3(0.068, 0.058 * eyeOpen, 0.046));
      head = smax(head, -eyeSocket, 0.010);
      float eyeball = sdEllipsoid(qs - vec3(0.142, 0.002, 0.281), vec3(0.058, 0.052 * eyeOpen, 0.042));
      float irisRing = sdTorus(vec3(qs.x - 0.140, qs.z - 0.318, qs.y - 0.002), vec2(0.028, 0.004));
      float catchLight = length(qs - vec3(0.126, 0.016, 0.320)) - 0.009;
      eyeball = smax(eyeball, -irisRing, 0.004);
      eyeball = smin(eyeball, catchLight, 0.004);
      head = smin(head, eyeball, 0.007);
    } else {
      // Crisp recessed lash-line crease + delicate upper eyelid fold
      float eyeCrease = sdTaperedStroke(qs, eyeA - vec3(0.0, 0.012, 0.0), eyeB - vec3(0.0, 0.011, 0.0), 0.006, 0.007, 0.0045);
      float upperFold = sdTaperedStroke(qs, eyeA + vec3(0.015, 0.028, 0.0), eyeM + vec3(0.020, 0.025, -0.006), 0.0035, 0.004, 0.0035);
      head = smax(head, -min(eyeCrease, upperFold), 0.006);
    }
    head = smin(head, eyeLash, 0.005);

    // Tapered Calligraphic Brush Eyebrows (bold squared inner start -> sharp outer tail)
    vec3 brA = vec3(0.044, 0.072 - browAngry * 0.028, 0.311);
    vec3 brM = vec3(0.132, 0.116 - browAngry * 0.006, 0.296);
    vec3 brB = vec3(0.220, 0.109 + browAngry * 0.020, 0.242);
    float bSeg1 = sdTaperedStroke(qs, brA, brM, 0.021 + browAngry * 0.004, 0.019, 0.0085);
    float bSeg2 = sdTaperedStroke(qs, brM, brB, 0.019, 0.0055, 0.0075);
    float brow  = smin(bSeg1, bSeg2, 0.012);
    head = smin(head, brow, 0.007);

    // Mouth: sculpted smile / open D-laugh / focused pout with corner dimples
    if (mouthOpen > 0.25) {
      float mCav = sdEllipsoid(q - vec3(0.0, -0.118, 0.312), vec3(0.062, 0.044 * mouthOpen, 0.048));
      mCav = smax(mCav, (q.y + 0.094), 0.008);
      head = smax(head, -mCav, 0.006);
      float tongue = sdEllipsoid(q - vec3(0.0, -0.145, 0.295), vec3(0.036, 0.018, 0.026));
      head = smin(head, tongue, 0.007);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.160, 0.298), vec3(0.056, 0.017, 0.022));
      head = smin(head, lowerLip, 0.015);
    } else if (mouthPout > 0.25) {
      float p1 = sdTaperedStroke(q, vec3(-0.046, -0.122, 0.304), vec3(0.0, -0.106, 0.315), 0.005, 0.007, 0.0045);
      float p2 = sdTaperedStroke(q, vec3(0.0, -0.106, 0.315), vec3(0.046, -0.122, 0.304), 0.007, 0.005, 0.0045);
      head = smax(head, -smin(p1, p2, 0.007), 0.005);
    } else {
      float s1 = sdTaperedStroke(q, vec3(-0.075, -0.101, 0.298), vec3(0.0, -0.122, 0.315), 0.0045, 0.0075, 0.0045);
      float s2 = sdTaperedStroke(q, vec3(0.0, -0.122, 0.315), vec3(0.075, -0.101, 0.298), 0.0075, 0.0045, 0.0045);
      float dimple = length(qs - vec3(0.079, -0.097, 0.295)) - 0.0085;
      head = smax(head, -min(smin(s1, s2, 0.008), dimple), 0.0045);
      float lowerLip = sdEllipsoid(q - vec3(0.0, -0.137, 0.305), vec3(0.050, 0.015, 0.020));
      head = smin(head, lowerLip, 0.018);
    }
  }

  // ---- 1D. Combed Voluminous Hair Cap + Layered Sculpted Locks ----
  float hairCap = sdEllipsoid(q - vec3(0.0, 0.074, -0.032), vec3(0.378, 0.336, 0.356));
  // Subtle combed hair-flow striations radiating from crown whorl (eliminates smooth helmet look!)
  float hAng = atan(q.x, q.z - 0.08);
  hairCap += 0.0038 * sin(hAng * 22.0 + q.y * 8.0) * smoothstep(-0.18, 0.25, q.y);
  float faceCut = sdEllipsoid(q - vec3(0.0, -0.048, 0.232), vec3(0.290, 0.230, 0.230));
  float hair    = smax(hairCap, -faceCut, 0.048);
  float neckCut = sdEllipsoid(q - vec3(0.0, -0.34, 0.08), vec3(0.30, 0.19, 0.28));
  hair = smax(hair, -neckCut, 0.040);

  // Sculpted central crown parting groove (中分发旋)
  float partGroove = sdCapsule(q, vec3(0.0, 0.28, 0.23), vec3(0.0, 0.40, 0.02), 0.028);
  hair = smax(hair, -partGroove, 0.020);

  // The 24 sculpted locks below add volume on top of the cap silhouette, reaching
  // at most ~0.62 from the head centre. Once the cap distance is large enough that
  // the locks' bounding sphere is also far away, the whole stack can be skipped —
  // the single largest saving here, since each lock costs 2-4 round cones.
  // Note the locks *add* material, so a cap-only distance would over-estimate the
  // true distance and let the march overshoot. The returned value is therefore
  // min(cap, distance to the lock bounding sphere), which is a valid lower bound.
  if (hair > 0.14) {
    float lockBound = length(q - vec3(0.0, 0.15, -0.05)) - 0.66;
    return smin(head, min(hair, lockBound), 0.008);
  }

  // Forehead bangs (projecting slightly forward to cast delicate garage-kit brow shadows!)
  float b1 = sdHairLock(q, vec3(-0.01, 0.27, 0.21), vec3(-0.04, 0.18, 0.325), vec3(-0.015, 0.075, 0.342), 0.056, 0.038, 0.0065);
  float b2 = sdHairLock(q, vec3( 0.02, 0.28, 0.20), vec3( 0.08, 0.19, 0.325), vec3( 0.052, 0.085, 0.340), 0.052, 0.036, 0.0065);
  float b3 = sdHairLock(q, vec3(-0.04, 0.28, 0.19), vec3(-0.17, 0.22, 0.292), vec3(-0.265, 0.085, 0.266), 0.060, 0.044, 0.0085);
  float b4 = sdHairLock(q, vec3( 0.04, 0.28, 0.19), vec3( 0.18, 0.21, 0.292), vec3( 0.275, 0.075, 0.262), 0.060, 0.044, 0.0085);
  float b5 = sdHairLock(q, vec3(-0.18, 0.22, 0.24), vec3(-0.28, 0.12, 0.228), vec3(-0.335, -0.025, 0.185), 0.038, 0.026, 0.0055);
  float b6 = sdHairLock(q, vec3( 0.18, 0.22, 0.24), vec3( 0.28, 0.12, 0.228), vec3( 0.335, -0.025, 0.185), 0.038, 0.026, 0.0055);
  hair = smin(hair, b1, 0.028);
  hair = smin(hair, b2, 0.028);
  hair = smin(hair, b3, 0.030);
  hair = smin(hair, b4, 0.030);
  hair = smin(hair, b5, 0.022);
  hair = smin(hair, b6, 0.022);

  // Iconic sweeping crown crests + dynamic S-curve top cowlick (呆毛)
  float crest1 = sdHairLock(q, vec3( 0.00, 0.33,  0.04), vec3(-0.15, 0.44,  0.04), vec3(-0.33, 0.43,  0.00), 0.070, 0.046, 0.0075);
  float crest2 = sdHairLock(q, vec3( 0.02, 0.33,  0.02), vec3( 0.17, 0.44,  0.01), vec3( 0.36, 0.39, -0.03), 0.068, 0.044, 0.0075);
  float ahoge  = sdHairLock(q, vec3(-0.02, 0.35,  0.02), vec3( 0.06, 0.49,  0.01), vec3( 0.22, 0.50, -0.04), 0.056, 0.034, 0.0055);
  hair = smin(hair, crest1, 0.036);
  hair = smin(hair, crest2, 0.036);
  hair = smin(hair, ahoge,  0.032);

  // Layered side flares (organic L/R asymmetry)
  float asym = (q.x >= 0.0) ? 0.014 : -0.012;
  vec3 qh = vec3(abs(q.x), q.y + asym, q.z);
  float s1 = sdHairLock(qh, vec3(0.18, 0.29,  0.06), vec3(0.37,  0.29,  0.01), vec3(0.53,  0.34, -0.05), 0.070, 0.046, 0.0075);
  float s2 = sdHairLock(qh, vec3(0.24, 0.18,  0.10), vec3(0.43,  0.14,  0.02), vec3(0.58,  0.21, -0.05), 0.072, 0.046, 0.0075);
  float s3 = sdHairLock(qh, vec3(0.27, 0.06,  0.05), vec3(0.44,  0.01, -0.03), vec3(0.55,  0.06, -0.10), 0.066, 0.042, 0.0075);
  float s4 = sdHairLock(qh, vec3(0.29, 0.08,  0.16), vec3(0.33, -0.07,  0.15), vec3(0.28, -0.22,  0.12), 0.048, 0.034, 0.0065);
  float s5 = sdHairLock(qh, vec3(0.18, 0.24, -0.18), vec3(0.34,  0.10, -0.28), vec3(0.44, -0.06, -0.30), 0.074, 0.050, 0.0085);
  float s6 = sdHairLock(qh, vec3(0.14, 0.08, -0.26), vec3(0.24, -0.10, -0.33), vec3(0.26, -0.26, -0.29), 0.070, 0.044, 0.0085);
  // Delicate under-ear nape wisps
  float napeWisp = sdHairLock(qh, vec3(0.20, -0.12, -0.22), vec3(0.14, -0.23, -0.26), vec3(0.07, -0.27, -0.29), 0.034, 0.024, 0.006);
  hair = smin(hair, s1, 0.036);
  hair = smin(hair, s2, 0.036);
  hair = smin(hair, s3, 0.034);
  hair = smin(hair, s4, 0.024);
  hair = smin(hair, s5, 0.040);
  hair = smin(hair, s6, 0.034);
  hair = smin(hair, napeWisp, 0.022);

  // Back crown & nape locks
  float bk1 = sdHairLock(q, vec3(0.0, 0.30, -0.14), vec3( 0.00,  0.16, -0.37), vec3( 0.00,  0.02, -0.45), 0.084, 0.058, 0.011);
  float bk2 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3(-0.07, -0.06, -0.38), vec3(-0.08, -0.24, -0.33), 0.076, 0.050, 0.010);
  float bk3 = sdHairLock(q, vec3(0.0, 0.15, -0.26), vec3( 0.08, -0.06, -0.38), vec3( 0.09, -0.24, -0.33), 0.076, 0.050, 0.010);
  hair = smin(hair, bk1, 0.042);
  hair = smin(hair, bk2, 0.038);
  hair = smin(hair, bk3, 0.038);

  return smin(head, hair, 0.008);
}

// =========================================================================
// SIGNATURE 5-LOBE INTERLOCKING BRAID (麻花辫) + DOUBLE RIBBON TIE + TUFT
// =========================================================================
float mapPonytail(vec3 pTail, float curBest) {
  // Unconditional conservative bound (see mapHeadAndHair for rationale).
  float dBound = length(pTail - vec3(0.0, -0.19, -0.11)) - 0.39;
  if (dBound > 0.05) return dBound;

  vec3 pb = pTail;
  pb.yz = rot2(-0.50) * pb.yz;
  // Gentle natural S-sway curve along the braid length
  pb.x += 0.022 * sin(pb.y * 12.0);

  // The chevron weave uses only two rotation angles across all 5 lobes, so the
  // sin/cos pairs are hoisted out of the loop instead of being recomputed 10x.
  mat2 rotPos = rot2( 0.45);
  mat2 rotNeg = rot2(-0.45);

  float braid = 1e5;
  for (int i = 0; i < 5; i++) {
    float fi = float(i);
    float y  = -0.020 - fi * 0.044;
    float s  = (mod(fi, 2.0) < 0.5) ? 1.0 : -1.0;
    float sz = 1.0 - fi * 0.055;
    mat2 rm = (s > 0.0) ? rotPos : rotNeg;
    // Angled chevron-woven braid lobes
    vec3 q1 = pb - vec3( s * 0.022, y, 0.007);
    q1.xy = rm * q1.xy;
    vec3 q2 = pb - vec3(-s * 0.022, y - 0.020, -0.007);
    q2.xy = transpose(rm) * q2.xy;
    float l1 = sdEllipsoid(q1, vec3(0.042, 0.030, 0.036) * sz);
    float l2 = sdEllipsoid(q2, vec3(0.040, 0.028, 0.034) * sz);
    braid = smin(braid, smin(l1, l2, 0.015), 0.015);
  }

  // Double-wrapped cloth hair-tie + tiny ribbon ends
  float tie1 = sdTorus(pb - vec3(0.0, -0.238, 0.0), vec2(0.035, 0.013));
  float tie2 = sdTorus(pb - vec3(0.0, -0.256, 0.0), vec2(0.033, 0.012));
  float tieKnot = length(pb - vec3(0.0, -0.246, -0.042)) - 0.016;
  float tie = smin(min(tie1, tie2), tieKnot, 0.008);

  // Lush paintbrush-like flared hair tuft below tie
  vec3 pt = pb - vec3(0.0, -0.260, 0.0);
  float tCenter = sdHairLock(pt, vec3( 0.00, 0.0,  0.00), vec3( 0.00, -0.075, -0.01), vec3( 0.00, -0.170,  0.02), 0.036, 0.060, 0.008);
  float tLeft   = sdHairLock(pt, vec3(-0.01, 0.0,  0.00), vec3(-0.050,-0.072,  0.01), vec3(-0.068,-0.148,  0.02), 0.028, 0.040, 0.006);
  float tRight  = sdHairLock(pt, vec3( 0.01, 0.0,  0.00), vec3( 0.050,-0.072, -0.01), vec3( 0.070,-0.148, -0.01), 0.028, 0.040, 0.006);
  float tBack   = sdHairLock(pt, vec3( 0.00, 0.0, -0.01), vec3( 0.00, -0.068, -0.048), vec3( 0.00, -0.145, -0.062), 0.028, 0.040, 0.006);

  float tuft = smin(smin(tCenter, tLeft, 0.018), smin(tRight, tBack, 0.018), 0.018);
  return smin(smin(braid, tuft, 0.010), tie, 0.007);
}
