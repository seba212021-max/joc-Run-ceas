"""Cele 23 de facilități: fiecare parte are șase stadii (0 = ruină … 5 = la maximum). Numele modelelor: f<facilitate>_<parte>_<nivel>.

Aici sunt lumile 1–5; restul este în cladiri_2.py. Camera privește dinspre -z.
"""
import math, random
from trusa import Model, amesteca, hexa, intuneca
from recuzita import *
from zidarie import *
from zidarie import scara


def M(f):
    """Parte construită cu f(m, n)."""
    def g(n): m = Model(""); f(m, n); return m
    return g


# ---------------------------------------------------------------- 1. Cartierul: casa cu atelier
@M
def casa_pereti(m, n): corp(m, (-.6, 0, 1), (5.4, 3.3, 4.4), n, "#FFD98A", sam=2); n >= 4 and [m.cutie((-.6 + s * 2.0, 2.98, -1.3), (.5, .16, .3), "#FF9E8A", r=.02) for s in (-1, 1)]
@M
def casa_acop(m, n): acoperis(m, (-.6, 3.3, 1), 5.6, 5.4, 2.1, n, "#E8502F", horn=n > 0)
@M
def casa_usi(m, n): usa(m, (-.6, .2, -1.22), 1.15, 2.1, n, "#2F7DD1"); [geam(m, (-.6 + s * 1.8, 1.85, -1.22), 1.0, 1.15, n, "#2FA58A") for s in (-1, 1)]
@M
def casa_atelier(m, n):
    x = 4.35; corp(m, (x, 0, 1.4), (2.9, 2.5, 3.2), n, "#8FD0E8", sam=5)
    if n: m.cutie((x, 2.72, 1.2), (3.3, .2, 3.9), cul("#3D6FD1", n), rot=(-9, 0, 0), r=.03)
    if n == 0: return
    m.panou((x, 1.15, -.23), 2.0, 2.0, "#4A3A55" if n < 3 else "#FFE7A8", "-z", lumina=0 if n < 3 else .35)
    m.cutie((x, .75, -.75), (1.9, .12, .7), cul(LEMN, n), r=.02); [m.cutie((x + s * .8, .37, -.75), (.12, .74, .5), cul(LEMN, n), r=0) for s in (-1, 1)]
    if n >= 2: m.cutie((x - .5, .95, -.75), (.45, .3, .35), "#E63950", r=.03); m.cil((x + .3, .92, -.75), .12, .24, "#FFD21F", n=7)
    if n >= 3: m.cil((x + 1.05, 1.9, -.35), .34, .12, "#6B7086", n=10, rot=(90, 0, 0), luciu=.9); m.cil((x + 1.05, 1.9, -.42), .14, .1, AUR, n=8, rot=(90, 0, 0))
    if n >= 4: m.cutie((x, 2.35, -.4), (2.5, .5, .16), "#FF7A3D", r=.05); stea(m, (x, 2.35, -.52), .2, "#FFFFFF")
    if n >= 5: ghirlanda(m, (x - 1.5, 2.6, -.8), (x + 1.5, 2.6, -.8), 6, .25)
@M
def casa_gradina(m, n):
    x0, x1 = -6.2, -3.7
    m.banda([x0, x1], [-3.2, -.2], .06, lambda i, j: "#8A7458" if n < 2 else "#7A5636")
    if n == 0: [buruieni(m, (x0 + .7 + i * 1.1, .05, -1.6 + .4 * (i % 2)), 4, i) for i in range(2)]; m.adauga(piatra(.3, "#8D8590", 3), (-4.4, 0, -2.6)); m.cutie((-5, .25, -3.2), (1.5, .1, .1), "#7A6552", rot=(0, 0, 12), r=0); return
    for i in range(3): m.cutie(((x0 + x1) / 2, .14, -2.6 + i * .95), (2.1, .2, .5), "#6E4C2F", r=.04); flori(m, x0 + .3, x1 - .3, -2.75 + i * .95, -2.45 + i * .95, [0, 3, 5, 7, 8, 9][n] , i + 2, (("#8BE04A", "#5DB83A") if n < 2 else ("#FF5C8A", "#FFD21F", "#FFFFFF", "#B45CFF")), r=.11 if n < 4 else .15)
    if n >= 2: m.adauga(gard(2.7, .55, ALB, n=5), ((x0 + x1) / 2, 0, -3.35), (0, 90, 0))
    if n >= 3: m.adauga(copac("#57C83F", h=3.0, r=.8, forme=2, sam=3), (-5.2, 0, 1.2)); [m.sfera((-5.2 + .7 * math.cos(a), 2.1 + .3 * math.sin(a * 2), 1.2 - .75 * abs(math.sin(a)) - .1), .13, "#FF3B3B", n=5, m=3) for a in (.5, 1.4, 2.5)]
    if n >= 4: m.cil((-4.1, .5, -.1), .1, 1.0, LEMN, n=5); m.adauga(casuta_pasari(), (-4.1, 1.0, -.1))
    if n >= 5: m.strung((-5.0, 0, -.1), [(.55, 0), (.5, .25), (.12, .35), (.12, .8), (.4, .95), (.4, 1.05), (.02, 1.0)], "#E8E4F2", n=10, luciu=.8); m.cil((-5.0, 1.04, -.1), .34, .04, "#6FD8FF", n=10, luciu=1, lumina=.4)
def casuta_pasari(c="#5CC0F0"):
    m = Model(""); m.cutie((0, .22, 0), (.4, .42, .4), c, r=.03); m.cutie((-.13, .5, 0), (.36, .06, .5), "#E63950", rot=(0, 0, 38), r=0); m.cutie((.13, .5, 0), (.36, .06, .5), "#E63950", rot=(0, 0, -38), r=0); m.cil((0, .24, -.21), .08, .04, "#3A2D44", n=7, rot=(90, 0, 0)); return m
@M
def casa_turnulet(m, n):
    p = (-3.5, 0, 1.6); turn(m, p, 1.0, 5.0, n, "#FFB59A", sam=4, trim=ALB)
    if n: con(m, (-3.5, 5.0, 1.6), 1.0, 1.9, n, "#3D6FD1"); geam(m, (-3.5, 3.9, .62), .6, .85, n, flori="#FFD21F")
    if n >= 3: geam(m, (-3.5, 2.1, .55), .55, .8, n)


