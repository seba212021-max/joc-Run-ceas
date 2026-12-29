// node pictograme.mjs <modele> <Assets.xcassets> [planșă.png] : pictogramele din meniuri, randate din modelele jocului, cu fundal transparent
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path';
const { chromium } = createRequire(import.meta.url)('playwright');
const [dir, iesire, plansa] = process.argv.slice(2);
// nume: [model, unghi, de sus, mărimea imaginii, cât se ridică capacul]
const L = { ic_aur: ['ic_aur', 18, 8, 64], ic_diamant: ['ic_diamant', 14, 14, 64], ic_cheie: ['ic_cheie', 20, 8, 64, 0, 35], ic_fragment: ['ic_fragment', 16, 10, 64],
  ic_magnet: ['put_magnet', 14, 6, 80], ic_casca: ['put_casca', 14, 10, 80], ic_aurDublu: ['put_aurDublu', 10, 6, 80], ic_avion: ['put_avion', 12, 8, 80], ic_scorDublu: ['put_scorDublu', 10, 6, 80],
  ...Object.fromEntries([0, 1, 2].flatMap(i => [[`ic_cufar_${i}`, [`cufar_${i}`, 28, 20, 112, 0]], [`ic_cufar_${i}_deschis`, [`cufar_${i}`, 28, 24, 160, 105]]])) };
const date = {}; for (const [m] of Object.values(L)) date[m] ??= fs.readFileSync(path.join(dir, m + '.zm')).toString('base64');
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const p = await b.newPage(); p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
await p.setContent('<body></body>'); await p.addScriptTag({ path: path.join(import.meta.dirname, 'randare.js') });
const rez = await p.evaluate(([date, L]) => {
  const N = 640; start(N, N); for (const m in date) incarca(m, date[m]);
  const u = { curba: [0, 0, 0, 1e6], ceata: [1, 1, 1, 0], soare: [-.42, .62, .66, 0], sus: [.80, .84, .96, 1], jos: [.52, .44, .56, 1], culSoare: [.62, .54, .42, 1], rim: .8 };
  const poza = (m, V, P, oase, M, f) => { deseneaza({ V, P, u, fundal: [f, f, f], desene: [{ m, fel: 0, oase, M }] }); const q = new Uint8Array(N * N * 4); gl.readPixels(0, 0, N, N, gl.RGBA, gl.UNSIGNED_BYTE, q); return q; };
  const r = {};
  for (const n in L) {
    const [m, unghi, sus, px, cap = 0, rot = 0] = L[n], g = modele[m], a = unghi * Math.PI / 180, s = sus * Math.PI / 180, c = [0, 1, 2].map(k => (g.lo[k] + g.hi[k]) / 2), raza = Math.hypot(...[0, 1, 2].map(k => g.hi[k] - g.lo[k])) * 2.6;
    const V = priveste([c[0] + raza * Math.sin(a) * Math.cos(s), c[1] + raza * Math.sin(s), c[2] + raza * Math.cos(a) * Math.cos(s)], c), P = perspectiva(38, 1);
    let oase = null, M;
    if (g.no == 2) { const t = -cap * Math.PI / 180, [x, y, z] = [g.oase[3], g.oase[4], g.oase[5]], k = Math.cos(t), q = Math.sin(t); oase = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, k, q, 0, 0, -q, k, 0, 0, y - k * y + q * z, z - q * y - k * z, 1]; }
    if (rot) { const k = Math.cos(rot * Math.PI / 180), q = Math.sin(rot * Math.PI / 180); M = [k, q, 0, 0, -q, k, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; }
    // transparența reiese din diferența dintre fundalul negru și cel alb, deci marginile rămân netede
    const A = poza(m, V, P, oase, M, 0), B = poza(m, V, P, oase, M, 1), im = new ImageData(N, N); let x0 = N, x1 = 0, y0 = N, y1 = 0;
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const i = (y * N + x) * 4, j = ((N - 1 - y) * N + x) * 4, al = 255 - Math.max(0, (B[i] - A[i] + B[i + 1] - A[i + 1] + B[i + 2] - A[i + 2]) / 3); if (al < 2) continue;
      for (let k = 0; k < 3; k++) im.data[j + k] = Math.min(255, A[i + k] * 255 / al); im.data[j + 3] = al;
      const Y = N - 1 - y; if (x < x0) x0 = x; if (x > x1) x1 = x; if (Y < y0) y0 = Y; if (Y > y1) y1 = Y;
    }
    const t = Object.assign(document.createElement('canvas'), { width: N, height: N }); t.getContext('2d').putImageData(im, 0, 0);
    const o = Object.assign(document.createElement('canvas'), { width: px, height: px }), q = o.getContext('2d'), lat = Math.max(x1 - x0, y1 - y0) + 4, k = px / lat; q.imageSmoothingQuality = 'high';
    q.drawImage(t, x0 - (lat - (x1 - x0)) / 2, y0 - (lat - (y1 - y0)) / 2, lat, lat, 0, 0, px, px); r[n] = o.toDataURL('image/png');
  }
  return r;
}, [date, L]);
for (const n in rez) {
  const d = path.join(iesire, n + '.imageset'); fs.mkdirSync(d, { recursive: true }); fs.writeFileSync(path.join(d, n + '.png'), Buffer.from(rez[n].split(',')[1], 'base64'));
  fs.writeFileSync(path.join(d, 'Contents.json'), JSON.stringify({ images: [{ filename: n + '.png', idiom: 'universal', scale: '2x' }], info: { author: 'xcode', version: 1 } }, null, 2) + '\n');
}
if (plansa) { await p.setViewportSize({ width: 900, height: 420 }); await p.setContent('<body style="margin:0;background:#1B1A28">' + Object.values(rez).map(x => `<img src="${x}" style="width:120px;height:120px;margin:4px">`).join('') + Object.values(rez).map(x => `<img src="${x}" style="width:28px;height:28px;margin:4px">`).join('')); await p.screenshot({ path: plansa }); }
await b.close();
