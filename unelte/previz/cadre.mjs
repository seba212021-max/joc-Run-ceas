// node cadre.mjs <modele> <cadre.json> <ieșire.png> <coloane> [scară]: planșă cu cadre din joc la 416 × 496
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path';
const { chromium } = createRequire(import.meta.url)('playwright');
const [dir, f, iesire, col = '4', scara = '1'] = process.argv.slice(2);
const cadre = JSON.parse(fs.readFileSync(f)), date = {};
for (const c of cadre) for (const d of c.desene) date[d.m] ??= fs.readFileSync(path.join(dir, d.m + '.zm')).toString('base64');
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const p = await b.newPage(); p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
await p.setContent('<body></body>'); await p.addScriptTag({ path: path.join(import.meta.dirname, 'randare.js') });
const url = await p.evaluate(([date, cadre, col, s]) => {
  const W = Math.round(416 * s), H = Math.round(496 * s), n = Math.min(col, cadre.length); start(W * n, H * Math.ceil(cadre.length / n)); for (const m in date) incarca(m, date[m]);
  cadre.forEach((c, i) => {
    c.V = priveste(c.ochi, c.tinta); const k = Math.cos(c.ruliu), q = Math.sin(c.ruliu); c.V = inmulteste(new Float32Array([k, q, 0, 0, -q, k, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]), c.V);
    c.P = perspectiva(c.unghi, 416 / 496); deseneaza(c, (i % n) * W, gl.canvas.height - (Math.floor(i / n) + 1) * H, W, H);
  });
  return document.getElementById('c').toDataURL('image/png');
}, [date, cadre, +col, +scara]);
fs.writeFileSync(iesire, Buffer.from(url.split(',')[1], 'base64')); await b.close();