# ---------------------------------------------------------------- 2. Orașul neon: sala de jocuri
NM, NC, NV = "#FF3FA8", "#2FE6FF", "#8B5CFF"
def neon(m, p, d, c, n): m.cutie(p, d, c if n > 1 else "#6E6480", r=0, lumina=[0, 0, .55, .8, .9, 1][n], umbra=False)
@M
def neon_cladire(m, n):
    corp(m, (0, 0, 1.4), (7.4, 4.4, 4.2), n, "#4A3A8C", trim="#6E5AC8", sam=3)
    if n >= 2: [neon(m, (s * 3.62, 2.2, -.78), (.1, 4.2, .1), NC, n) for s in (-1, 1)]
    if n >= 3: neon(m, (0, 4.42, -.85), (7.4, .1, .1), NM, n)
    if n >= 4: [geam(m, (s * 2.7, 3.2, -.73), 1.0, .9, n, NV, NM) for s in (-1, 1)]
    if n >= 5: [neon(m, (0, .6 + i * .22, -.76), (7.2, .05, .06), (NM, NC)[i % 2], n) for i in range(2)]
@M
def neon_firma(m, n):
    y = 3.35
    if n == 0: m.cutie((-.4, 1.9, -.95), (3.0, .9, .2), "#5A5468", rot=(0, 0, 17), r=.04); m.cil((1.6, 3.5, -.8), .05, 1.2, "#6E6480", n=4, rot=(0, 0, 30)); return
    m.cutie((0, y, -.95), (3.7, 1.1, .28), "#1D1640", r=.1); [neon(m, (0, y + s * .5, -1.12), (3.5, .08, .06), NM, n) for s in (-1, 1)]; [neon(m, (s * 1.75, y, -1.12), (.08, 1.0, .06), NM, n) for s in (-1, 1)]
    l = [0, 0, .7, .9, 1, 1][n]; c = lambda q: q if n > 1 else "#7A7290"
    for i, k in enumerate("ZORI"):      # litere din bare
        x = (i - 1.5) * .78
        B = {"Z": [(0, .28, .44, .1, 0), (0, -.28, .44, .1, 0), (0, 0, .62, .1, 52)], "O": [(0, .28, .4, .1, 0), (0, -.28, .4, .1, 0), (-.18, 0, .1, .6, 0), (.18, 0, .1, .6, 0)], "R": [(-.18, 0, .1, .66, 0), (0, .28, .36, .1, 0), (.18, .15, .1, .32, 0), (0, 0, .36, .1, 0), (.08, -.17, .1, .4, 28)], "I": [(0, 0, .11, .66, 0)]}[k]
        for a, b, w, h, u in B: m.cutie((x + a, y + b, -1.14), (w, h, .08), c((NC, "#FFE14A", NC, "#FFE14A")[i]), rot=(0, 0, u), r=0, lumina=l)
    if n >= 3: stea(m, (-2.15, y + .3, -1.1), .42, "#FFE14A"); stea(m, (2.15, y + .3, -1.1), .42, "#FFE14A")
    if n >= 4: m.placa((0, y + 1.05, -1), [(-1.1, -.3), (-.7, .5), (-.35, 0), (0, .75), (.35, 0), (.7, .5), (1.1, -.3)], .16, AUR, luciu=1, lumina=.5)
    if n >= 5: [m.sfera((-1.8 + .4 * i, y + .72 * (1 if i % 2 else -1) * 1.0, -1.15), .09, ("#FF5C5C", "#FFE14A", "#5CFFB0")[i % 3], n=5, m=3, lumina=1) for i in range(10)]
@M
def neon_intrare(m, n):
    if n == 0: usa(m, (0, .2, -.72), 1.9, 2.2, 0); m.cutie((-1.7, .25, -1.6), (1.4, .1, .5), "#6E6480", rot=(0, 30, 8), r=0); return
    m.cutie((0, 1.3, -.8), (2.5, 2.5, .22), cul("#6E5AC8", n), r=.05); [(m.panou((s * .5, 1.2, -.94), .92, 2.1, "#5A5468" if n == 1 else "#37E0FF", "-z", lumina=[0, 0, .3, .5, .6, .7][n]), m.cutie((s * .12, 1.2, -.98), (.06, .6, .06), AUR, r=0)) for s in (-1, 1)]
    if n >= 2: m.banda([-1.1, 1.1], [-3.4, -.8], .05, lambda i, j: "#D6246E"); m.cutie((0, 2.75, -1.5), (3.0, .2, 1.6), NV, r=.06); neon(m, (0, 2.75, -2.32), (3.0, .16, .06), NC, n)
    if n >= 3: [(m.cil((s * 1.35, .55, -z), .06, 1.0, AUR, n=6, luciu=1), m.sfera((s * 1.35, 1.1, -z), .11, AUR, n=6, m=4, luciu=1)) for s in (-1, 1) for z in (1.5, 3.2)]
    if n >= 4: [m.tub([(s * 1.35, 1.0, -1.5), (s * 1.35, .72, -2.35), (s * 1.35, 1.0, -3.2)], .05, NM, n=5) for s in (-1, 1)]
    if n >= 5: [neon(m, (s * (1.32 + .16 * k), 1.3, -.86 + .03 * k), (.07, 2.6, .07), (NM, "#FFE14A")[k], n) for s in (-1, 1) for k in (0, 1)]
def automat(c, n, e="#5CFFE0"):
    m = Model(""); q = cul(c, n); m.cutie((0, .5, 0), (.85, 1.0, .8), q, r=.05); m.cutie((0, 1.02, -.12), (.85, .12, .75), intuneca(q, .7), rot=(14, 0, 0), r=0); m.cutie((0, 1.5, .12), (.85, .9, .55), q, r=.05)
    m.panou((0, 1.5, -.17), .66, .6, "#2A2438" if n < 2 else e, "-z", lumina=0 if n < 2 else .75); m.cutie((0, 2.02, .0), (.88, .24, .75), "#5A5468" if n < 2 else "#FFE14A", r=.03, lumina=0 if n < 3 else .7)
    if n > 1: m.sfera((-.2, 1.2, -.3), .09, "#FF3B3B", n=6, m=4); m.sfera((.18, 1.12, -.36), .06, "#FFE14A", n=5, m=3); m.sfera((.32, 1.12, -.36), .06, "#4AE04A", n=5, m=3)
    return m
