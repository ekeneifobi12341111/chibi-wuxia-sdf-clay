// ---- Core SDF Primitives & Sculpting Operators ----
float smin(float a, float b, float k) {
  float h = max(k - abs(a - b), 0.0) / k;
  return min(a, b) - h * h * k * 0.25;
}

float smax(float a, float b, float k) {
  return -smin(-a, -b, k);
}

mat2 rot2(float a) {
  float c = cos(a), s = sin(a);
  return mat2(c, -s, s, c);
}

float sdEllipsoid(vec3 p, vec3 r) {
  float k0 = length(p / r);
  float k1 = length(p / (r * r));
  return k0 * (k0 - 1.0) / max(k1, 1e-6);
}

float sdCapsule(vec3 p, vec3 a, vec3 b, float r) {
  vec3 pa = p - a, ba = b - a;
  float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
  return length(pa - ba * h) - r;
}

float sdRoundCone(vec3 p, vec3 a, vec3 b, float r1, float r2) {
  vec3 ba = b - a;
  float l2 = dot(ba, ba);
  float rr = r1 - r2;
  float a2 = l2 - rr * rr;
  float il2 = 1.0 / max(l2, 1e-6);
  vec3 pa = p - a;
  float y = dot(pa, ba);
  float z = y - l2;
  vec3 x2v = pa * l2 - ba * y;
  float x2 = dot(x2v, x2v);
  float y2 = y * y * l2;
  float z2 = z * z * l2;
  float k = sign(rr) * rr * rr * x2;
  if (sign(z) * a2 * z2 > k) return sqrt(x2 + z2) * il2 - r2;
  if (sign(y) * a2 * y2 < k) return sqrt(x2 + y2) * il2 - r1;
  return (sqrt(x2 * a2 * il2) + y * rr) * il2 - r1;
}

float sdRoundBox(vec3 p, vec3 b, float r) {
  vec3 q = abs(p) - b;
  return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

float sdTorus(vec3 p, vec2 t) {
  vec2 q = vec2(length(p.xz) - t.x, p.y);
  return length(q) - t.y;
}

float sdCappedCylinder(vec3 p, float h, float r) {
  vec2 d = abs(vec2(length(p.xz), p.y)) - vec2(r, h);
  return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

// Sculpted 2-segment curved tapered hair lock with subtle anime crest-ridge profile
float sdHairLock(vec3 p, vec3 a, vec3 m, vec3 b, float r0, float r1, float r2) {
  float d1 = sdRoundCone(p, a, m, r0, r1);
  float d2 = sdRoundCone(p, m, b, r1, r2);
  float body = smin(d1, d2, 0.024);
  // Crisp outer ridge spine so clay hair clumps catch studio specular like ZBrush strokes
  vec3 ridgeOff = normalize(m - 0.5 * (a + b) + vec3(0.0, 0.08, 0.02)) * (r1 * 0.34);
  float r1d = sdRoundCone(p, a + ridgeOff * 0.4, m + ridgeOff, r0 * 0.45, r1 * 0.42);
  float r2d = sdRoundCone(p, m + ridgeOff, b, r1 * 0.42, r2 * 0.45);
  return smin(body, smin(r1d, r2d, 0.018), 0.014);
}

// Flat beveled cloth strap / brow stroke along a->b (avoids sausage-like round tubes)
float sdFlatStroke(vec3 p, vec3 a, vec3 b, float w, float thick) {
  vec3 pa = p - a, ba = b - a;
  float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0);
  vec3 d = pa - ba * h;
  // Anisotropic distance: thinner along Z (depth) than XY (width)
  return length(vec3(d.x, d.y, d.z * (w / max(thick, 1e-4)))) - w;
}
