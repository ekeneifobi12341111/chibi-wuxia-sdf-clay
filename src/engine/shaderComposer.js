import { DIORAMA_CATALOG, PROP_CATALOG } from '../scenes/registry.js';

const INCLUDE_RE = /^\s*\/\/\s*#include\s+"([^"]+)"\s*$/gm;
const textCache = new Map();

async function fetchText(url) {
  const abs = new URL(url, window.location.href).href;
  if (textCache.has(abs)) return textCache.get(abs);
  const res = await fetch(abs);
  if (!res.ok) throw new Error(`无法加载着色器 ${url} (HTTP ${res.status})`);
  const txt = await res.text();
  textCache.set(abs, txt);
  return txt;
}

export async function resolveIncludes(url, seen = new Set()) {
  const abs = new URL(url, window.location.href).href;
  if (seen.has(abs)) return '';
  seen.add(abs);
  const raw = await fetchText(abs);
  const matches = [...raw.matchAll(INCLUDE_RE)];
  let out = raw;
  for (const m of matches) {
    const childUrl = new URL(m[1], abs).href;
    const childSrc = await resolveIncludes(childUrl, seen);
    out = out.replace(m[0], `// --- ${m[1]} ---\n${childSrc}`);
  }
  return out;
}

export async function composeSceneShaders(scene) {
  const [vsSrc, baseFs] = await Promise.all([
    fetchText('./shaders/core/fullscreen.vert.glsl'),
    resolveIncludes('./shaders/core/clay_renderer.frag.glsl')
  ]);

  const dioramaUrl = DIORAMA_CATALOG[scene.diorama] || DIORAMA_CATALOG.plinth;
  const dioramaDef = await fetchText(dioramaUrl);

  const propDefs = [];
  const propCalls = [];
  for (const propKey of scene.props || []) {
    const meta = PROP_CATALOG[propKey];
    if (!meta) continue;
    propDefs.push(await fetchText(meta.glsl));
    propCalls.push(`dProp = min(dProp, ${meta.fn}(${meta.arg}, dProp));`);
  }

  const fsSrc = baseFs
    .replace('// @INJECT_PROP_DEFS', propDefs.join('\n'))
    .replace('// @INJECT_DIORAMA_DEF', dioramaDef)
    .replace('// @INJECT_DIORAMA_CALL', 'float dDio = mapDiorama(p); if (dDio < d) { d = dDio; matId = 2.0; }')
    .replace('// @INJECT_PROP_CALLS', propCalls.join('\n  '));

  return { vsSrc, fsSrc };
}

export function compileProgram(gl, vsSrc, fsSrc) {
  const compile = (type, src) => {
    const sh = gl.createShader(type);
    gl.shaderSource(sh, src);
    gl.compileShader(sh);
    if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) {
      const log = gl.getShaderInfoLog(sh);
      gl.deleteShader(sh);
      throw new Error((type === gl.VERTEX_SHADER ? 'VS' : 'FS') + ' compile error:\n' + log);
    }
    return sh;
  };
  const vs = compile(gl.VERTEX_SHADER, vsSrc);
  const fs = compile(gl.FRAGMENT_SHADER, fsSrc);
  const prog = gl.createProgram();
  gl.attachShader(prog, vs);
  gl.attachShader(prog, fs);
  gl.linkProgram(prog);
  if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) {
    throw new Error('Program link error:\n' + gl.getProgramInfoLog(prog));
  }
  return prog;
}