@M
def neon_jocuri(m, n):
    L = [(-5.3, .9, "#FF5C8A"), (-4.35, .9, "#3D8BFF"), (4.4, .9, "#FFA23D"), (5.35, .9, "#5CD65C")]
    if n == 0: m.adauga(automat("#FF5C8A", 0), (-4.9, .3, .4), (74, 25, 0)); m.adauga(automat("#3D8BFF", 0), (4.8, 0, .9), (0, -20, 9)); return
    for i, (x, z, c) in enumerate(L[:1 + n]): m.adauga(automat(c, n, (NC, "#FFE14A", "#7CFF6B", NM)[i]), (x, 0, z), (0, 0 if n > 1 else i * 14 - 10, 0))
    if n >= 3: m.cutie((-4.85, .04, .4), (2.6, .08, 2.2), "#2E2560", r=0); m.cutie((4.85, .04, .4), (2.6, .08, 2.2), "#2E2560", r=0)
    if n >= 4: m.cutie((-4.85, .14, -1.7), (1.7, .2, 1.3), "#1D1640", r=.05); [m.panou((-4.85 + a, .26, -1.7 + b), .48, .36, c, "y", lumina=.9) for a, b, c in ((-.5, 0, NM), (.5, 0, NC), (0, -.4, "#FFE14A"), (0, .4, "#7CFF6B"))]
    if n >= 5: m.cutie((4.85, .8, -1.7), (1.3, 1.6, 1.1), NV, r=.06); m.cutie((4.85, 1.3, -1.8), (1.1, .9, 1.0), "#BFF4FF", r=.03, lumina=.4); [m.sfera((4.5 + .23 * i, 1.0, -2.28), .15, ("#FF5C8A", "#FFE14A", "#5CD65C", "#FF9A3D")[i], n=6, m=4) for i in range(4)]
@M
def neon_terasa(m, n):
    y = 4.55
    if n == 0: moloz(m, (-1.6, .9, -.2), .8, 5, "#6E6480"); m.cutie((-2.2, 1.6, .2), (.1, 1.5, .1), "#6E6480", rot=(0, 0, 25), r=0); return
    podea(m, -3.4, 3.4, -.5, 2.6, y + .12, n, "#7A6AC8", piloni=False); balustrada(m, (-3.4, -.5), (3.4, -.5), y + .1, n, .6, NC)
    if n >= 2: [(m.cil((x, y + .5, .5), .07, .8, "#E8E4F2", n=5), m.cil((x, y + .92, .5), .55, .08, "#FFFFFF", n=10), m.cil((x, y + 1.5, .5), .04, 1.2, "#E8E4F2", n=4), m.strung((x, y + 2.0, .5), [(1.0, 0), (.03, .45)], c, n=8)) for x, c in ((-2.1, NM), (2.1, "#FFE14A"))]
    if n >= 3: [m.cutie((x + s * .75, y + .35, .5), (.4, .5, .4), NC, r=.05) for x in (-2.1, 2.1) for s in (-1, 1)]
    if n >= 4: ghirlanda(m, (-3.4, y + 1.5, -.4), (3.4, y + 1.5, -.4), 10, .3); [m.cil((s * 3.4, y + .8, -.4), .05, 1.5, "#E8E4F2", n=4) for s in (-1, 1)]
    if n >= 5: m.cutie((0, y + .55, 1.8), (1.9, .9, .7), "#1D1640", r=.05); [m.cil((s * .55, y + 1.02, 1.8), .3, .06, "#E8E4F2", n=10, luciu=1) for s in (-1, 1)]; neon(m, (0, y + .6, 1.42), (1.7, .08, .05), NM, n)
@M
def neon_holograma(m, n):
    y = 4.7; z = 2.9
    m.cil((0, y - .1, z) if n else (2.9, .25, -2.4), .75, .4, cul("#6E5AC8", n), n=10, r2=.6, rot=(0, 0, 0) if n else (20, 0, 14))
    if n == 0: return
    if n == 1: m.strung((0, y + .1, z), [(.4, 0), (.75, .9)], "#5A7480", n=8, capace=False); return
    m.strung((0, y + .1, z), [(.35, 0), (.9 + .1 * n, 1.0)], NC, n=10, capace=False, lumina=.45); s = .75 + .17 * n
    # capul lui Zori, din lumină
    m.sfera((0, y + 1.5 + s, z), (s, s * .85, s * .7), NM, n=12, m=8, lumina=.85); [m.strung((q * s * .72, y + 1.5 + s * 1.55, z), [(.38 * s, 0), (.03, .62 * s)], NM, n=6, rot=(0, 0, -q * 24), lumina=.85) for q in (-1, 1)]
    [m.sfera((q * s * .36, y + 1.52 + s * 1.05, z - s * .64), .13 * s, "#FFFFFF", n=7, m=4, lumina=1) for q in (-1, 1)]; m.sfera((0, y + 1.5 + s * .72, z - s * .66), (.34 * s, .2 * s, .16 * s), "#FFD8F0", n=8, m=4, lumina=1)
    for k in range(n - 2): m.tor((0, y + 1.5 + s, z), s * (1.35 + .22 * k), .045, (NC, "#FFE14A", "#7CFF6B")[k], n=20, m=4, rot=(18 + 30 * k, 0, 14 - 26 * k), lumina=1)


# ---------------------------------------------------------------- 3. Insula: farul
FX, FZ = .4, 1.6
@M
def far_turn(m, n):
    turn(m, (FX, .9, FZ), 1.5, 6.4, n, "#FFF6EE", r2=1.0, benzi="#F0483E", sam=6)
    if n: usa(m, (FX, .95, FZ - 1.5), .8, 1.5, n, "#2F9FD8")
    if n >= 3: [geam(m, (FX, y, FZ - r), .5, .7, n, "#2F9FD8", "#FFD21F") for y, r in ((4.0, 1.27), (5.8, 1.12))]
@M
def far_lanterna(m, n):
    y = 7.3
    if n == 0: m.cil((3.0, .5, -1.4), .85, .9, "#8C8078", n=8, rot=(62, 0, 20)); m.strung((3.9, .1, -2.2), [(.8, 0), (.05, .6)], "#7A6E78", n=8, rot=(0, 0, 25)); return
    m.cil((FX, y + .1, FZ), 1.4, .22, cul("#3C5A80", n), n=12); m.cil((FX, y + .8, FZ), .72, 1.3, "#6F8794" if n == 1 else "#FFF0A0", n=10, lumina=[0, 0, .5, .7, .9, 1][n])
    for i in range(6): a = i * math.pi / 3; m.cil((FX + .78 * math.cos(a), y + .8, FZ + .78 * math.sin(a)), .05, 1.3, cul("#3C5A80", n), n=4)
    con(m, (FX, y + 1.45, FZ), .95, 1.0, max(1, min(n, 4)), "#F0483E", k=10)
    if n >= 2: m.tor((FX, y + .72, FZ), 1.35, .04, "#FFFFFF", n=14, m=4); [m.cil((FX + 1.35 * math.cos(i * math.pi / 5), y + .45, FZ + 1.35 * math.sin(i * math.pi / 5)), .035, .55, "#FFFFFF", n=4) for i in range(10)]
    if n >= 4: [m.strung((FX, y + .8, FZ), [(.12, .6), (.9 + .25 * (n - 4), 4.2)], "#FFF3B0", n=8, rot=(0, 0, q), capace=False, lumina=.75, umbra=False) for q in (84, -78)]
    if n >= 5: m.tor((FX, y + .24, FZ), 1.42, .07, AUR, n=14, m=4, luciu=1)
