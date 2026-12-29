// Desenează cu WebGL aceleași modele și aceeași matematică de lumină ca jocul. Doar pentru verificare vizuală pe PC, fără Mac.
const VS = `#version 300 es
precision highp float;
layout(location=0) in vec3 p; layout(location=1) in vec4 n; layout(location=2) in vec4 c; layout(location=3) in float os;
uniform mat4 V, P, M; uniform sampler2D oase; uniform bool cuOase; uniform int fel;
uniform vec4 curba, ceata, soare, sus, jos, culSoare, extra; out vec4 col;
void main(){
  mat4 m = M;
  if (cuOase) { int i = int(os + .5); m = mat4(texelFetch(oase, ivec2(0,i),0), texelFetch(oase, ivec2(1,i),0), texelFetch(oase, ivec2(2,i),0), texelFetch(oase, ivec2(3,i),0)); }
  vec4 w = m * vec4(p, 1.); vec4 v = V * w; vec3 N = normalize(mat3(m) * n.xyz);
  float d = max(0., -v.z - curba.z); v.x += curba.x * d * d; v.y += curba.y * d * d;
  gl_Position = P * v;
  float a = c.a * 255.;
  if (fel == 1) { col = vec4(c.rgb, a / 255. * extra.x); return; }            // umbre și efecte transparente
  vec3 cam = vec3(inverse(V)[3]); vec3 E = normalize(cam - w.xyz);
  float lum = a > 127.5 ? (a - 128.) / 127. : 0., luciu = a > 127.5 ? .3 : a / 127.;
  float h = dot(N, soare.xyz) * .5 + .5;
  vec3 l = mix(jos.rgb, sus.rgb, N.y * .5 + .5) + culSoare.rgb * smoothstep(.38, .82, h);
  vec3 baza = c.rgb; vec3 r = baza * l; r = mix(r, r * r * (3. - 2. * r), extra.z);
  float s = max(0., dot(N, normalize(soare.xyz + E)));
  r += culSoare.rgb * (pow(s, 28.) * luciu * .85 + pow(s, 7.) * step(.97, luciu) * culSoare.a);
  float rim = 1. - max(0., dot(N, E)); r += sus.rgb * (rim * rim * rim * extra.y) * (.35 + .65 * baza);
  r = mix(r, baza * 1.06, lum);
  float f = clamp((-v.z - curba.w) * ceata.a, 0., 1.); f = f * f * (3. - 2. * f);
  if (fel == 2) f = 0.;
  col = vec4(mix(r, ceata.rgb, f), 1.);
}`;
const FS = `#version 300 es
precision mediump float; in vec4 col; out vec4 o; void main(){ o = vec4(col.rgb * col.a, col.a); }`;
let gl, prog, U = {}, modele = {};
function start(w, h) {
  const cv = document.createElement('canvas'); cv.width = w; cv.height = h; cv.id = 'c'; document.body.style.margin = 0; document.body.replaceChildren(cv);
  gl = cv.getContext('webgl2', { antialias: true, preserveDrawingBuffer: true, alpha: false });
  const sh = (t, s) => { const x = gl.createShader(t); gl.shaderSource(x, s); gl.compileShader(x); if (!gl.getShaderParameter(x, gl.COMPILE_STATUS)) throw gl.getShaderInfoLog(x); return x; };
  prog = gl.createProgram(); gl.attachShader(prog, sh(gl.VERTEX_SHADER, VS)); gl.attachShader(prog, sh(gl.FRAGMENT_SHADER, FS)); gl.linkProgram(prog); gl.useProgram(prog);
  for (const k of ['V', 'P', 'M', 'oase', 'cuOase', 'fel', 'curba', 'ceata', 'soare', 'sus', 'jos', 'culSoare', 'extra']) U[k] = gl.getUniformLocation(prog, k);
  window.texOase = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, window.texOase);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
}
function incarca(nume, b64) {
  const b = Uint8Array.from(atob(b64), c => c.charCodeAt(0)).buffer, d = new DataView(b);
  const nv = d.getUint32(4, true), ni = d.getUint32(8, true), no = d.getUint32(12, true); let o = 40;
  const oase = new Float32Array(b.slice(o, o + no * 12)); o += no * 12;
  const vao = gl.createVertexArray(); gl.bindVertexArray(vao);
  const vb = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, vb); gl.bufferData(gl.ARRAY_BUFFER, new Uint8Array(b, o, nv * 20), gl.STATIC_DRAW); o += nv * 20;
  gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 20, 0);
  gl.enableVertexAttribArray(1); gl.vertexAttribPointer(1, 4, gl.BYTE, true, 20, 12);
  gl.enableVertexAttribArray(2); gl.vertexAttribPointer(2, 4, gl.UNSIGNED_BYTE, true, 20, 16);
  const ib = gl.createBuffer(); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, ib); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, new Uint8Array(b, o, ni * 2), gl.STATIC_DRAW); o += ni * 2;
  const bb = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, bb); gl.bufferData(gl.ARRAY_BUFFER, new Uint8Array(b, o, nv), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(3); gl.vertexAttribPointer(3, 1, gl.UNSIGNED_BYTE, false, 1, 0);
  modele[nume] = { vao, ni, no, oase, lo: [16, 20, 24].map(i => d.getFloat32(i, true)), hi: [28, 32, 36].map(i => d.getFloat32(i, true)) };
  return ni / 3;
}
// matrice pe coloane
const inmulteste = (a, b) => { const r = new Float32Array(16); for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) { let s = 0; for (let k = 0; k < 4; k++) s += a[k * 4 + j] * b[i * 4 + k]; r[i * 4 + j] = s; } return r; };
function perspectiva(fovy, asp, n = .2, f = 260) { const t = 1 / Math.tan(fovy * Math.PI / 360); return new Float32Array([t / asp, 0, 0, 0, 0, t, 0, 0, 0, 0, (f + n) / (n - f), -1, 0, 0, 2 * f * n / (n - f), 0]); }
function priveste(e, c) {
  const n = v => { const l = Math.hypot(...v); return v.map(x => x / l); }, x = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], d = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const z = n([e[0] - c[0], e[1] - c[1], e[2] - c[2]]), r = n(x([0, 1, 0], z)), u = x(z, r);
  return new Float32Array([r[0], u[0], z[0], 0, r[1], u[1], z[1], 0, r[2], u[2], z[2], 0, -d(r, e), -d(u, e), -d(z, e), 1]);
}
/// cadru: {V, P, u:{…}, fundal, desene:[{m, M?, oase?, fel}]}
function deseneaza(c, x = 0, y = 0, w = gl.canvas.width, h = gl.canvas.height) {
  gl.viewport(x, y, w, h); gl.enable(gl.SCISSOR_TEST); gl.scissor(x, y, w, h);
  gl.enable(gl.DEPTH_TEST); gl.enable(gl.CULL_FACE); gl.depthMask(true); gl.clearColor(...c.fundal, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
  gl.uniformMatrix4fv(U.V, false, c.V); gl.uniformMatrix4fv(U.P, false, c.P);
  for (const k of ['curba', 'ceata', 'soare', 'sus', 'jos', 'culSoare']) gl.uniform4fv(U[k], c.u[k]);
  let tri = 0;
  for (const o of c.desene) {
    const m = modele[o.m]; if (!m) throw 'lipsește modelul ' + o.m; tri += m.ni / 3;
    gl.bindVertexArray(m.vao); gl.uniform1i(U.fel, o.fel == 1 || o.fel == 4 ? 1 : o.fel == 2 ? 2 : 0); gl.uniform4fv(U.extra, [o.alfa ?? 1, o.rim ?? c.u.rim ?? .35, o.contrast ?? 0, 0]);
    // fel: 0 obișnuit, 1 transparent, 2 cer, 3 groapă (peste drum, fără test de adâncime), 4 lumină adăugată
    if (o.fel == 1 || o.fel == 4) { gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, o.fel == 4 ? gl.ONE : gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); } else { gl.disable(gl.BLEND); gl.depthMask(o.fel != 2 && o.fel != 3); }
    if (o.fel == 3) gl.disable(gl.DEPTH_TEST); else gl.enable(gl.DEPTH_TEST);
    gl.uniform1i(U.cuOase, o.oase ? 1 : 0);
    if (o.oase) { gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA32F, 4, o.oase.length / 16, 0, gl.RGBA, gl.FLOAT, new Float32Array(o.oase)); }
    gl.uniformMatrix4fv(U.M, false, o.M ?? [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
    gl.drawElements(gl.TRIANGLES, m.ni, gl.UNSIGNED_SHORT, 0);
  }
  gl.depthMask(true); return tri;
}
const lumina = { curba: [0, 0, 0, 1e6], ceata: [1, 1, 1, 0], soare: [.45, .72, .53, 0], sus: [.62, .68, .78, 1], jos: [.42, .38, .42, 1], culSoare: [.52, .47, .38, 0], rim: .5 };
/// Planșă cu modele: fiecare din unghiurile cerute. `la`: [nume, unghi, inaltime?, zoom?]
function plansa(l, col, lat, inalt) {
  start(col * lat, Math.ceil(l.length / col) * inalt); for (const m in window.date) incarca(m, window.date[m]);
  l.forEach(([nume, unghi = 25, sus = 20, zoom = 1], i) => {
    const g = nume.split('+').map(n => modele[n]); const lo = [0, 1, 2].map(k => Math.min(...g.map(m => m.lo[k]))), hi = [0, 1, 2].map(k => Math.max(...g.map(m => m.hi[k])));
    const c = lo.map((v, k) => (v + hi[k]) / 2), r = Math.hypot(...lo.map((v, k) => hi[k] - v)) / 2 * 2.7 / zoom, a = unghi * Math.PI / 180, b = sus * Math.PI / 180;
    const e = [c[0] + r * Math.sin(a) * Math.cos(b), c[1] + r * Math.sin(b), c[2] + r * Math.cos(a) * Math.cos(b)];
    deseneaza({ V: priveste(e, c), P: perspectiva(32, lat / inalt), u: lumina, fundal: [.55, .72, .86], desene: nume.split('+').map(n => ({ m: n, fel: 0, oase: modele[n].no == 18 ? Array.from({ length: 18 }, (_, i) => i >= 16 ? Array(16).fill(0) : [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]).flat() : null })) }, (i % col) * lat, gl.canvas.height - (Math.floor(i / col) + 1) * inalt, lat, inalt);
  });
}
