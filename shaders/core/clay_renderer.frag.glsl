#version 300 es
precision highp float;

out vec4 fragColor;

uniform vec2  uRes;
uniform vec3  uCamPos;
uniform vec3  uCamTarget;
uniform float uFov;
uniform int   uMatMode;
uniform float uLightAz;
uniform float uAOStrength;
uniform float uShowPlinth;
uniform vec3  uBoundCenter;
uniform float uBoundRadius;
uniform vec4  uExpr;

uniform vec3 uBonePos[12];
uniform mat3 uBoneInvRot[12];

// #include "./sdf_primitives.glsl"

vec3 toBone(vec3 p, int idx) {
  return uBoneInvRot[idx] * (p - uBonePos[idx]);
}

// #include "../character/head_face_hair.glsl"
// #include "../character/body_outfit.glsl"

// @INJECT_PROP_DEFS
// @INJECT_DIORAMA_DEF

vec2 mapScene(vec3 p) {
  float d = 1e5;
  float matId = 1.0;

  if (uShowPlinth > 0.5) {
    // @INJECT_DIORAMA_CALL
  }

  vec3 pRoot  = toBone(p, 0);
  vec3 pSpine = toBone(p, 1);
  vec3 pHead  = toBone(p, 2);
  vec3 pTail  = toBone(p, 3);
  vec3 pLUp   = toBone(p, 4);
  vec3 pLFore = toBone(p, 5);
  vec3 pRUp   = toBone(p, 6);
  vec3 pRFore = toBone(p, 7);

  // Socket-attached props (matId = 3.0). Evaluated before the character cull
  // because props hang off bones and can reach outside the character bound
  // sphere; each prop still self-culls via its own bounding sphere.
  float dProp = 1e5;
  // @INJECT_PROP_CALLS
  if (dProp < d) { d = dProp; matId = 3.0; }

  // Character cull. When the diorama is disabled d is still 1e5, so the old
  // `dCharBound > d + 0.12` test could never fire; comparing against an absolute
  // margin makes the cull work in both cases. Props are already folded into d.
  float dCharBound = length(p - uBoundCenter) - uBoundRadius;
  if (dCharBound > min(d, 0.12)) return vec2(d, matId);

  float dChar = 1e5;
  float dHead = mapHeadAndHair(pHead, dChar);
  float dTail = mapPonytail(pTail, dChar);
  dChar = min(dChar, smin(dHead, dTail, 0.025));

  float dTorso = mapTorso(pSpine, pRoot, dChar);
  dChar = smin(dChar, dTorso, 0.032);

  float dArmL = mapArm(pLUp, pLFore,  1.0, dChar);
  float dArmR = mapArm(pRUp, pRFore, -1.0, dChar);
  dChar = smin(dChar, min(dArmL, dArmR), 0.028);

  float dLegL = mapLeg(toBone(p, 8),  toBone(p, 9),  dChar);
  float dLegR = mapLeg(toBone(p, 10), toBone(p, 11), dChar);
  dChar = smin(dChar, min(dLegL, dLegR), 0.035);

  if (dChar < d) { d = dChar; matId = 1.0; }

  return vec2(d, matId);
}

float mapDist(vec3 p) { return mapScene(p).x; }

vec3 calcNormal(vec3 p, float t) {
  float e = max(0.00075, 0.00045 * t);
  const vec2 k = vec2(1.0, -1.0);
  return normalize(
    k.xyy * mapDist(p + k.xyy * e) +
    k.yyx * mapDist(p + k.yyx * e) +
    k.yxy * mapDist(p + k.yxy * e) +
    k.xxx * mapDist(p + k.xxx * e)
  );
}

float calcAO(vec3 pos, vec3 nor) {
  float occ = 0.0;
  float sca = 1.0;
  // 3 taps instead of 4: the 4th sample contributes ~0.31 weight at the widest
  // radius and is largely masked by the smin blends, so dropping it is invisible
  // while removing a full mapScene evaluation per shaded pixel.
  for (int i = 0; i < 3; i++) {
    float h = 0.015 + 0.062 * float(i) * float(i);
    float d = mapDist(pos + h * nor);
    occ += (h - d) * sca;
    sca *= 0.62;
  }
  return clamp(1.0 - 2.35 * occ * uAOStrength, 0.0, 1.0);
}