@M
def far_casa(m, n):
    x = -3.9; corp(m, (x, .5, 1.6), (3.2, 2.3, 2.8), n, "#8FE0E8", sam=7); acoperis(m, (x, 2.8, 1.6), 3.3, 3.4, 1.4, n, "#FF8A3D")
    usa(m, (x + .7, .6, .18), .8, 1.6, n, "#F0483E"); geam(m, (x - .6, 1.75, .18), .9, .85, n, "#FFFFFF")
    if n >= 5: m.tor((x + 1.7, 1.6, .1), .34, .09, "#FF5C3D", n=10, m=5, rot=(90, 0, 0))
@M
def far_ponton(m, n):
    podea(m, 2.6, 4.2, -4.0, .6, .55, n, "#C98B4F")
    if n >= 2: [(m.cil((x, .75, z), .1, .8, "#8A5A33", n=6), m.sfera((x, 1.2, z), .13, "#FFFFFF" if n < 5 else AUR, n=6, m=4)) for x in (2.6, 4.2) for z in (-3.9, -1.6)]
    if n >= 3: lampa(m, (4.2, .55, -2.8), n, 1.4)
    if n >= 4: m.adauga(butoi("#D9803A"), (2.95, .55, -.2), scara=.75); m.adauga(lada(.55), (3.75, .55, -.1))
    if n >= 5: ghirlanda(m, (2.6, 1.7, -3.9), (2.6, 1.7, .4), 7, .25); [m.cil((2.6, 1.2, z), .05, 1.3, "#8A5A33", n=4) for z in (-3.9, .4)]
@M
def far_barca(m, n):
    x, z = 5.6, -2.4
    if n == 0: m.sfera((x, .35, z), (.75, .4, 1.4), "#8C7B68", n=9, m=5, taie=-.2, rot=(0, 20, 160)); m.cutie((x - .3, .5, z), (.1, .1, 2.0), "#6E5E50", rot=(20, 30, 0), r=0); return
    q = cul("#2F8CD8", n); m.strung((x, .38, z), [(.02, -.38), (.42, -.3), (.72, .05), (.8, .34), (.7, .34), (.55, .05), (.02, 0)], q, n=12, scara=(1, 1, 2.0), luciu=.7); m.tor((x, .72, z), .77, .07, ALB if n < 5 else AUR, n=14, m=4, scara=(1, 1, 2.0), luciu=.8)
    [m.cutie((x, .6, z + s * .6), (1.25, .08, .3), cul(LEMN, n), r=0) for s in (-1, 1)]
    if n >= 2: m.cil((x, 2.0, z), .06, 3.0, LEMN, n=6); m.placa((x + .02, 2.15, z), [(.08, -1.1), (1.15, -.95), (.08, 1.3)], .05, "#FFFFFF" if n < 4 else "#FF7A5C", luciu=.2); m.placa((x - .02, 2.0, z), [(-.08, -.95), (-.8, -.85), (-.08, .95)], .05, "#FFE9C0")
    if n >= 3: m.tor((x - .72, .5, z - .3), .2, .07, "#FF5C3D", n=8, m=4, rot=(0, 0, 90))
    if n >= 4: stea(m, (x + .4, 1.75, z - .06), .22, "#FFFFFF")
    if n >= 5: steag(m, (x, 3.45, z), .7)
@M
def far_stanci(m, n):
    r = random.Random(4); c = cul("#A9A2AE", max(1, n))
    for i, (x, z, s) in enumerate([(FX - 2.0, .4, .8), (FX + 2.1, .7, .75), (FX - 1.1, -.4, .62), (FX + 1.0, -.35, .7), (FX, 2.8, 1.3), (-6.0, -.9, .6), (-5.3, -1.6, .42)]): m.adauga(piatra(s, c, i + 1, .8), (x, 0, z))
    m.cil((FX, .45, FZ), 2.2, .9, c, n=10, r2=1.8, grad=intuneca(c, .7))
    if n == 0: [m.tub([(x, .1, -1.4), (x + .2, .4, -1.7), (x + .6, .1, -1.9)], .07, "#5E7A4A", n=4) for x in (-4.4, -2.6)]; return
    if n >= 2: [m.adauga(tufa("#4FBF5A", .4, "#FFD21F", i), (x, .05, z)) for i, (x, z) in enumerate(((-2.4, -.9), (2.7, 1.8), (-5.9, .2)))]
    if n >= 3: scara(m, (FX, 0, -.9), 1.0, 4, n, pas=(.23, .3)); m.adauga(palmier(3.6, sam=2), (-5.9, 0, 2.6))
    if n >= 4: [(m.sfera((x, .16, z), .24, c2, n=7, m=4, taie=-.3), m.sfera((x, .24, z - .2), .07, "#FFFFFF", n=5, m=3)) for x, z, c2 in ((-3.4, -2.0, "#FF7A5C"), (1.5, -2.3, "#FFB53D"))]; stea(m, (-2.2, .1, -2.6), .3, "#FF8FB0")
    if n >= 5: m.strung((-.9, .05, -2.6), [(.38, 0), (.5, .25), (.44, .32), (.02, .28)], "#A8623A", n=8); m.sfera((-.9, .3, -2.6), (.42, .2, .42), AUR, n=8, m=4, luciu=1, lumina=.3); m.cutie((-.9, .7, -2.35), (.9, .12, .5), "#C97B3E", rot=(-58, 0, 0), r=.03)


