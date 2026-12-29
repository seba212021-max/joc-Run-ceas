// node plansa.mjs <folder modele> <ieșire.png> <coloane> <lățime> <înălțime> nume[:unghi[:sus[:zoom]]] …
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path';
const { chromium } = createRequire(import.meta.url)('playwright');
const [dir, iesire, col, w, h, ...l] = process.argv.slice(2);
const cer = l.map(x => { const [n, ...r] = x.split(':'); return [n, ...r.map(Number)]; });
const date = {}; for (const [n] of cer) for (const m of n.split('+')) date[m] = fs.readFileSync(path.join(dir, m + '.zm')).toString('base64');
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
const p = await b.newPage(); p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
await p.setContent('<body></body>'); await p.addScriptTag({ path: path.join(import.meta.dirname, 'randare.js') });
const url = await p.evaluate(([date, cer, c, w, h]) => { window.date = date; plansa(cer, c, w, h); return document.getElementById('c').toDataURL('image/png'); }, [date, cer, +col, +w, +h]);
fs.writeFileSync(iesire, Buffer.from(url.split(',')[1], 'base64')); await b.close();