float calcSoftShadow(vec3 ro, vec3 rd, float mint, float maxt, float k) {
  float res = 1.0;
  float t = mint;
  // 10 steps instead of 16. With the per-part bounding spheres now returning
  // early, each step covers far more distance, and the wider minimum stride
  // keeps the same penumbra width in fewer iterations.
  for (int i = 0; i < 10; i++) {
    float h = mapDist(ro + rd * t);
    res = min(res, k * h / t);
    t += clamp(h, 0.03, 0.28);
    if (res < 0.005 || t > maxt) break;
  }
  return clamp(res, 0.0, 1.0);
}

vec2 intersectSphere(vec3 ro, vec3 rd, vec3 ce, float ra) {
  vec3 oc = ro - ce;
  float b = dot(oc, rd);
  float c = dot(oc, oc) - ra * ra;
  float h = b * b - c;
  if (h < 0.0) return vec2(-1.0);
  h = sqrt(h);
  return vec2(-b - h, -b + h);
}

void main() {
  vec2 uv = (gl_FragCoord.xy - 0.5 * uRes) / uRes.y;

  vec3 cw = normalize(uCamTarget - uCamPos);
  vec3 cu = normalize(cross(cw, vec3(0.0, 1.0, 0.0)));
  vec3 cv = cross(cu, cw);
  vec3 rd = normalize(uv.x * cu + uv.y * cv + uFov * cw);
  vec3 ro = uCamPos;

  float bgGrad = clamp(uv.y * 0.7 + 0.55, 0.0, 1.0);
  vec3 bgCol = mix(vec3(0.095, 0.105, 0.125), vec3(0.175, 0.188, 0.212), bgGrad);
  bgCol *= 1.0 - 0.28 * dot(uv, uv);

  // Two-level ray culling: a tight sphere around the character, plus the wider
  // sphere that also contains the diorama. Pixels that miss both skip the march
  // entirely, and pixels that only hit the wide sphere start much closer.
  vec2 hitW = intersectSphere(ro, rd, uBoundCenter - vec3(0.0, 0.12, 0.0), uBoundRadius + 0.65);
  vec2 hitC = intersectSphere(ro, rd, uBoundCenter, uBoundRadius);
  vec3 col = bgCol;

  if (hitW.y > 0.0) {
    float t = max(0.02, hitW.x);
    // If the ray reaches the tight character sphere, we can stop there; otherwise
    // it only ever needs to search the diorama shell.
    float tMax = hitC.y > 0.0 ? min(16.0, hitC.y + 0.15) : min(16.0, hitW.y + 0.15);
    float matId = -1.0;

    // 72 steps rather than 92: with every part now returning its bounding
    // distance for far samples, each step covers much more ground, so the march
    // converges in far fewer iterations. The pixel-proportional hit threshold
    // keeps distant surfaces from being missed at the lower step count.
    for (int i = 0; i < 72; i++) {
      vec3 p = ro + rd * t;
      vec2 res = mapScene(p);
      if (res.x < 0.0009 * t) { matId = res.y; break; }
      t += res.x * 0.97;
      if (t > tMax) break;
    }

    if (matId > 0.0) {
      vec3 p = ro + rd * t;
      vec3 n = calcNormal(p, t);
      vec3 v = -rd;
      float ao = calcAO(p, n);

      float az = uLightAz;
      vec3 keyDir  = normalize(vec3(sin(az) * 0.85, 0.72, cos(az) * 0.85));
      vec3 fillDir = normalize(vec3(-cos(az) * 0.8, 0.25, sin(az) * 0.6));
      vec3 rimDir  = normalize(vec3(-sin(az) * 0.7, 0.55, -cos(az) * 0.8));

      float sha      = calcSoftShadow(p + n * 0.004, keyDir, 0.02, 2.4, 9.0);
      float diffKey  = clamp((dot(n, keyDir) + 0.18) / 1.18, 0.0, 1.0) * (0.35 + 0.65 * sha);
      float diffFill = clamp(dot(n, fillDir) * 0.5 + 0.5, 0.0, 1.0);
      float diffTop  = clamp(n.y * 0.5 + 0.5, 0.0, 1.0);
      float fresnel  = pow(clamp(1.0 - max(dot(n, v), 0.0), 0.0, 1.0), 3.0);
      float rim      = fresnel * clamp(dot(n, rimDir) * 0.6 + 0.4, 0.0, 1.0);

      vec3 hKey = normalize(keyDir + v);
      float specSoft  = pow(max(dot(n, hKey), 0.0), 22.0) * (0.4 + 0.6 * sha);
      float specCrisp = pow(max(dot(n, hKey), 0.0), 76.0) * (0.4 + 0.6 * sha);

      bool isDiorama = (matId > 1.5 && matId < 2.5);
      bool isProp    = (matId > 2.5);

      if (uMatMode == 0) {
        // Warm ZBrush Clay with subtle Subtool grayscale separation for props & dioramas
        vec3 clayBase = isDiorama ? vec3(0.42, 0.43, 0.45) : (isProp ? vec3(0.68, 0.65, 0.61) : vec3(0.79, 0.74, 0.68));
        vec3 light = vec3(1.05, 0.98, 0.90) * diffKey * 0.88
                   + vec3(0.42, 0.49, 0.60) * diffFill * 0.32 * ao
                   + vec3(0.30, 0.32, 0.36) * diffTop * 0.20 * ao;
        vec3 sss = vec3(0.26, 0.16, 0.11) * fresnel * (0.25 + 0.35 * diffKey) * (isDiorama ? 0.12 : 0.40);
        // Subtle ZBrush ClayPolish ridge-polish highlight on crisp edges (hair ridges, lapels, frog knots)
        float curv = clamp((mapDist(p + n * 0.018) - 0.018) * 18.0, -0.25, 0.35);
        col = clayBase * light * mix(0.30, 1.0, ao) * (1.0 + curv * 0.35) + sss;
        col += vec3(0.96, 0.93, 0.89) * (specSoft * (isDiorama ? 0.08 : 0.14) + specCrisp * (isDiorama ? 0.02 : 0.06));
        col += vec3(0.75, 0.82, 0.95) * rim * 0.32 * ao;
      } else if (uMatMode == 1) {
        vec3 base = isDiorama ? vec3(0.55, 0.56, 0.58) : (isProp ? vec3(0.82, 0.81, 0.79) : vec3(0.91, 0.90, 0.88));
        vec3 light = vec3(1.02, 1.00, 0.98) * diffKey * 0.86
                   + vec3(0.55, 0.60, 0.68) * diffFill * 0.34 * ao
                   + vec3(0.25, 0.27, 0.30) * diffTop * 0.18 * ao;
        col = base * light * mix(0.24, 1.0, ao);
        col += vec3(1.0) * specSoft * 0.06 + vec3(0.85, 0.90, 1.0) * rim * 0.26 * ao;
      } else if (uMatMode == 2) {
        vec3 base = isDiorama ? vec3(0.36, 0.38, 0.42) : (isProp ? vec3(0.76, 0.75, 0.73) : vec3(0.86, 0.85, 0.83));
        vec3 light = vec3(1.02, 1.00, 0.97) * diffKey * 0.80
                   + vec3(0.45, 0.54, 0.66) * diffFill * 0.35 * ao;
        col = base * light * mix(0.30, 1.0, ao);
        col += vec3(1.0, 0.98, 0.95) * (specSoft * 0.22 + specCrisp * 0.48);
        col += vec3(0.80, 0.88, 1.0) * rim * 0.42;
      } else if (uMatMode == 3) {
        float cavity = mix(0.10, 0.96, pow(ao, 1.25));
        col = vec3(cavity) * (0.82 + 0.18 * diffKey);
        if (isDiorama) col *= 0.65;
      } else if (uMatMode == 4) {
        col = n * 0.5 + 0.5;
        if (isDiorama) col = mix(col, vec3(0.25), 0.45);
      } else {
        vec3 clayBase = isDiorama ? vec3(0.42, 0.43, 0.45) : vec3(0.84, 0.82, 0.79);
        float isoY = abs(fract(p.y * 22.0) - 0.5);
        float isoX = abs(fract(p.x * 22.0) - 0.5);
        float line = 1.0 - smoothstep(0.03, 0.06, min(isoY, isoX));
        col = clayBase * (0.28 + 0.72 * diffKey) * mix(0.32, 1.0, ao);
        col = mix(col, vec3(0.20, 0.18, 0.16), line * 0.30);
      }

      float fog = 1.0 - exp(-0.005 * t * t);
      col = mix(col, bgCol, fog);
    }
  }

  col = (col * (2.51 * col + 0.03)) / (col * (2.43 * col + 0.59) + 0.14);
  col = pow(clamp(col, 0.0, 1.0), vec3(1.0 / 2.2));
  fragColor = vec4(col, 1.0);
}
