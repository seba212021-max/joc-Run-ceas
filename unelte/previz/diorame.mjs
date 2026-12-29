// node diorame.mjs <modele> <vitrina.json> <Assets.xcassets> [planșă.png] : imaginile lumilor din lista de lumi, câte un cadru „f0” pentru fiecare lume, în ordine
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path';
const { chromium } = createRequire(import.meta.url)('playwright');
const [dir, f, iesire, plansa] = process.argv.slice(2);
const cadre = JSON.parse(fs.readFileSync(f)), date = {};
for (const c of cadre) for (const d of c.desene) date[d.m] ??= fs.readFileSync(path.join(dir, d.m + '.zm')).toString('base64');
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const p = await b.newPage(); p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
await p.setContent('<body></body>'); await p.addScriptTag({ path: path.join(import.meta.dirname, 'randare.js') });
const rez = await p.evaluate(([date, cadre]) => {
  const w = 368, h = 148, k = 3; start(w * k, h * k); for (const m in date) incarca(m, date[m]);
  return cadre.map(c => {
    const o = [0.6, 4.2, 9.6], t = [0.6, 2.95, -10]; c.V = priveste(o, t); c.P = perspectiva(26.5, w / h); deseneaza(c, 0, 0, w * k, h * k);
    const q = Object.assign(document.createElement('canvas'), { width: w, height: h }), x = q.getContext('2d'); x.imageSmoothingQuality = 'high'; x.drawImage(document.getElementById('c'), 0, 0, w, h); return q.toDataURL('image/jpeg', .88);
  });
}, [date, cadre]);
rez.forEach((r, i) => {
  const n = `lume_${i}`, d = path.join(iesire, n + '.imageset'); fs.mkdirSync(d, { recursive: true }); fs.writeFileSync(path.join(d, n + '.jpg'), Buffer.from(r.split(',')[1], 'base64'));
  fs.writeFileSync(path.join(d, 'Contents.json'), JSON.stringify({ images: [{ filename: n + '.jpg', idiom: 'universal', scale: '2x' }], info: { author: 'xcode', version: 1 } }, null, 2) + '\n');
});
if (plansa) { await p.setViewportSize({ width: 1130, height: 620 }); await p.setContent('<body style="margin:0;background:#12111D">' + rez.map(x => `<img src="${x}" style="margin:3px">`).join('')); await p.screenshot({ path: plansa }); }
await b.close();
