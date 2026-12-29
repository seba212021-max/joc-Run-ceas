"""Piese comune pentru drumurile și obstacolele lumilor 2–10. Semnele sunt mereu aceleași: galben = sari, albastru = aluneci, roșu cu X = ocolești."""
import math, random
import comune
from comune import GALBEN, ALBASTRU, ROSU, dungi_sus, semn_jos, semn_x
from personaje import simetric
from recuzita import *

M = Model


def cale(m, c, rosturi=5, margine=None, linie=None, borduri=.16, lat=4.9, trotuar=None, lum=0, c2=None):
    """Drum pe trei benzi. `linie` = despărțitorul benzilor (lumină `lum`), `margine` = bordura, `trotuar` = fâșia până la decor."""
    d0 = hexa(c); d1 = hexa(c2) if c2 else intuneca(d0, .93); k = rosturi if aproape() else 5; z = [20 * i / k for i in range(k + 1)]
    m.banda([-3.2, -1.0, 1.0, 3.2], z, 0, lambda i, j: d0 if (i + j) % 2 else d1)
    if linie: [m.banda([s - .06, s + .06], [q, q + 2.6], .015, lambda i, j: linie, lumina=lum) for s in (-1, 1) for q in range(1, 20, 5)]
    g = hexa(margine or trotuar); t = hexa(trotuar) if trotuar else None; q = 5 if aproape() else 2; zt = [20 * i / q for i in range(q + 1)]
    for s in (-1, 1):
        x = [3.2, 3.21, 3.5] + ([lat] if t else []); x = [v * s for v in x]; x = x if s > 0 else x[::-1]
        m.banda(x, zt, lambda u: 0 if abs(u) < 3.205 else borduri, lambda i, j: g if (i < 2 if s > 0 else i >= (1 if t else 0)) else t if j % 2 else intuneca(t, .93))


def teren(m, c, c2=None, lat=4.9, departe=17, y=.1, inalt=None, nx=5, nz=6, **k):
    a, b = hexa(c), hexa(c2) if c2 else intuneca(hexa(c), .84); h = inalt or (lambda x, z: .3 * max(0, abs(x) - 9) / 8 * (1 + .6 * math.sin(z * .628 + x)))
    if not aproape(): nx, nz = max(2, nx // 2), max(3, nz // 2)
    k.setdefault("luciu", .04)
    for u, v in ((-departe, -lat), (lat, departe)): m.grila(u, v, 0, 20, nx, nz, lambda p, n: amesteca(b, a, .5 + .5 * math.sin(p.z * .628) * math.cos(p.x * .7)), y=y, inalt=h, **k)


def apa(m, c="#2FC4E8", c2="#7DE8F4", x0=4.9, x1=17, y=-.5, parti=(-1, 1)):
    for s in parti: a, b = sorted((s * x0, s * x1)); m.grila(a, b, 0, 20, 4 if aproape() else 2, 8 if aproape() else 4, lambda p, n: amesteca(hexa(c), hexa(c2), max(0, math.sin(p.z * .628 * 2 + p.x * .8)) ** 2), y=y, luciu=.8, lumina=.18)


def pana(l=4, h=1.7, w=.95):
    from lume_0 import _pana
    return _pana(l, h, w)


def rampa(c, sus, sageti="#FFFFFF"):
    def f():
        m = M(""); m.bm(pana(), c, neted=False, luciu=.4, grad=lambda p, n: hexa(sus) if n.y > .5 else hexa(c))
        for i in range(3): z = .7 + i * 1.05; [m.cutie((s * .32, z / 4 * 1.7 + .03, z + .1), (.75, .03, .2), sageti, rot=(-23, -s * 30, 0), r=0, lumina=.7) for s in (-1, 1)]
        return m
    return f


def placuta(m, y, z, c=None, w=1.76, h=.9):
    """Tăblița albastră sub care se alunecă."""
    m.cutie((0, y, z), (w, h, .12), c or ALBASTRU, r=.05, luciu=.6, lumina=.15); semn_jos(m, y, z - .08)


def oase_sef(corp, elice, carma, trapa, pilot): return [(0, corp, 0), elice, carma, trapa, pilot]


def pilot(m, p, k=.62):
    from lume_0 import pilot as f
    f(m, 4, p, k)



def siluete_dealuri(c, h=(14, 24), l=(16, 24), n=17, sam=2):
    def f(m):
        r = random.Random(sam)
        for i in range(n): a = math.radians(-60 + i * 120 / (n - 1)); d = 172; m.sfera((d * math.sin(a), -9, d * math.cos(a)), (r.uniform(*l), r.uniform(*h), 9), c[i % len(c)], n=9, m=5, taie=.3)
    return f


def siluete_munti(c, h=(24, 44), n=15, sam=3, varf=None, trunchi=0.05):
    def f(m):
        r = random.Random(sam)
        for i in range(n):
            a = math.radians(-56 + i * 112 / (n - 1)); d = 172; hh = r.uniform(*h); w = r.uniform(15, 22); p = (d * math.sin(a), -8, d * math.cos(a))
            m.strung(p, [(w, 0), (w * .6, hh * .45), (w * max(.16, trunchi), hh * .92), (w * trunchi, hh)], c[i % len(c)], n=7, neted=False, rot=(0, r.uniform(0, 50), 0))
            if varf: m.strung(p, [(w * .42, hh * .66), (w * .18, hh * .93), (.02, hh * 1.03)], varf, n=7, neted=False, capace=False)
    return f


def siluete_oras(c, ferestre, h=(18, 52), sam=4, n=30):
    def f(m):
        r = random.Random(sam)
        for i in range(n):
            a = math.radians(-54 + i * 108 / (n - 1)); d = 174; hh = r.uniform(*h); w = r.uniform(9, 14); g = -math.degrees(-a)
            m.cutie((d * math.sin(a), hh / 2 - 8, d * math.cos(a)), (w, hh, 6), c[i % len(c)], rot=(0, math.degrees(a), 0), r=0)
            for k in range(4): u, v = r.uniform(-.36, .36) * w, r.uniform(.25, .92) * hh - 8; dd = 169; m.cutie((dd * math.sin(a) + u * math.cos(a), v, dd * math.cos(a) - u * math.sin(a)), (1.5, 2.4, .5), ferestre[r.randrange(len(ferestre))], rot=(0, math.degrees(a), 0), r=0)
    return f