# ---------------------------------------------------------------- 4. Pădurea: casa din copac
@M
def pom_copac(m, n):
    c = cul("#8A5A33", max(1, n)); m.strung((0, 0, 1.8), [(1.7, 0), (1.05, .7), (.85, 2.4), (.95, 4.2), (.6, 5.6)], c, n=12, grad=intuneca(c, .65))
    [m.tub([(.5 * s, .7, 1.4), (1.5 * s, .35, .7), (2.3 * s, 0, .1)], [.4, .24, .08], c, n=6) for s in (-1, 1)]; [m.tub([(.3 * s, 4.4, 1.8), (1.9 * s, 5.6, 1.9), (3.0 * s, 6.5, 2.0)], [.45, .3, .14], c, n=6) for s in (-1, 1)]
    g = "#8C8F4E" if n == 0 else "#7FA84A" if n == 1 else "#4FBF3A"
    for i, (x, y, z, r) in enumerate([(0, 7.6, 2.2, 1.9), (-2.6, 7.0, 2.2, 1.6), (2.7, 7.0, 2.2, 1.6), (-1.3, 8.5, 2.4, 1.4), (1.5, 8.4, 2.4, 1.4), (-3.9, 6.2, 2.4, 1.0), (3.9, 6.2, 2.4, 1.1)][:2 + n + (n > 3)] if n else [(-3.0, 6.6, 2.0, 1.2), (3.0, 6.6, 2.0, .9)]): m.sfera((x, y, z), r * (.7 if n == 0 else 1), g, n=9, m=6, grad=intuneca(hexa(g), .55), luciu=.15)
    if n == 0: m.cutie((-1.9, .2, -.9), (2.0, .16, .16), "#6E5540", rot=(0, 25, 6), r=0)
    if n >= 3: usa(m, (0, 0, .82), .8, 1.35, n, "#E8842A")
    if n >= 4: [m.sfera((x, y, .6 + .1 * k), .2, "#FF5C5C", n=6, m=4) for k, (x, y) in enumerate(((-2.4, 6.2), (2.0, 6.2), (-.6, 6.9), (3.3, 5.9), (-3.4, 5.7)))]
    if n >= 5: [m.sfera((x, y, .35), .13, "#FFF08A", n=5, m=3, lumina=1) for x, y in ((-1.5, 7.4), (1.2, 7.9), (.3, 6.5), (2.8, 7.4), (-3.2, 7.2))]
@M
def pom_casuta(m, n):
    y = 3.0; podea(m, -2.3, 2.3, -1.4, 1.2, y, n, "#C98B4F", piloni=False, sam=3)
    if n == 0: m.cutie((-.9, y + .4, .6), (1.2, .8, .16), "#85705C", rot=(0, 0, 6), r=0); return
    corp(m, (0, y, .1), (3.0, 2.0, 1.9), n, "#E8B45C", trim="#8A5A33", sam=8); usa(m, (.55, y + .1, -.88), .75, 1.5, n, "#3FA84A", "#FFF0D0"); geam(m, (-.75, y + 1.15, -.88), .75, .75, n, "#3FA84A")
    [m.cutie((s * 1.7, y - .55, -.9), (.14, 1.5, .14), cul("#8A5A33", n), rot=(20, 0, s * 38), r=0) for s in (-1, 1)]
    if n >= 3: balustrada(m, (-2.3, -1.35), (-.1, -1.35), y, n, .6, "#FFF0D0"); balustrada(m, (1.2, -1.35), (2.3, -1.35), y, n, .6, "#FFF0D0")
@M
def pom_acop(m, n):
    if n == 0: m.cutie((2.6, .8, -.6), (2.2, .1, 1.2), "#7C8052", rot=(20, 20, 38), r=0); return
    acoperis(m, (0, 5.0, .1), 3.3, 2.8, 1.35, n, "#3FA84A", horn=n >= 3)
    if n >= 4: [m.adauga(tufa("#58C848", .28, "#FF5C8A", i), (x, 5.35, -.95)) for i, x in enumerate((-1.3, 1.3))]
@M
def pom_scara(m, n):
    x = 1.75; q = cul("#C98B4F", n)
    if n <= 2:
        [m.cil((x + s * .33, 1.5 if n else 1.0, -1.55), .05, 3.0 if n else 2.0, q, n=5, rot=(0, 0, 0 if n else 8)) for s in (-1, 1)]; [m.cutie((x, .3 + .38 * i, -1.55), (.75, .08, .1), q, rot=(0, 0, 0 if n > 1 else (i * 37) % 13 - 6), r=0) for i in range(7) if n or i in (0, 1, 4)]; return
    for i in range(10): a = -.35 * math.pi + i * .28; p = (1.0 + 1.5 * math.cos(a) + .7, .3 * (i + .5), -1.0 + 1.3 * math.sin(a) - .5 + i * .05); m.cutie(p, (1.1, .1, .5), q if n < 5 else amesteca(q, hexa(AUR), .3), rot=(0, -math.degrees(a), 0), r=0); m.cil((p[0] + .45 * math.cos(a), p[1] + .4, p[2] + .45 * math.sin(a)), .035, .8, ALB if n >= 4 else q, n=4)
    m.cil((1.7, 1.6, -1.5), .14, 3.2, cul("#8A5A33", n), n=7)
    if n >= 4: m.sfera((1.7, 3.35, -1.5), .2, AUR, n=7, m=5, luciu=1)
@M
def pom_pod(m, n):
    q = cul("#C98B4F", n); k = 9
    m.cil((-5.8, 1.7, 1.0), .4, 3.4, cul("#8A5A33", max(1, n)), n=8, r2=.32)
    for i in range(k):
        if n == 0 and i in (2, 3, 4, 6): continue
        f = (i + .5) / k; m.cutie((-5.5 + 3.2 * f, 3.0 - .5 * math.sin(math.pi * f) - (.5 if n == 0 and i > 4 else 0), .1), (3.2 / k * .85, .09, 1.1), q, rot=(0, 0, 0 if n else 16), r=0)
    if n: [m.tub([(-5.6, 3.8, z), (-3.9, 3.1, z), (-2.3, 3.8, z)], .05, "#E8D9B8", n=4) for z in (-.45, .65)]
    if n >= 3: m.cil((-5.8, 3.45, .7), 1.0, .14, q, n=10); con(m, (-5.8, 4.9, .7), 1.0, 1.0, min(n, 4), "#E8842A", 8); [m.cil((-5.8 + s * .75, 4.2, .1), .06, 1.5, q, n=4) for s in (-1, 1)]
    if n >= 4: [m.placa((-5.2 + i * .62, 3.5 - .35 * math.sin((i + .5) * .6), -.5), [(-.18, .14), (.18, .14), (0, -.24)], .02, ("#FF5C5C", "#FFD21F", "#5CC0F0")[i % 3]) for i in range(5)]
    if n >= 5: steag(m, (-5.8, 5.8, .7), .9, "#FFC928")
