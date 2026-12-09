const INCLUDE_RE = /^\s*\/\/\s*#include\s+"([^"]+)"\s*$/gm;

async function fetchText(url) {
  const res = await fetch(url);
  if (!res.ok) {
    throw new Error(`无法加载着色器文件 ${url} (HTTP ${res.status})`);
  }
  return res.text();
}

export async function loadShaderSource(url, seen = new Set()) {
  const absUrl = new URL(url, window.location.href).href;
  if (seen.has(absUrl)) return '';
  seen.add(absUrl);

  const raw = await fetchText(absUrl);
  const matches = [...raw.matchAll(INCLUDE_RE)];
  if (matches.length === 0) return raw;

  let resolved = raw;
  for (const m of matches) {
    const childUrl = new URL(m[1], absUrl).href;
    const childSrc = await loadShaderSource(childUrl, seen);
    resolved = resolved.replace(m[0], `// --- begin ${m[1]} ---\n${childSrc}\n// --- end ${m[1]} ---`);
  }
  return resolved;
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
