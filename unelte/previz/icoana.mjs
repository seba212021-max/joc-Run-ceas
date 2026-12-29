// node icoana.mjs <folder modele> <ieșire.png> : iconița aplicației, fața lui Zori pe un răsărit
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import { execFileSync } from 'child_process'; import os from 'os';
const { chromium } = createRequire(import.meta.url)('playwright');
const [dir, iesire] = process.argv.slice(2), tmp = path.join(os.tmpdir(), 'zori-icoana.png');
execFileSync('node', [path.join(import.meta.dirname, 'plansa.mjs'), dir, tmp, '1', '2400', '2400', 'p0_0:168:4:1.0']);
const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1024, height: 1024 } });
const url = await p.evaluate(async src => {
  const im = new Image(); im.src = src; await im.decode();
  const a = Object.assign(document.createElement('canvas'), { width: 2400, height: 2400 }), x = a.getContext('2d'); x.drawImage(im, 0, 0);
  const d = x.getImageData(0, 0, 2400, 2400), q = d.data, f = [q[0], q[1], q[2]];
  let sus = 2400, st = 2400, dr = 0;
  for (let i = 0; i < q.length; i += 4) if (Math.abs(q[i] - f[0]) + Math.abs(q[i + 1] - f[1]) + Math.abs(q[i + 2] - f[2]) < 14) q[i + 3] = 0;
    else { const y = i / 9600 | 0, X = i / 4 % 2400; if (y < sus) sus = y; if (y < 900) { if (X < st) st = X; if (X > dr) dr = X; } }
  x.putImageData(d, 0, 0);
  const c = Object.assign(document.createElement('canvas'), { width: 1024, height: 1024 }), g = c.getContext('2d');
  const l = g.createLinearGradient(0, 0, 0, 1024); l.addColorStop(0, '#6A4BE0'); l.addColorStop(.55, '#FF7FA0'); l.addColorStop(1, '#FFC24A'); g.fillStyle = l; g.fillRect(0, 0, 1024, 1024);
  g.translate(512, 640); g.fillStyle = 'rgba(255,240,170,.35)'; for (let i = 0; i < 14; i++) { g.rotate(Math.PI / 7); g.beginPath(); g.moveTo(0, 0); g.lineTo(-90, -1100); g.lineTo(90, -1100); g.fill(); } g.setTransform(1, 0, 0, 1, 0, 0);
  g.fillStyle = '#FFE27A'; g.beginPath(); g.arc(512, 600, 400, 0, 7); g.fill();
  const w = dr - st, k = 860 / w; g.shadowColor = 'rgba(60,10,50,.45)'; g.shadowBlur = 40; g.shadowOffsetY = 14; g.imageSmoothingQuality = 'high';
  g.drawImage(a, 512 - (st + w / 2) * k, 130 - sus * k, 2400 * k, 2400 * k); return c.toDataURL('image/png');
}, 'data:image/png;base64,' + fs.readFileSync(tmp).toString('base64'));
fs.writeFileSync(iesire, Buffer.from(url.split(',')[1], 'base64')); await b.close();