@M
def pom_felinare(m, n):
    P = [(-3.2, -2.2), (3.6, -2.4), (4.6, .4)]
    for x, z in P[:max(2, min(3, n))]: lampa(m, (x, 0, z), n, 1.5 if n < 4 else 1.9, "#6E4C2F")
    if n >= 3: [m.cil((s * 1.9, 2.75, -1.35), .03, .4, "#4A4458", n=3) for s in (-1, 1)]; [m.sfera((s * 1.9, 2.45, -1.35), .2, c, n=8, m=5, lumina=.9) for s, c in ((-1, "#FFB03D"), (1, "#FF6B5C"))]
    if n >= 4: ghirlanda(m, (-2.3, 4.6, -1.3), (2.3, 4.6, -1.3), 9, .3, ("#FFE27A", "#FFB03D"))
    if n >= 5: [(m.strung((x, 0, z), [(.16, 0), (.12, .4), (.02, .42)], "#F4E8D8", n=6), m.strung((x, .34, z), [(.42, 0), (.3, .22), (.02, .34)], c, n=8, lumina=.55)) for x, z, c in ((-4.4, -1.2, "#5CE0FF"), (-4.9, -1.9, "#B48BFF"), (5.4, -1.4, "#7CFF9A"))]


# 4b. Moara de apă
@M
def moara_corp(m, n): corp(m, (-.8, 0, 1.4), (4.0, 3.4, 3.4), n, "#E8D3B0", trim="#8A5A33", sam=9); acoperis(m, (-.8, 3.4, 1.4), 4.2, 4.2, 1.9, n, "#B5583A", horn=n >= 3); usa(m, (-1.4, .15, -.32), .95, 1.8, n, "#5A8A3A"); geam(m, (.3, 1.9, -.32), .9, .9, n, "#5A8A3A")
@M
def moara_roata(m, n):
    p = (2.6, 2.0, .6); q = cul("#A8713F", n); R = 1.75; k = 10
    m.cil((1.7, 2.0, .6), .16, 1.8, intuneca(q, .7), n=7, rot=(0, 0, 90))
    for i in range(k):
        if n == 0 and i in (0, 1, 2, 6): continue
        a = 2 * math.pi * i / k; m.cutie((p[0], p[1] + R * .5 * math.sin(a), p[2] + R * .5 * math.cos(a)), (.16, .12, R), q, rot=(-math.degrees(a), 0, 0), r=0); m.cutie((p[0], p[1] + R * math.sin(a), p[2] + R * math.cos(a)), (.95, .5, .1), intuneca(q, 1.1), rot=(-math.degrees(a), 0, 0), r=0)
    [m.tor((p[0] + s * .42, p[1], p[2]), R * .93, .09, q if n < 5 else AUR, n=18, m=4, rot=(0, 0, 90), arc=360 if n else 190, luciu=.2 if n < 5 else 1) for s in (-1, 1)]
    if n >= 3: m.cil((p[0], p[1], p[2]), .34, 1.1, ALB if n < 4 else AUR, n=9, rot=(0, 0, 90), luciu=.8)
    if n >= 2: m.tub([(p[0], 4.0, 2.8), (p[0], 3.95, .9), (p[0], 3.3, -.9), (p[0], .6, -1.35)], [.22, .24, .26, .4], "#7FD8FF", n=6, lumina=.35, luciu=1); m.cutie((p[0], 3.72, 2.0), (.8, .14, 2.6), q, r=0)
@M
def moara_iaz(m, n):
    a = ["#7A7C58", "#5F9AA0", "#4FC0E8", "#4FC8F0", "#4FD0F8", "#4FD8FF"][n]; m.cil((3.0, .05, -2.0), 2.7, .1, "#9A8B6C" if n < 2 else "#D9C79A", n=14, scara=(1, 1, .62)); m.cil((3.0, .08, -2.0), 2.4, .1, a, n=14, scara=(1, 1, .6), luciu=1, lumina=.25 if n > 1 else 0)
    r = random.Random(2)
    for i in range(7): t = math.pi * (.85 + 1.3 * i / 6); m.adauga(piatra(.3, cul("#A9A2AE", max(1, n)), i), (3.0 + 2.7 * math.cos(t), 0, -2.0 + 1.65 * math.sin(t)))
    if n >= 2: [m.cil((x, .15, z), .3, .03, "#4FBF4A", n=8) for x, z in ((2.2, -2.3), (4.1, -1.7), (3.4, -2.7))]
    if n >= 3: [m.strung((x, .15, z), [(.05, 0), (.2, .12), (.03, .26)], "#FF8FC0", n=7, lumina=.2) for x, z in ((2.2, -2.3), (3.4, -2.7))]; [(m.cil((x, .6, -.7), .03, 1.2, "#4F8A3A", n=3), m.cil((x, 1.2, -.7), .08, .36, "#8A5A33", n=5)) for x in (4.9, 5.2, 5.5)]
    if n >= 4: m.adauga(rata(), (3.0, .13, -1.7)); m.adauga(rata(), (3.8, .13, -2.2), (0, 40, 0), .7)
    if n >= 5: podea(m, .4, 1.5, -3.6, -1.0, .3, 5, "#C98B4F", piloni=False); lampa(m, (.4, 0, -3.5), 5, 1.4)
def rata():
    m = Model(""); m.sfera((0, .16, 0), (.26, .2, .36), "#FFFFFF", n=8, m=5); m.sfera((0, .5, -.22), .17, "#3FA84A", n=8, m=5); m.cutie((0, .47, -.42), (.14, .06, .16), "#FFA23D", r=.02); return m


# ---------------------------------------------------------------- 5. Canionul: gara veche
@M
def gara_corp(m, n): corp(m, (-1.0, .4, 2.0), (6.0, 3.0, 3.0), n, "#E88A4F", trim="#FFF0D0", sam=11); usa(m, (-1.0, .5, .47), 1.1, 2.0, n, "#3F7F6A"); [geam(m, (-1.0 + s * 2.0, 1.95, .47), .95, 1.1, n, "#3F7F6A", "#FFD21F") for s in (-1, 1)]
@M
def gara_peron(m, n):
    podea(m, -4.6, 2.6, -1.3, .5, .42, n, "#C98B4F", piloni=False, sam=5); m.cutie((-1.0, .17, -.4), (7.2, .34, 1.7), cul("#B89A80", n), r=0)
    [m.cutie((0, .07, z), (12.6, .1, .1), "#8D93A6", r=0, luciu=1) for z in (-2.0, -3.1)]; [m.cutie((-5.8 + i * 1.05, .03, -2.55), (.3, .06, 1.7), cul("#7A5638", n), rot=(0, 0 if n else (i * 31) % 20 - 10, 0), r=0) for i in range(12)]
    if n >= 2: m.adauga(banca(), (-3.2, .42, -.2), (0, 90, 0), .8)
    if n >= 3: [m.adauga(lada(.5, c), (1.6 + .6 * i, .42, -.3)) for i, c in enumerate(("#C98B4A", "#A8623A"))]; m.cutie((1.9, 1.05, -.3), (.55, .4, .3), "#D8464A", r=.05)
    if n >= 4: [lampa(m, (x, .42, -1.1), n, 1.7) for x in (-4.4, 2.4)]
    if n >= 5: [m.strung((x, .42, -.9), [(.3, 0), (.38, .4), (.02, .4)], "#C96A3E", n=8) for x in (-2.0, .1)]; [m.adauga(cactus(.8), (x, .8, -.9)) for x in (-2.0, .1)]
def cactus(h=1.6, c="#4FA85A"):
    m = Model(""); m.capsula((0, 0, 0), (0, h, 0), .17 * h ** .5, .15 * h ** .5, c, n=7); m.tub([(0, h * .45, 0), (h * .28, h * .5, 0), (h * .3, h * .85, 0)], .09 * h ** .5, c, n=6); m.tub([(0, h * .6, 0), (-h * .25, h * .62, 0), (-h * .27, h * .9, 0)], .08 * h ** .5, c, n=6); m.sfera((0, h * 1.1, 0), .09, "#FF5C8A", n=5, m=3); return m
@M
def gara_acop(m, n):
    acoperis(m, (-1.0, 3.4, 2.0), 6.3, 3.8, 1.5, n, "#3F9F8A")
    if n: m.cutie((-1.0, 3.15, -.4), (7.0, .14, 2.2), cul("#3F9F8A", n), rot=(-8, 0, 0), r=.03); [m.cil((x, 1.7, -1.2), .08, 2.6, cul("#FFF0D0", n), n=6) for x in (-4.2, -2.1, .1, 2.2)]
    if n >= 4: [m.cutie((-4.2 + .35 * i, 2.85, -1.5), (.3, .3 if i % 2 else .2, .05), ("#FFF0D0", "#E8502F")[i % 2], r=0) for i in range(19)]
@M
def gara_locomotiva(m, n):
    x, z = -4.0, -2.55; q = cul("#D8363A", n); d = cul("#3A3A4C", max(1, n))
    m.cil((x - .3, 1.1, z), .55, 2.3, q, n=12, rot=(0, 0, 90), luciu=.8); m.cutie((x + 1.35, 1.35, z), (1.3, 1.9, 1.35), q, r=.05, luciu=.6); m.cutie((x + .2, .52, z), (3.4, .22, 1.2), d, r=.03)
    for i, (a, r) in enumerate(((-1.1, .34), (-.2, .34), (.9, .46), (1.75, .34))): (n or i != 1) and m.cil((x + a, r, z - .62), r, .16, d, n=10, rot=(90, 0, 0)); n > 1 and m.cil((x + a, r, z - .72), r * .5, .06, "#FFD21F" if n > 2 else "#E8E4F2", n=8, rot=(90, 0, 0))
    if n: m.strung((x - 1.0, 1.5, z), [(.16, 0), (.16, .5), (.34, .85), (.3, .95), (.02, .9)], d, n=9); m.cutie((x + 1.35, 2.38, z), (1.7, .14, 1.7), d, r=.03); m.sfera((x - .1, 1.65, z), .24, "#FFC928" if n > 1 else "#8C8078", n=8, m=4, luciu=1)
    if n >= 2: m.panou((x + 1.35, 1.75, z - .7), .75, .6, "#9FE0FF", "-z", lumina=.3); m.placa((x - 1.75, .42, z), [(-.35, -.35), (.3, -.35), (.3, .3)], 1.1, "#FFC928")
    if n >= 3: [m.tor((x + a, 1.1, z), .56, .05, AUR, n=12, m=4, rot=(0, 0, 90), luciu=1) for a in (-1.2, -.4, .4)]
    if n >= 4: m.sfera((x - 1.5, 1.35, z), .2, "#FFF3B0", n=8, m=5, lumina=1); m.cutie((x + 3.2, .95, z), (1.8, .95, 1.2), "#3F7F6A", r=.05); m.sfera((x + 3.2, 1.4, z), (.8, .35, .5), "#2B2A38", n=8, m=4); [m.cil((x + 3.2 + s * .55, .32, z - .6), .32, .14, d, n=9, rot=(90, 0, 0)) for s in (-1, 1)]
    if n >= 5: [m.sfera((x - 1.0 + .35 * i, 2.75 + .5 * i, z + .1 * i), .28 + .12 * i, "#FFFFFF", n=8, m=5, luciu=0, lumina=.3) for i in range(3)]; stea(m, (x + 1.35, 1.0, z - .72), .26)
@M
def gara_turn_apa(m, n):
    x, z = 4.6, 1.6; q = cul("#B9773F", n); [m.cutie((x + a, 1.6, z + b), (.16, 3.2, .16), q, rot=(b * 4, 0, -a * 5), r=0) for a in (-.8, .8) for b in (-.8, .8)]
    if n == 0: m.cil((x + .6, .7, -.6), 1.0, 1.3, "#85705C", n=10, rot=(75, 0, 30)); return
    m.cil((x, 4.0, z), 1.25, 1.8, q, r2=1.15, n=12, grad=intuneca(q, .7)); con(m, (x, 4.9, z), 1.25, .9, n, "#D8464A"); [m.tor((x, y, z), 1.24, .05, "#5B6377" if n < 5 else AUR, n=12, m=4, luciu=1) for y in ((3.4, 4.5) if n > 1 else (4.0,))]; [m.cutie((x, 1.5, z + s * .8), (2.1, .12, .1), q, rot=(0, 0, 40 * s), r=0) for s in (-1, 1)]
    if n >= 3: m.tub([(x - 1.1, 3.4, z - .4), (x - 1.7, 3.3, z - .9), (x - 1.75, 2.4, z - 1.0)], .13, "#5B6377", n=6)
    if n >= 4: m.placa((x, 4.0, z - 1.28), [(0, .55), (.32, .0), (.24, -.3), (0, -.42), (-.24, -.3), (-.32, 0)], .08, "#5CC8FF", luciu=1, lumina=.3)
@M
def gara_ceas(m, n):
    x, z = -1.0, .15; y = 4.6
    if n == 0: m.cil((1.2, .8, -.6), .6, .2, "#9A8E88", n=12, rot=(62, 0, 0)); return
    m.cutie((x, y, z + .6), (1.6, 2.0, 1.3), cul("#E88A4F", n), r=.04); acoperis(m, (x, y + 1.0, z + .6), 1.7, 1.7, .8, max(2, min(n, 4)), "#3F9F8A"); m.cil((x, y + .15, z - .1), .66, .16, cul("#FFF0D0", n) if n < 5 else AUR, n=16, rot=(90, 0, 0), luciu=.8); m.cil((x, y + .15, z - .18), .54, .08, "#FFFFFF", n=16, rot=(90, 0, 0), lumina=.5 if n > 2 else .1)
    m.cutie((x, y + .33, z - .25), (.07, .38, .04), "#2B2A38", r=0); m.cutie((x + .13, y + .12, z - .25), (.32, .07, .04), "#2B2A38", rot=(0, 0, -12), r=0)
    if n >= 3: [m.sfera((x + .45 * math.sin(a), y + .15 + .45 * math.cos(a), z - .23), .045, "#2B2A38", n=4, m=2) for a in (0, math.pi / 2, math.pi, -math.pi / 2)]
    if n >= 4: [m.cutie((x + s * .75, y, z - .06), (.14, 2.0, .1), "#FFF0D0", r=0) for s in (-1, 1)]
    if n >= 5: steag(m, (x, y + 1.9, z + .6), 1.0)


# 5b. Salonul
@M
def salon_corp(m, n): corp(m, (0, .3, 1.8), (6.4, 3.0, 3.4), n, "#D98A5A", trim="#FFF0D0", sam=13); usa(m, (0, .35, .07), 1.5, 2.0, n, "#A8483A"); [geam(m, (s * 2.1, 1.85, .07), 1.1, 1.2, n, "#3F7FA8", "#FFD21F") for s in (-1, 1)]
@M
def salon_fatada(m, n):
    y = 3.3; q = cul("#C9603A", n)
    if n == 0: m.cutie((-1.6, y + .3, .2), (2.2, .8, .2), "#8C7868", rot=(0, 0, -5), r=0); m.cutie((2.6, .6, -1.0), (2.4, .9, .16), "#8C7868", rot=(60, 10, 8), r=0); return
    m.placa((0, y, 0), [(-3.4, 0), (3.4, 0), (3.4, 1.5), (2.4, 1.5), (2.1, 2.1), (-2.1, 2.1), (-2.4, 1.5), (-3.4, 1.5)], .24, q, grad=intuneca(q, .8)); m.cutie((0, y + 1.0, -.18), (3.9, .9, .12), cul("#FFF0D0", n), r=.03)
    if n >= 2: [m.cutie((x, y + 1.0, -.27), (w, .14, .05), "#8A3A2A", r=0) for x, w in ((-1.2, .9), (0, 1.1), (1.25, .9))]
    if n >= 3: m.cutie((0, y + 2.15, -.03), (4.5, .16, .4), "#FFF0D0", r=.03); [m.cutie((s * 2.95, y + 1.55, -.03), (1.1, .16, .4), "#FFF0D0", r=.03) for s in (-1, 1)]
    if n >= 4: m.tub([(-.75, y + 2.95, -.1), (-.5, y + 2.4, -.1), (.5, y + 2.4, -.1), (.75, y + 2.95, -.1)], [.05, .15, .15, .05], ALB, n=6); m.cutie((0, y + 2.3, -.1), (.55, .5, .3), "#C97B3E", r=.08)
    if n >= 5: [m.sfera((-1.95 + .39 * i, y + (1.5 if j else .5), -.27), .075, "#FFE27A", n=5, m=3, lumina=1, umbra=False) for i in range(11) for j in (0, 1)]; stea(m, (-2.75, y + .8, -.2), .34); stea(m, (2.75, y + .8, -.2), .34)
@M
def salon_veranda(m, n):
    podea(m, -3.5, 3.5, -1.9, .1, .34, n, "#C98B4F", piloni=False, sam=6)
    if n == 0: m.cil((-3.2, .8, -1.7), .08, 1.2, "#85705C", n=5, rot=(0, 0, 18)); return
    m.cutie((0, 3.0, -.95), (7.3, .14, 2.3), cul("#A8483A", n), rot=(-9, 0, 0), r=.03); [m.cil((x, 1.6, -1.75), .09, 2.6, cul("#FFF0D0", n), n=6) for x in (-3.3, -1.1, 1.1, 3.3)]
    if n >= 2: balustrada(m, (-3.3, -1.75), (-1.1, -1.75), .34, n, .65, "#FFF0D0"); balustrada(m, (1.1, -1.75), (3.3, -1.75), .34, n, .65, "#FFF0D0")
    if n >= 3: m.adauga(butoi(), (-2.5, .34, -.9)); m.adauga(cactus(1.1), (4.6, 0, -1.2)); m.adauga(cactus(1.7), (-4.7, 0, -.4))
    if n >= 4: [m.cil((s * 2.2, 2.5, -1.75), .16, .3, "#FFE27A", n=6, lumina=.9) for s in (-1, 1)]; m.cutie((2.2, .75, -.8), (1.0, .1, .6), "#8A5A33", r=.02); [m.cil((2.0 + .4 * i, .95, -.8), .07, .3, "#FFB03D", n=6, lumina=.3) for i in range(2)]
    if n >= 5: ghirlanda(m, (-3.3, 2.75, -1.85), (3.3, 2.75, -1.85), 12, .22); scara(m, (0, 0, -2.6), 1.7, 2, 5, pas=(.16, .34))


LUMI_1 = [[casa_pereti, casa_acop, casa_usi, casa_atelier, casa_gradina, casa_turnulet], [neon_cladire, neon_firma, neon_intrare, neon_jocuri, neon_terasa, neon_holograma], [far_turn, far_lanterna, far_casa, far_ponton, far_barca, far_stanci],
          [pom_copac, pom_casuta, pom_acop, pom_scara, pom_pod, pom_felinare], [moara_corp, moara_roata, moara_iaz], [gara_corp, gara_peron, gara_acop, gara_locomotiva, gara_turn_apa, gara_ceas], [salon_corp, salon_fatada, salon_veranda]]


def facilitati():
    try: from cladiri_2 import LUMI_2
    except ImportError: LUMI_2 = []
    return LUMI_1 + LUMI_2


def lista():
    try: import scene_meniu; r = scene_meniu.lista()
    except ImportError: r = []
    coace = dict(raze=32, distanta=1.8, tarie=.7)
    return r + [(f"f{i}_{j}_{n}", p, (n,), dict(coace)) for i, f in enumerate(facilitati()) for j, p in enumerate(f) for n in range(6)]
