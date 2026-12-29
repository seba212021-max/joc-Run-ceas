"""Facilitățile lumilor 6–10 (vezi cladiri.py)."""
import math, random
from trusa import Model, amesteca, hexa, intuneca
from recuzita import *
from zidarie import *
from zidarie import scara


def M(f):
    def g(n): m = Model(""); f(m, n); return m
    return g


GHEATA, ZAPADA = "#BDEBFF", "#FFFFFF"
def L(n): return [0, 0, .5, .7, .9, 1][n]
def bustean(m, a, b, r, c): m.tub([a, b], r, c, n=7, grad=intuneca(hexa(c), .75))


# ---------------------------------------------------------------- 6. Arctica: cabana cu observator
@M
def cab_corp(m, n):
    x = -1.6; corp(m, (x, 0, 1.4), (4.6, 2.7, 3.6), n, "#B9773F", trim="#8A5A33", sam=21)
    if n >= 1: [bustean(m, (x - 2.45, .5 + .5 * i, -.42), (x + 2.45, .5 + .5 * i, -.42), .15, cul("#B9773F", n)) for i in range(5)]
    usa(m, (x + .9, .1, -.52), .95, 1.8, n, "#D8464A"); geam(m, (x - 1.0, 1.5, -.56), 1.0, .95, n, "#2F8CD8")
    if n >= 3: m.sfera((x - 2.8, .1, -.3), (.8, .4, .6), ZAPADA, n=9, m=5, taie=0); m.sfera((x + 2.6, .1, -.4), (.6, .3, .5), ZAPADA, n=9, m=5, taie=0)
@M
def cab_acop(m, n):
    x = -1.6; acoperis(m, (x, 2.7, 1.4), 4.8, 4.4, 1.9, n, "#3D7FC8")
    if n >= 2: m.cutie((x, 4.45, .95), (5.5, .16, 1.1), ZAPADA, rot=(-41, 0, 0), r=.06, luciu=.5)
    if n >= 3: [m.strung((x - 2.4 + .4 * i, 2.62, -1.0), [(.015, -.18 - .16 * (i % 3)), (.075, 0)], GHEATA, n=5, luciu=1, lumina=.2) for i in range(13)]
    if n >= 5: ghirlanda(m, (x - 2.5, 2.72, -1.15), (x + 2.5, 2.72, -1.15), 11, .12)
@M
def cab_cupola(m, n):
    x, z = 2.9, 1.8; turn(m, (x, 0, z), 1.75, 2.7, n, "#E8F0FA", r2=1.7, sam=22, trim="#3D7FC8", k=14)
    if n == 0: return
    q = cul("#4F9FE8", n); m.sfera((x, 2.7, z), 1.8, q, n=16, m=7, taie=0, luciu=.8, grad=intuneca(q, .7)); m.cutie((x, 3.55, z - 1.05), (.7, 1.7, .9), "#2A3560", rot=(-38, 0, 0), r=.03)
    if n >= 2: geam(m, (x, 1.5, z - 1.74), .8, .8, n, "#3D7FC8")
    if n >= 3: [m.tor((x, 2.7, z), 1.8, .07, ZAPADA if n < 5 else AUR, n=16, m=4, luciu=.9)]; [m.tub([(x + s * .5, 2.75, z - 1.72), (x + s * .5, 3.75, z - 1.4), (x + s * .5, 4.4, z - .4)], .06, ZAPADA, n=5) for s in (-1, 1)]
    if n >= 4: [stea(m, (x + 1.5 * math.cos(a), 3.35, z - 1.5 * math.sin(a)), .17, "#FFF3B0") for a in (.45, .95, math.pi - .95, math.pi - .45)]
    if n >= 5: stea(m, (x, 4.85, z), .34)
@M
def cab_telescop(m, n):
    x, y, z = 2.9, 3.4, .75; q = cul("#FF9A3D", n)
    if n == 0: m.cil((4.6, .35, -1.5), .3, 1.7, "#8C8890", n=8, rot=(80, 40, 0)); m.cil((5.2, .4, -2.0), .4, .1, "#7A8A9A", n=9, rot=(50, 30, 0)); return
    d = (0, .62, -.78); P = lambda t, r: (x + d[0] * t, y + d[1] * t, z + d[2] * t)
    m.tub([P(-.4, 0), P(.5, 0), P(.52, 0), P(1.25, 0)], [.24, .24, .32, .32], q, n=10, luciu=.8); m.tub([P(1.25, 0), P(1.27, 0)], [.27, .27], "#8FE0FF" if n > 1 else "#6F8794", n=10, lumina=.5 if n > 1 else 0)
    if n >= 2: m.tub([P(1.15, 0), P(1.32, 0)], [.36, .36], "#FFF6E6", n=10) ; m.tub([P(1.33, 0), P(1.34, 0)], [.27, .27], "#8FE0FF", n=10, lumina=.6)
    if n >= 3: m.tub([(x + .36, y + .5, z - .3), (x + .36, y + 1.05, z - 1.0)], .09, "#3D4F78", n=6)
    if n >= 4: [m.tub([P(t, 0), P(t + .1, 0)], [.345, .345], AUR, n=10, luciu=1) for t in (.6, .95)]
    if n >= 5: [m.sfera((x + 1.2 * math.cos(a), y + 2.4 + .7 * math.sin(a), z - .6), .1 + .05 * (i % 2), ("#FFE27A", "#8FE0FF", "#FF9AD0")[i % 3], n=6, m=4, lumina=1) for i, a in enumerate((.2, .9, 1.7, 2.4, 3.0))]
@M
def cab_semineu(m, n):
    x, z = -4.35, 1.2; q = cul("#A9A2AE", n)
    if n == 0: m.cutie((x, .7, z), (.9, 1.4, 1.1), q, r=0); moloz(m, (x - .2, 0, z - .9), .8, 4, lemn=False); return
    m.cutie((x, 1.4, z), (1.1, 2.8, 1.3), q, r=.05, grad=intuneca(q, .75)); m.cutie((x, 3.9, z), (.75, 2.4, .85), q, r=.05); m.cutie((x, 5.15, z), (.95, .2, 1.05), "#6B6478" if n < 3 else ZAPADA, r=.04)
    if n >= 2: [m.sfera((x - .1 + .12 * i, 5.6 + .5 * i, z), .2 + .1 * i, "#F4F6FF", n=7, m=4, lumina=.3) for i in range(n - 1 if n < 5 else 3)]
    if n >= 3: r = random.Random(3); [m.adauga(piatra(.2, ("#C9C0CC", "#8D93A6")[i % 2], i), (x + r.uniform(-.4, .4), .4 + .32 * i, z - .62)) for i in range(7)]
    if n >= 4: [bustean(m, (x - .5 + .33 * i + .16 * j, .16 + .28 * j, z - 1.3), (x - .5 + .33 * i + .16 * j, .16 + .28 * j, z - .75), .15, "#B9773F") for j in range(3) for i in range(4 - j)]
    if n >= 5: m.cutie((x, 2.1, z - .7), (.6, .7, .1), "#D8464A", r=.03); m.sfera((x, 2.1, z - .78), .14, AUR, n=6, m=4, luciu=1)
@M
def cab_sanie(m, n):
    x, z = 1.0, -2.6; q = cul("#D8363A", n)
    [m.tub([(x - 1.0, .1, z + s * .42), (x + .9, .1, z + s * .42), (x + 1.35, .4, z + s * .42), (x + 1.2, .65, z + s * .42)], .055, cul(AUR if n > 3 else "#8D93A6", max(1, n)), n=5, luciu=1) for s in (-1, 1)]
    if n == 0: m.cutie((x - .4, .35, z), (1.2, .1, .8), "#85705C", rot=(0, 12, 14), r=0); return
    m.cutie((x - .1, .38, z), (1.8, .12, .95), q, r=.03); m.cutie((x - .85, .75, z), (.14, .75, .95), q, rot=(0, 0, 10), r=.04)
    if n >= 2: m.cutie((x + .6, .6, z), (.14, .5, .95), q, rot=(0, 0, -16), r=.04); m.cutie((x - .4, .55, z), (.7, .2, .8), "#FFF6E6", r=.05)
    if n >= 3: m.cutie((x + .2, .68, z), (.55, .5, .55), "#3FA85A", r=.04); m.cutie((x + .2, .68, z), (.58, .53, .12), AUR, r=0)
    if n >= 4: m.adauga(husky(), (x + 2.1, 0, z)); m.tub([(x + 1.2, .5, z), (x + 1.8, .42, z)], .03, "#4A3A44", n=3)
    if n >= 5: m.adauga(husky("#C98B5A"), (x + 3.0, 0, z + .15)); m.sfera((x - .4, .85, z), .28, "#FF9AD0", n=7, m=5); steag(m, (x - .9, 1.05, z), .7)
def husky(c="#7C8AA8"):
    m = Model(""); m.capsula((-.3, .46, 0), (.3, .48, 0), .22, .24, c, n=7); m.sfera((.55, .8, 0), .23, c, n=8, m=5); m.sfera((.72, .73, 0), (.15, .11, .12), "#FFFFFF", n=6, m=4); m.sfera((.86, .76, 0), .045, "#2B2A38", n=5, m=3)
    [m.strung((.5, .98, s * .12), [(.08, 0), (.01, .18)], c, n=4) for s in (-1, 1)]; [m.capsula((a, .4, s * .13), (a, .06, s * .13), .07, .06, "#FFFFFF", n=5) for a in (-.3, .3) for s in (-1, 1)]; m.tub([(-.45, .55, 0), (-.65, .8, 0), (-.5, 1.0, 0)], [.09, .1, .03], "#FFFFFF", n=5); m.sfera((.66, .86, -.14), .04, "#2B2A38", n=4, m=3); return m


# 6b. Patinoarul
@M
def pat_gheata(m, n):
    c = ["#8FA0AC", "#A9D0E0", "#BFEBFF", "#CFF4FF", "#D8F8FF", "#E0FBFF"][n]; m.cil((0, .08, -.6), 4.6, .16, "#D8DEE8" if n > 1 else "#8D93A6", n=22, scara=(1, 1, .62)); m.cil((0, .14, -.6), 4.25, .1, c, n=22, scara=(1, 1, .6), luciu=1, lumina=.15 if n > 1 else 0)
    if n == 0: [m.tub([(x, .2, z), (x + .6, .2, z - .3), (x + 1.3, .2, z + .1)], .04, "#4A6070", n=3) for x, z in ((-2.5, -.6), (.6, -1.2), (-.4, .6))]; return
    if n >= 2: m.tor((0, .2, -.6), 1.2, .035, "#3D8BFF", n=18, m=3, scara=(1, .4, .7)); m.cil((0, .2, -.6), .2, .02, "#FF4F5E", n=8)
    if n >= 3:
        for i in range(18):
            a = 2 * math.pi * i / 18
            if math.sin(a) < -.93: continue
            m.cutie((4.45 * math.cos(a), .5, -.6 + 2.72 * math.sin(a)), (.12, .7, .12), ("#FF4F5E", ZAPADA)[i % 2], r=0)
        m.tor((0, .85, -.6), 4.45, .06, ZAPADA if n < 5 else AUR, n=22, m=4, scara=(1, 1, .612), luciu=.8)
    if n >= 4: m.adauga(pinguin(), (-1.7, .18, -1.2), (0, 20, 0)); m.adauga(pinguin("#FF9A3D"), (1.6, .18, -.2), (0, -30, 0), .8)
    if n >= 5: stea(m, (0, 3.1, 1.2), .55, "#8FE0FF"); m.cil((0, 1.5, 1.2), .08, 2.6, GHEATA, n=6, luciu=1); m.strung((0, .15, 1.2), [(.6, 0), (.4, .4), (.15, .5)], GHEATA, n=8, luciu=1, lumina=.3)
def pinguin(fular="#FF4F5E"):
    m = Model(""); m.strung((0, 0, 0), [(.2, 0), (.34, .3), (.27, .7), (.02, .92)], "#2E3A5C", n=9); m.sfera((0, .38, -.13), (.24, .32, .22), "#FFFFFF", n=8, m=5); m.strung((0, .72, -.28), [(.06, -.05), (.01, .12)], "#FFA23D", n=5, rot=(-90, 0, 0)); m.tor((0, .6, 0), .27, .06, fular, n=9, m=4)
    [m.sfera((s * .1, .77, -.21), .035, "#FFFFFF", n=4, m=3) for s in (-1, 1)]; [m.sfera((s * .34, .42, 0), (.06, .24, .14), "#2E3A5C", n=6, m=4, rot=(0, 0, s * 16)) for s in (-1, 1)]; [m.sfera((s * .13, .03, -.12), (.11, .05, .16), "#FFA23D", n=6, m=3) for s in (-1, 1)]; return m
@M
def pat_tribuna(m, n):
    z = 2.0; q = cul("#4F8FD8", n)
    for i in range(3):
        if n == 0 and i == 2: moloz(m, (1.5, .6, z + .9), 1.1, 6); continue
        m.cutie((0, .28 + .42 * i, z + .55 * i), (8.2 if n else 6.5 - i, .56 + .84 * i if i == 0 else .42, .6), intuneca(q, .8), r=0); m.cutie((0, .58 + .42 * i, z + .55 * i), (8.2 if n else 6 - i * 1.4, .1, .55), cul("#FFF6E6", n), rot=(0, 0, 0 if n else 3), r=0)
        if n >= 2: [m.cutie((-3.7 + 1.05 * k, .78 + .42 * i, z + .55 * i + .15), (.7, .34, .14), ("#FF5C5C", "#FFD21F", "#5CD65C")[(k + i) % 3], r=.02) for k in range(8)]
    if n >= 3: [m.cil((s * 4.0, 1.9, z + 1.2), .07, 3.6, "#E8F0FA", n=5) for s in (-1, 1)]; m.cutie((0, 3.7, z + .9), (8.6, .16, 2.0), "#3D7FC8", rot=(-8, 0, 0), r=.03)
    if n >= 4: m.cutie((0, 3.0, z + 1.5), (2.4, 1.0, .16), "#1D2A50", r=.04); [m.cutie((x, 3.0, z + 1.4), (.34, .5, .05), "#FFE14A", r=0, lumina=.9) for x in (-.6, .6)]; [m.sfera((0, 3.0 + s * .13, z + 1.4), .06, "#FFFFFF", n=5, m=3, lumina=1) for s in (-1, 1)]
    if n >= 5: [steag(m, (x, 3.8, z + .1), .8, c) for x, c in ((-4.0, "#FF4F5E"), (-1.4, "#FFD21F"), (1.4, "#5CD65C"), (4.0, "#8F5CFF"))]
@M
def pat_lumini(m, n):
    for s in (-1, 1):
        x, z = s * 5.3, -.6
        if n == 0: m.cil((x, .5, z), .1, 1.0, "#7A8090", n=6, rot=(0, 0, s * 12)); m.cil((x - s * .7, .14, z - .6), .1, 2.0, "#7A8090", n=6, rot=(90, s * 50, 0)); continue
        m.cil((x, 2.0, z), .1, 4.0, cul("#5B6B94", n), n=6, r2=.07); m.cutie((x - s * .2, 4.1, z - .1), (1.0, .55, .24), cul("#3D4F78", n), rot=(-15, 0, s * 8), r=.04)
        [m.sfera((x - s * .2 + a, 4.08, z - .24), .15, "#FFF6C8" if n > 1 else "#7D7A70", n=7, m=4, lumina=L(n)) for a in (-.28, .06, .36)][:n]
    if n >= 3: ghirlanda(m, (-5.3, 3.8, -.6), (0, 3.4, -1.4), 9, .35, ("#FFE27A", "#8FE0FF")); ghirlanda(m, (0, 3.4, -1.4), (5.3, 3.8, -.6), 9, .35, ("#FFE27A", "#8FE0FF"))
    if n >= 4: [m.adauga(brad(h=2.6, r=.85, zapada=ZAPADA), (s * 6.1, 0, .9)) for s in (-1, 1)]
    if n >= 5: [stea(m, (s * 6.1, 2.75, .9), .24) for s in (-1, 1)]; [m.sfera((s * 6.1 + a, h, .9 - r), .09, c, n=5, m=3, lumina=1) for s in (-1, 1) for a, h, r, c in ((.2, 1.9, .3, "#FF5C5C"), (-.3, 1.4, .42, "#FFE27A"), (.35, .9, .62, "#5CD6FF"), (-.2, .8, .72, "#FF9AD0"))]


# ---------------------------------------------------------------- 7. Vulcanul: forja
LAVA, BAZALT, CUPRU = "#FF7A1A", "#5C4A5E", "#E08A4A"
@M
def forja_zid(m, n):
    corp(m, (0, 0, 2.0), (7.0, 3.2, 3.4), n, "#8A5A6A", trim="#C9A08A", sam=31, zimti=True)
    if n >= 1: usa(m, (2.1, .1, .28), 1.2, 2.1, n, "#C94A2F", "#C9A08A")
    if n >= 2: geam(m, (-2.7, 2.0, .28), .8, .9, n, "#C94A2F", "#FF9A3D")
    if n >= 4: m.cutie((2.1, 2.9, .15), (1.6, .5, .15), CUPRU, r=.03, luciu=.9)
@M
def forja_cuptor(m, n):
    x, z = -.5, .4; q = cul("#6B5468", max(1, n)); m.sfera((x, 0, z), (1.7, 2.4, 1.3), q, n=14, m=7, taie=0, grad=intuneca(q, .7), neted=n > 1); m.placa((x, .15, z - 1.2), [(-.75, 0), (.75, 0), (.75, .75), (.45, 1.25), (-.45, 1.25), (-.75, .75)], .3, "#2A1E30")
    if n: m.placa((x, .2, z - 1.38), [(-.55, 0), (.55, 0), (.5, .55), (.25, .9), (0, .7), (-.25, 1.0), (-.5, .5)], .06, LAVA, lumina=[0, .5, .8, 1, 1, 1][n]); m.placa((x, .2, z - 1.43), [(-.3, 0), (.3, 0), (.2, .4), (0, .6), (-.22, .35)], .05, "#FFE14A", lumina=1)
    if n >= 2: [m.cutie((x + .85 * math.cos(a), .55 + .85 * math.sin(a), z - 1.3), (.32, .3, .3), "#C9A08A", rot=(0, 0, math.degrees(a) - 90), r=.03) for a in [math.pi * i / 6 for i in range(7)]]
    if n >= 3: m.cutie((x + 2.0, .5, z - .5), (.9, .9, .7), "#A8552F", r=.06); m.tub([(x + 1.6, .5, z - .6), (x + 1.0, .4, z - .9)], [.16, .1], "#3A3040", n=6)
    if n >= 4: [m.tor((x, y, z), r, .07, CUPRU if n < 5 else AUR, n=16, m=4, scara=(1, 1, .77), luciu=1) for y, r in ((1.6, 1.28), (.9, 1.58))]
    if n >= 5: stea(m, (x, 2.0, z - 1.05), .3)
@M
def forja_horn(m, n):
    x, z = -.5, 1.6; turn(m, (x, 1.8, z), .75, 4.6, max(1, n) if n else 0, "#A8553F", r2=.55, sam=33, trim="#C9A08A", k=10)
    if n >= 1: m.cil((x, 6.45, z), .68, .25, cul("#3A3040", n), n=10)
    if n >= 2: m.cil((x, 6.6, z), .45, .06, LAVA, n=10, lumina=1); [m.sfera((x + .2 * i, 7.0 + .55 * i, z), .24 + .12 * i, ("#FFB37A", "#D8B0B0", "#C9B8C8")[i], n=8, m=5, lumina=.35) for i in range(min(3, n - 1))]
    if n >= 4: [m.cutie((x, y, z - .74), (.5, .5, .12), LAVA, r=0, lumina=.9) for y in (3.6, 4.8)]
@M
def forja_nicovala(m, n):
    x, z = -3.6, -1.8; q = cul("#5B6377", max(1, n)); m.cil((x, .3, z), .5, .6, cul("#8A5A33", n), n=9)
    if n == 0: m.cutie((x + .9, .2, z - .2), (.9, .35, .4), "#6E6870", rot=(0, 30, 16), r=.04); return
    m.cutie((x, .72, z), (.5, .3, .4), q, r=.03, luciu=.8); m.cutie((x, .95, z), (1.0, .24, .5), q, r=.04, luciu=1); m.strung((x - .5, .95, z), [(.2, 0), (.03, .5)], q, n=7, rot=(0, 0, 90), luciu=1)
    if n >= 2: m.cutie((x + .15, 1.11, z), (.7, .08, .14), LAVA, r=0, lumina=1)
    if n >= 3: m.cil((x + .45, 1.45, z - .1), .045, .8, "#C98B4F", n=5, rot=(0, 0, -30)); m.cutie((x + .66, 1.78, z - .1), (.24, .22, .4), "#8D93A6", rot=(0, 0, -30), r=.03, luciu=1)
    if n >= 4: m.adauga(butoi("#7A5638"), (x - 1.2, 0, z + .3)); m.cil((x - 1.2, .84, z + .3), .28, .04, "#5CC8FF", n=9, lumina=.3); [m.cutie((x + 1.5, .15 + .2 * j, z + .1), (.9 - .2 * j, .18, .4), CUPRU, r=.03, luciu=1) for j in range(3)]
    if n >= 5: [m.sfera((x + .3 * math.cos(a) * k, 1.3 + .22 * k, z - .3 - .1 * k), .07, "#FFE14A", n=4, m=3, lumina=1) for k, a in enumerate((.3, 1.2, 2.2, 2.9, .8, 1.8))]
@M
def forja_macara(m, n):
    x, z = 4.6, .6; q = cul("#FFB02E", n)
    if n == 0: m.cutie((x, .7, z), (.4, 1.4, .4), "#8C8078", r=0); m.cutie((x - .4, .2, z - 1.6), (3.2, .25, .25), "#8C8078", rot=(0, 24, 5), r=0); return
    m.cutie((x, .2, z), (1.5, .4, 1.5), "#6B5468", r=.05); m.cutie((x, 2.4, z), (.38, 4.4, .38), q, r=.03); m.cutie((x - 1.2, 4.5, z), (4.2, .32, .34), q, r=.03, luciu=.6); m.cutie((x + .75, 4.2, z), (.7, .8, .7), "#5B6377", r=.05); m.cutie((x - .8, 3.8, z), (.16, 1.9, .16), q, rot=(0, 0, 55), r=0)
    m.cil((x - 2.8, 3.6, z), .03, 1.6, "#3A3040", n=4); m.tor((x - 2.8, 2.65, z), .18, .05, "#8D93A6", n=8, m=4, rot=(90, 0, 0), arc=280)
    if n >= 2: m.strung((x - 2.8, 1.75, z), [(.35, 0), (.5, .15), (.55, .75), (.48, .75), (.4, .6)], "#5B6377", n=10, luciu=.6); m.cil((x - 2.8, 2.42, z), .47, .05, LAVA, n=10, lumina=1)
    if n >= 3: [m.cutie((x - 2.6 + .75 * i, 4.5, z - .18), (.28, .3, .03), "#3A3040", rot=(0, 0, 30), r=0) for i in range(5)]
    if n >= 4: m.cutie((x, 3.3, z - .5), (.95, 1.0, .9), "#D8464A", r=.05); m.panou((x, 3.45, z - .97), .7, .5, "#BDEBFF", "-z", lumina=.4)
    if n >= 5: m.sfera((x, 4.85, z), .2, "#FF4F4F", n=7, m=4, lumina=1); steag(m, (x - 3.2, 4.65, z), .8)
@M
def forja_lava(m, n):
    c = "#4A3A44" if n == 0 else "#A8482A" if n == 1 else LAVA; l = [0, .3, .7, .85, .95, 1][n]
    m.banda([-6.2, -4.0, -1.8, .4, 2.6, 4.4, 6.2], [-3.9, -3.1], .06, lambda i, j: c, lumina=l) if l else m.banda([-6.2, 6.2], [-3.9, -3.1], .05, lambda i, j: c)
    [m.cutie((-5.6 + 1.6 * i, .12, zz), (1.55, .24, .22), cul(BAZALT if n < 3 else "#8A7488", max(1, n)), rot=(0, 0 if n > 1 else (i * 13) % 9 - 4, 0), r=.04) for i in range(8) if n or i % 3 for zz in (-4.0, -3.0)]
    if n >= 2: [m.sfera((x, .1, -3.5), (.35, .05, .2), "#FFD84A", n=7, m=3, lumina=1) for x in (-4.6, -1.0, 2.9, 5.2)]
    if n >= 3: m.cutie((2.1, .36, -3.5), (1.5, .14, 1.4), "#8D93A6", r=.03, luciu=.8); [m.cutie((2.1 + s * .7, .62, -3.5), (.08, .4, 1.4), CUPRU, r=0) for s in (-1, 1)]
    if n >= 4: [(m.cil((x, .55, -2.9), .13, 1.1, "#6B5468", n=6), m.strung((x, 1.08, -2.9), [(.2, 0), (.24, .14), (.02, .5)], "#FFB02E", n=7, lumina=1)) for x in (-5.6, -.2, 4.6)]
    if n >= 5: [m.strung((x, .1, -3.5), [(.14, 0), (.1, .5), (.02, .95)], "#FFC93A", n=6, lumina=1) for x in (-3.4, .6)]


# 7b. Băile termale
@M
def bai_bazin(m, n):
    a = ["#6E6A70", "#6FA8A8", "#4FD0D8", "#4FE0E0", "#5CE8E8", "#6CF0EC"][n]; m.cil((-.6, .22, -1.2), 3.5, .44, cul("#B9A0AE", n), n=18, scara=(1, 1, .66)); m.cil((-.6, .42, -1.2), 3.05, .1, a, n=18, scara=(1, 1, .62), luciu=1, lumina=.3 if n > 1 else 0)
    [m.adauga(piatra(.42 if n < 3 else .34, cul("#8A7488", max(1, n)), i), (-.6 + 3.4 * math.cos(t), .3, -1.2 + 2.2 * math.sin(t))) for i, t in enumerate([2 * math.pi * k / 11 + .2 for k in range(11)]) if n or i % 2]
    if n >= 2: [m.sfera((x, .55, z), .12, "#E8FFFF", n=6, m=4, lumina=.4) for x, z in ((-1.8, -1.4), (-1.6, -1.1), (.6, -1.6), (1.0, -.9))]
    if n >= 3: scara(m, (1.6, 0, -3.5), 1.2, 2, n, "#E8D8D0", (.22, .34)); m.adauga(rata2(), (-.4, .45, -1.7))
    if n >= 4: [m.sfera((x, 1.0 + .5 * (i % 3), z), .26 + .06 * (i % 3), "#F4FBFF", n=7, m=4, lumina=.35) for i, (x, z) in enumerate(((-2.0, -.4), (-.9, 0), (.4, -.2), (1.3, -.5)))]
    if n >= 5: m.tor((-.6, .45, -1.2), 3.28, .08, AUR, n=20, m=4, scara=(1, 1, .64), luciu=1); m.tor((1.0, .5, -1.9), .3, .11, "#FF6FA8", n=10, m=5)
def rata2(): m = Model(""); m.sfera((0, .14, 0), (.24, .2, .3), "#FFD21F", n=8, m=5); m.sfera((0, .42, -.16), .16, "#FFD21F", n=8, m=5); m.cutie((0, .4, -.34), (.13, .06, .14), "#FF7A1A", r=.02); m.sfera((-.08, .47, -.29), .03, "#2B2A38", n=4, m=3); m.sfera((.08, .47, -.29), .03, "#2B2A38", n=4, m=3); return m
@M
def bai_pavilion(m, n):
    x, z = .2, 2.2; m.cutie((x, .2, z), (5.4, .4, 2.6), cul("#B9A0AE", n), r=.04)
    P = [(x + a, z + b) for a in (-2.3, 0, 2.3) for b in (-.95, .95)]
    for i, (px, pz) in enumerate(P): h = 2.7 if n else (2.4, .8, 1.6, .5, 2.2, 1.0)[i]; m.cil((px, .4 + h / 2, pz), .15, h, cul("#D8464A", n), n=8)
    if n == 0: moloz(m, (x, .4, z), 1.4, 7); return
    q = cul("#5A3A5C" if n < 3 else "#7A3F8C", n); m.cutie((x, 3.2, z), (5.4, .2, 2.7), q, r=.03)
    for k, (w, h, y) in enumerate(((6.4, .75, 3.3), (4.0, .7, 4.45))[:1 + (n >= 3)]): m.strung((x, y, z), [(w * .72, -.12), (w * .7, .02), (w * .42, h * .7), (w * .2, h)], q, n=4, rot=(0, 45, 0), scara=(1, 1, .56), unghi=30, luciu=.5); k == 0 and n >= 3 and m.cutie((x, 4.15, z), (2.4, .7, 1.2), "#FFF0D8", r=0)
    if n >= 2: [m.cutie((x + s * 1.15, 1.6, z + .95), (2.1, 2.2, .08), "#FFF0D8", r=0) for s in (-1, 1)]
    if n >= 4: [(m.sfera((x + a, 2.6, z - 1.0), .24, "#FF6B4A", n=8, m=5, lumina=.85), m.cil((x + a, 2.36, z - 1.0), .07, .1, AUR, n=6)) for a in (-1.15, 1.15)]; m.sfera((x, 5.3, z), .2, AUR, n=7, m=5, luciu=1)
    if n >= 5: [m.strung((x + sx * 3.1, 3.3, z + sz * 1.74), [(.14, 0), (.02, .45)], AUR, n=5, rot=(0, 0, -sx * 30), luciu=1) for sx in (-1, 1) for sz in (-1, 1)]; m.cutie((x, 2.75, z - 1.05), (.9, .34, .1), AUR, r=.03, luciu=1)
@M
def bai_izvor(m, n):
    x, z = -4.7, .8; q = cul("#7A6478", max(1, n)); [m.adauga(piatra(r, q, i + 3, .95), (x + a, y, z + b)) for i, (a, y, b, r) in enumerate(((0, 0, 0, 1.2), (.7, 0, -.6, .75), (-.7, 0, -.5, .8), (.05, .9, .1, .85), (.1, 1.6, .2, .55))[:3 if n == 0 else 5])]
    if n == 0: return
    c = "#6FA8A8" if n == 1 else "#6CF0EC"; m.tub([(x + .1, 2.1, z), (x + .2, 1.95, z - .7), (x + .5, .9, z - 1.2), (x + 1.2, .5, z - 1.5)], [.12, .16 + .02 * n, .2 + .02 * n, .26], c, n=6, luciu=1, lumina=.4 if n > 1 else .1)
    if n >= 3: [m.sfera((x + .1 + .1 * i, 2.5 + .45 * i, z), .22 + .08 * i, "#F4FBFF", n=7, m=4, lumina=.35) for i in range(n - 1)]
    if n >= 3: [m.adauga(tufa("#5FA86A", .34, "#FF9AD0", i), (x + a, .05, z + b)) for i, (a, b) in enumerate(((-1.3, -1.0), (1.4, .3)))]
    if n >= 4: m.adauga(bambus(), (x - 1.2, 0, z + .4)); m.adauga(bambus(), (5.0, 0, 1.4))
    if n >= 5: m.adauga(maimuta(), (x + .1, 2.0, z + .2), (0, -14, 0)); lampa(m, (4.4, 0, -1.6), 5, 1.0, "#8A7488")
def bambus():
    m = Model("")
    for i in range(4): x, z, h = (0, .35, -.3, .1)[i], (0, .2, .15, -.3)[i], (3.2, 2.6, 2.3, 2.8)[i]; m.cil((x, h / 2, z), .08, h, "#7FC84A", n=6, sub=3); [m.sfera((x + .2 * s, h * f, z), (.34, .07, .12), "#4FA83A", n=6, m=3, rot=(0, 40 * i, s * 24)) for f, s in ((.95, 1), (.75, -1), (.6, 1))]
    return m
def maimuta():
    m = Model(""); m.sfera((0, .3, 0), (.32, .36, .28), "#C9A07A", n=8, m=5); m.sfera((0, .8, -.05), .28, "#C9A07A", n=9, m=6); m.sfera((0, .77, -.22), (.2, .2, .13), "#FF9A8A", n=8, m=5); [m.sfera((s * .08, .83, -.34), .035, "#2B2A38", n=4, m=3) for s in (-1, 1)]; m.cutie((0, 1.07, -.04), (.42, .1, .34), "#FFFFFF", r=.03); return m


# 7c. Turnul cu clopot
@M
def clop_turn(m, n):
    q = cul("#A8707A", n)
    if n == 0: corp(m, (0, 0, 1.4), (3.0, 4.0, 3.0), 0, "#A8707A", sam=36); return
    corp(m, (0, 0, 1.4), (3.0, 4.4, 3.0), n, "#A8707A", trim="#E8D0B8", sam=36, inclin=.9); usa(m, (0, .1, -.2), 1.0, 1.9, n, "#5A3A5C", "#E8D0B8"); [m.cutie((a, 5.4, 1.4 + b), (.36, 2.0, .36), cul("#E8D0B8", n), r=.03) for a in (-1.1, 1.1) for b in (-1.1, 1.1)]; m.cutie((0, 4.5, 1.4), (3.0, .22, 3.0), cul("#E8D0B8", n), r=.03)
    m.strung((0, 6.4, 1.4), [(2.2, -.1), (2.25, .02), (1.1, 1.0), (.03, 2.0)], cul("#C94A2F", n), n=4, rot=(0, 45, 0), unghi=30, luciu=.5)
    if n >= 3: geam(m, (0, 3.2, -.12), .6, .9, n, "#C94A2F", "#FF9A3D")
    if n >= 4: m.tor((0, 6.42, 1.4), 2.2, .09, AUR if n > 4 else ALB, n=4, m=4, rot=(0, 45, 0), luciu=1); m.sfera((0, 8.45, 1.4), .18, AUR, n=7, m=5, luciu=1)
    if n >= 5: steag(m, (0, 8.55, 1.4), .8)
@M
def clop_clopot(m, n):
    P = [(.72, 0), (.62, .12), (.46, .45), (.36, .85), (.2, 1.0), (.02, 1.04)]; c = ["#7A8078", "#9A8A5C", "#D8A83A", AUR, AUR, "#FFD84A"][n]
    if n == 0: m.strung((2.6, .15, -1.4), P, c, n=12, rot=(70, 0, 40)); return
    s = [1, .75, .85, 1, 1.1, 1.2][n]; m.strung((0, 6.3 - 1.05 * s, 1.4), [(a * s, b * s) for a, b in P], c, n=14, luciu=1); m.sfera((0, 6.28 - 1.05 * s, 1.4), .15 * s, "#5B6377", n=7, m=4); m.cil((0, 6.32, 1.4), .1, 2.3, cul("#8A5A33", n), n=6, rot=(0, 0, 90))
    if n >= 3: m.cil((.0, 3.9, 1.05), .025, 2.4, "#E8D9B8", n=4)
    if n >= 4: stea(m, (0, 6.3 - .68 * s, 1.4 - .52 * s), .16 * s, "#FFFFFF")
    if n >= 5: [m.tor((0, 5.6, 1.4), r, .04, "#FFF3B0", n=18, m=3, rot=(90, 0, 0), arc=70, lumina=1, umbra=False) for r in (1.75, 2.15)]; [m.tor((0, 5.6, 1.4), r, .04, "#FFF3B0", n=18, m=3, rot=(90, 0, 180), arc=70, lumina=1, umbra=False) for r in (1.75, 2.15)]
@M
def clop_scara(m, n):
    scara(m, (0, 0, -2.0), 1.9, 4, n, "#D8C0B8", (.2, .4)) if n else scara(m, (0, 0, -2.0), 1.9, 4, 0, "#A8909A", (.2, .4))
    if n >= 1:
        for i in range(8): f = i / 7; m.cutie((1.75, .4 + 3.7 * f, .1 + 2.6 * f), (.75, .12, .5), cul("#D8C0B8", n), r=0)
    if n >= 2: [m.cil((2.05, .8 + 3.7 * f, .1 + 2.6 * f), .035, .8, cul(CUPRU, n), n=4) for f in (0, .33, .66, 1)]; m.tub([(2.05, 1.2, .1), (2.05, 4.9, 2.7)], .05, cul(CUPRU, n), n=5, luciu=1)
    if n >= 3: [(m.cutie((s * 1.35, .5, -1.8), (.5, 1.0, .5), "#8A7488", r=.04), m.strung((s * 1.35, 1.0, -1.8), [(.26, 0), (.32, .16), (.24, .16)], CUPRU, n=8, luciu=1), m.strung((s * 1.35, 1.1, -1.8), [(.2, 0), (.22, .15), (.02, .6)], "#FFB02E", n=7, lumina=1)) for s in (-1, 1)]
    if n >= 4: m.banda([-.6, .6], [-3.4, -2.0], .06, lambda i, j: "#C9303A"); [m.adauga(tufa("#5FA86A", .4, "#FFB02E", s + 3), (s * 2.6, 0, -.8)) for s in (-1, 1)]
    if n >= 5: [m.adauga(leu(), (s * 2.5, 0, -2.2), (0, 0, 0)) for s in (-1, 1)]
def leu(c=AUR):
    m = Model(""); m.cutie((0, .2, 0), (.8, .4, 1.0), "#8A7488", r=.04); m.sfera((0, .72, .1), (.3, .4, .36), c, n=8, m=5, luciu=1); m.sfera((0, 1.18, -.15), .36, intuneca(hexa(c), .8), n=9, m=5, luciu=.6); m.sfera((0, 1.18, -.34), .25, c, n=8, m=5, luciu=1); [m.sfera((s * .09, 1.24, -.56), .04, "#2B2A38", n=4, m=3) for s in (-1, 1)]; [m.capsula((s * .18, .75, -.15), (s * .18, .46, -.35), .1, .11, c, n=6, luciu=1) for s in (-1, 1)]; return m


# ---------------------------------------------------------------- 8. Templul din junglă
PT, JAD = "#D8C08A", "#3FC89A"
@M
def tem_trepte(m, n):
    for i in range(3): m.cutie((0, .3 + .6 * i, 1.6 + .5 * i), (8.4 - 1.5 * i, .6, 5.0 - .9 * i), cul(PT, n), rot=(0, 0, 0 if n else (1, -1.5, 2)[i]), r=.05 if n > 1 else 0, grad=intuneca(cul(PT, n), .8))
    scara(m, (0, 0, -1.9), 2.0, 6, n, "#E8D8A8", (.3, .32))
    if n <= 1: [m.adauga(tufa("#5F8A3A", .4, None, i), (x, y, z)) for i, (x, y, z) in enumerate(((-3.2, 0, -1.2), (2.9, .6, -.3), (-1.8, 1.2, .2)))]; moloz(m, (2.6, 0, -1.8), 1.0, 7, "#A8986A", lemn=False)
    if n >= 3: [m.cutie((s * 1.2, .9, -1.0), (.34, 1.8, 2.0), cul(PT, n), r=.04) for s in (-1, 1)]; [m.cutie((x, 1.0, -.72), (.5, .16, .1), JAD, r=0, lumina=.2) for x in (-3.0, -2.2, 2.2, 3.0)]
    if n >= 4: m.banda([-.55, .55], [-3.4, -1.9], .06, lambda i, j: "#C9303A"); [m.cutie((s * 1.2, 1.86, -1.0), (.44, .12, 2.1), JAD if n < 5 else AUR, r=.02, luciu=1) for s in (-1, 1)]
@M
def tem_sanctuar(m, n):
    y = 1.8; corp(m, (0, y, 2.7), (3.8, 2.2, 2.4), n, PT, trim="#F0E0B0", sam=41, inclin=.92)
    m.panou((0, y + .95, 1.42), 1.2, 1.8, "#2A3A34", "-z") if n else None
    if n >= 2: [m.cutie((s * .75, y + .95, 1.4), (.3, 1.9, .3), cul("#F0E0B0", n), r=.03) for s in (-1, 1)]; m.cutie((0, y + 2.0, 1.38), (2.0, .3, .34), cul("#F0E0B0", n), r=.03)
    if n >= 3: m.panou((0, y + .8, 1.36), .9, 1.5, "#6CFFC8", "-z", lumina=.7)
    if n >= 4: [m.tor((s * 1.35, y + 1.2, 1.44), .22, .06, JAD, n=10, m=4, rot=(90, 0, 0), luciu=1) for s in (-1, 1)]
    if n >= 5: m.sfera((0, y + 2.05, 1.18), .17, "#FF4F6E", n=7, m=5, luciu=1, lumina=.4)
@M
def tem_coloane(m, n):
    q = cul("#E8D8A8", n)
    for i, (x, z) in enumerate(((-2.9, .3), (-1.75, .3), (1.75, .3), (2.9, .3))):
        y = .6 if abs(x) > 2.4 else 1.2; h = (3.4 if abs(x) > 2.4 else 2.8) if n else (1.6, .7, 2.1, 1.0)[i]
        m.cil((x, y + h / 2, z), .27, h, q, n=9, r2=.23, sub=2, grad=intuneca(q, .8)); m.cutie((x, y + .1, z), (.72, .2, .72), q, r=.03); n and m.cutie((x, y + h, z), (.7, .22, .7), q, r=.03)
        if n >= 3: [m.tor((x, y + h * f, z), .27, .05, JAD if n < 5 else AUR, n=9, m=4, luciu=1) for f in (.2, .85)]
    if n == 0: m.cil((3.9, .28, -1.4), .27, 2.2, q, n=8, rot=(90, 60, 0)); return
    if n >= 2: [m.cutie((s * 2.3, 4.15, .3), (1.9, .3, .7), q, r=.04) for s in (-1, 1)]
    if n >= 4: [m.strung((s * x, 4.3, .3), [(.24, 0), (.3, .14), (.22, .14)], AUR, n=8, luciu=1) for s in (-1, 1) for x in (1.75, 2.9)]; [m.strung((s * x, 4.4, .3), [(.18, 0), (.2, .14), (.02, .55)], "#FFB02E", n=7, lumina=1) for s in (-1, 1) for x in (1.75, 2.9)]
@M
def tem_statui(m, n):
    for s in (-1, 1): m.adauga(jaguar(n), (s * 4.7, 0, -1.3), (0, 0, 0) if n else (0, s * 25, s * 14), 1.0)
    if n >= 4: [m.adauga(tufa("#4FBF5A", .36, "#FF5C8A", i), (s * 5.6, 0, -1.6)) for i, s in enumerate((-1, 1))]
def jaguar(n):
    m = Model(""); q = cul("#C9A85A", n) if n < 5 else hexa(AUR); l = .15 if n < 3 else .7; m.cutie((0, .35, 0), (1.1, .7, 1.2), cul(PT, n), r=.04)
    m.sfera((0, 1.2, .1), (.38, .62, .42), q, n=9, m=6, luciu=l); [m.capsula((a * .22, 1.2, -.2), (a * .22, .78, -.38), .13, .14, q, n=6, luciu=l) for a in (-1, 1)]
    if n == 0: return m
    m.sfera((0, 1.95, -.08), (.44, .38, .4), q, n=10, m=6, luciu=l); m.sfera((0, 1.83, -.42), (.2, .15, .14), intuneca(q, 1.12), n=7, m=4, luciu=l); [m.sfera((a * .32, 2.28, 0), .13, q, n=6, m=4, luciu=l) for a in (-1, 1)]
    [m.sfera((a * .17, 2.03, -.42), .075, "#3A2A20" if n < 3 else "#5CFFC0", n=6, m=4, lumina=0 if n < 3 else 1) for a in (-1, 1)]
    if n >= 3: m.tor((0, 1.62, -.02), .36, .07, JAD, n=10, m=4, luciu=1)
    if n >= 4: [m.placa((a * .14, 2.6, .02), [(-.1, -.2), (.1, -.2), (.12 * a, .35)], .06, ("#FF5C3D", "#5CC0F0")[a > 0], rot=(0, 0, -a * 14)) for a in (-1, 1)]; m.placa((0, 2.68, .02), [(-.11, -.24), (.11, -.24), (0, .42)], .06, AUR)
    return m
@M
def tem_altar(m, n):
    y, z = 1.2, -.05; q = cul("#E8D8A8", n)
    if n == 0: m.cutie((-.3, 1.4, .5), (1.0, .4, .7), q, rot=(0, 20, 12), r=0); return
    x = -4.6; z = 1.3; m.cutie((x, .25, z), (1.9, .5, 1.5), q, r=.04); m.cutie((x, .75, z), (1.3, .6, 1.0), q, r=.04, conic=1.15); m.cutie((x, 1.14, z), (1.7, .18, 1.3), cul(JAD, n), r=.03, luciu=.8)
    if n >= 2: m.sfera((x, 1.6, z), .36, cul(JAD, n), n=10, m=7, luciu=1, lumina=[0, 0, .1, .35, .6, .8][n])
    if n >= 3: [m.strung((x + s * .62, 1.22, z), [(.14, 0), (.17, .1), (.1, .1), (.02, .4)], "#FFB02E", n=6, lumina=.9) for s in (-1, 1)]
    if n >= 4: [m.placa((x + .75 * math.cos(a), 1.65 + .75 * math.sin(a), z + .3), [(-.08, -.2), (.08, -.2), (0, .3)], .05, AUR, rot=(0, 0, math.degrees(a) - 90), luciu=1) for a in [math.pi * k / 8 for k in range(9)]]
    if n >= 5: m.tor((x, 1.65, z + .3), .58, .06, AUR, n=16, m=4, rot=(90, 0, 0), luciu=1); m.strung((x, 1.9, z), [(.35, 0), (.05, 3.4)], "#8CFFD8", n=8, capace=False, lumina=.8, umbra=False)
@M
def tem_creasta(m, n):
    y, z = 4.0, 2.7; q = cul(PT, n)
    if n == 0: moloz(m, (.5, 1.9, 1.7), 1.2, 9, "#A8986A", lemn=False); [m.tub([(x, 3.6, 1.7), (x + .1, 3.0, 1.4), (x, 2.3, 1.45)], .06, "#5F8A3A", n=4) for x in (-1.4, 1.5)]; return
    m.cutie((0, y + .2, z), (4.0, .4, 2.6), q, r=.04); m.cutie((0, y + .9, z + .2), (2.8, 1.1, .7), q, r=.05, conic=.85)
    if n >= 2: [m.cutie((x, y + .9, z - .2), (.42, .5, .12), "#2A3A34" if n < 3 else JAD, r=.02, lumina=0 if n < 3 else .4) for x in (-.85, 0, .85)]
    if n >= 3: m.cutie((0, y + 1.6, z + .2), (2.0, .4, .6), q, r=.04)
    if n >= 4: [m.placa((x, y + 2.05 - .1 * abs(x) * 2, z + .2), [(-.16, -.3), (.16, -.3), (0, .55)], .12, ("#FF5C3D", "#FFD21F", "#3FC89A")[i % 3], rot=(0, 0, -x * 22)) for i, x in enumerate((-.9, -.45, 0, .45, .9))]
    if n >= 5: m.cil((0, y + 1.0, z - .28), .42, .12, AUR, n=14, rot=(90, 0, 0), luciu=1); [m.placa((.62 * math.cos(a), y + 1.0 + .62 * math.sin(a), z - .26), [(-.09, -.12), (.09, -.12), (0, .2)], .06, AUR, rot=(0, 0, math.degrees(a) - 90), luciu=1) for a in [math.pi * k / 5 for k in range(10)]]


# 8b. Tabăra arheologilor
def cort(m, p, n, c, w=2.8, h=2.1, d=2.6):
    x, y, z = p; q = cul(c, n)
    if n == 0: m.sfera((x, .1, z), (1.3, .35, 1.0), q, n=9, m=4, taie=0, neted=False); m.cil((x + .5, .6, z), .04, 1.4, "#85705C", n=4, rot=(0, 0, 40)); return
    for s in (-1, 1): m.cutie((x + s * w / 4, h / 2, z), (.08, math.hypot(w / 2, h), d), q if n < 3 or s > 0 else amesteca(q, (1, 1, 1), .12), rot=(0, 0, s * math.degrees(math.atan2(w / 2, h))), r=0)
    m.placa((x, 0, z - d / 2 + .15), [(-w / 2 + .1, 0), (w / 2 - .1, 0), (0, h - .1)], .04, intuneca(q, .55)); m.cil((x, h, z), .05, d + .5, "#8A5A33", n=5, rot=(90, 0, 0))
    if n >= 2: [m.placa((x + s * .7, 0, z - d / 2 + .1), [(s * .6, 0), (-s * .15, 0), (-s * .68, h - .25)], .05, amesteca(q, (1, 1, 1), .3)) for s in (-1, 1)]
    if n >= 4: m.sfera((x, h * .62, z - d / 2 - .02), .12, "#FFE27A", n=6, m=4, lumina=1); m.cutie((x, .1, z - .6), (.8, .2, 1.4), "#5C8AD8", r=.05)
    if n >= 5: steag(m, (x, h, z - d / 2 - .1), .8, "#FFC928")
@M
def tab_corturi(m, n):
    cort(m, (-3.6, 0, 1.4), n, "#E8B45C"); (n >= 2 or n == 0) and cort(m, (0, 0, 2.4), n, "#5FA86A"); n >= 3 and cort(m, (3.5, 0, 1.7), n, "#D8705A")
    if n >= 1: [m.capsula((-1.6 + .4 * math.cos(a), .1, -.6 + .4 * math.sin(a)), (-1.6 - .4 * math.cos(a), .16, -.6 - .4 * math.sin(a)), .09, .09, "#8A5A33", n=5) for a in (0, 1.05, 2.1)]
    if n >= 2: m.strung((-1.6, .15, -.6), [(.26, 0), (.3, .18), (.03, .8)], "#FFA02E", n=7, lumina=1); m.strung((-1.6, .15, -.7), [(.14, 0), (.02, .5)], "#FFE96A", n=6, lumina=1)
    if n >= 5: ghirlanda(m, (-3.6, 2.2, .0), (3.5, 2.2, .3), 11, .3)
@M
def tab_sapatura(m, n):
    x, z = 1.6, -2.3; m.cutie((x, .03, z), (4.2, .06, 2.2), "#A8824F", r=0); m.cutie((x, .07, z), (3.4, .06, 1.6), "#6E5232", r=0)
    if n == 0: buruieni(m, (x, .05, z), 7, 4); return
    m.adauga(piatra(.3, "#B9955A", 3), (x + 2.2, 0, z + .7)); m.sfera((x + 2.3, .05, z - .2), (.7, .45, .6), "#B98F55", n=8, m=4, taie=0)
    if n >= 2: [m.cil((x + a, .3, z + b), .04, .6, "#FFF0D0", n=4) for a in (-2.0, 0, 2.0) for b in (-1.0, 1.0)]; [m.cutie((x, .5, z + b), (4.0, .04, .04), "#FF5C3D", r=0) for b in (-1.0, 1.0)]; m.cil((x + 1.6, .5, z), .04, 1.1, "#C98B4F", n=5, rot=(0, 0, -24)); m.cutie((x + 1.38, .12, z), (.3, .3, .06), "#8D93A6", rot=(0, 0, -24), r=0)
    if n >= 3:      # scheletul unui dinozaur
        c = "#FFF6E0"; m.tub([(x - 1.3, .2, z), (x - .4, .34, z), (x + .5, .3, z), (x + 1.3, .14, z + .2)], [.06, .1, .08, .03], c, n=5); m.sfera((x - 1.45, .28, z - .1), (.36, .24, .26), c, n=8, m=5); m.sfera((x - 1.5, .36, z - .32), .07, "#4A3A2A", n=5, m=3); [m.tor((x - .5 + .28 * i, .1, z), .34, .045, c, n=9, m=4, rot=(-90, 90, 0), arc=180) for i in range(4)]
    if n >= 4: m.cutie((x - 2.6, .35, z + .2), (.9, .7, .8), "#C98B4A", r=.03); m.strung((x - 2.6, .7, z + .2), [(.12, 0), (.24, .2), (.12, .4), (.16, .46)], "#E8703D", n=9, luciu=.6)
    if n >= 5: m.sfera((x + .2, .3, z - .55), .2, JAD, n=7, m=5, luciu=1, lumina=.5); m.strung((x - 2.0, 0, z - .9), [(.2, 0), (.28, .24), (.1, .4), (.16, .5)], AUR, n=9, luciu=1)
@M
def tab_atelier(m, n):
    x, z = -4.2, -1.9; q = cul("#C98B4F", n); m.cutie((x, .8, z), (2.2, .12, 1.0), q, rot=(0, 0, 0 if n else 9), r=.02); [m.cutie((x + a, .4, z + b), (.1, .8, .1), q, r=0) for a in (-.95, .95) for b in (-.35, .35) if n or a < 0]
    if n == 0: return
    m.cutie((x - .4, .9, z), (.9, .04, .6), "#FFF0D0", rot=(0, 12, 0), r=0)
    if n >= 2: [m.cil((x + a, 1.6, z + b), .05, 3.0 - .3 * (b < 0), "#8A5A33", n=5) for a in (-1.25, 1.25) for b in (-.7, .8)]; m.cutie((x, 3.0, z), (3.0, .08, 2.1), cul("#5C8AD8", n), rot=(-8, 0, 0), r=.02)
    if n >= 3: m.strung((x + .6, .86, z), [(.1, 0), (.18, .16), (.08, .32), (.13, .38)], "#E8703D", n=8); m.cil((x + .15, 1.0, z - .2), .12, .05, "#BDEBFF", n=9, rot=(70, 0, 0), luciu=1); m.cil((x + .15, .9, z - .25), .03, .2, "#4A3A44", n=4)
    if n >= 4: m.adauga(lada(.6), (x + 1.6, 0, z + .3)); m.adauga(lada(.45, "#E0B070"), (x + 1.6, .6, z + .3)); m.sfera((x - .8, 1.05, z + .2), .2, "#5CC0F0", n=8, m=6); m.sfera((x - .8, 1.05, z + .12), .16, "#5FC86A", n=7, m=4)
    if n >= 5: ghirlanda(m, (x - 1.4, 2.75, z - 1.0), (x + 1.4, 2.75, z - 1.0), 7, .18); m.sfera((x + 1.6, 1.25, z + .3), .2, AUR, n=7, m=5, luciu=1)


# 8c. Grădina cu fântână
@M
def gr_fantana(m, n):
    z = -.4; q = cul("#E8E0D0", n); a = ["#6E7A5A", "#6FA8A8", "#5CD0F0", "#5CD8FF", "#6CE0FF", "#7CE8FF"][n]; m.cil((0, .3, z), 1.8, .6, q, n=14, bizou=.06); m.cil((0, .58, z), 1.5, .08, a, n=14, luciu=1, lumina=.3 if n > 1 else 0)
    if n == 0: m.cil((.4, .8, z), .2, .9, q, n=7, rot=(0, 0, 24)); [m.adauga(tufa("#5F8A3A", .35, None, i), (x, .3, z - .9)) for i, x in enumerate((-1.2, 1.1))]; return
    m.cil((0, 1.2, z), .22, 1.4, q, n=8); m.strung((0, 1.75, z), [(.2, 0), (.95, .3), (1.0, .4), (.85, .34)], q, n=12)
    if n >= 2: m.cil((0, 2.08, z), .85, .06, a, n=12, lumina=.3, luciu=1); [m.tub([(.9 * math.cos(t), 2.08, z + .9 * math.sin(t)), (1.2 * math.cos(t), 1.8, z + 1.2 * math.sin(t)), (1.3 * math.cos(t), .6, z + 1.3 * math.sin(t))], [.06, .08, .1], "#A8F0FF", n=5, lumina=.5) for t in [2 * math.pi * k / 6 for k in range(6)]]
    if n >= 3: m.cil((0, 2.45, z), .12, .8, q, n=7); m.strung((0, 2.75, z), [(.1, 0), (.5, .18), (.52, .26), (.44, .22)], q, n=10); m.strung((0, 2.9, z), [(.05, 0), (.12, .5), (.3, .8), (.04, .72)], "#C8F6FF", n=7, lumina=.6)
    if n >= 4: [m.adauga(peste(c), (1.0 * math.cos(t), .66, z + 1.0 * math.sin(t)), (0, -math.degrees(t), 0)) for t, c in ((-1.9, "#FF7A3D"), (-1.1, "#FFD21F"))]; m.tor((0, .6, z), 1.72, .09, JAD if n < 5 else AUR, n=16, m=4, luciu=1)
    if n >= 5: m.tor((0, 2.13, z), 1.0, .06, AUR, n=14, m=4, luciu=1); stea(m, (0, 3.95, z), .3)
def peste(c): m = Model(""); m.sfera((0, .05, 0), (.13, .12, .28), c, n=7, m=4); m.placa((0, .08, .32), [(0, 0), (.16, .16), (.16, -.16)], .04, c, rot=(0, 90, 0)); return m
@M
def gr_flori(m, n):
    for s in (-1, 1):
        x = s * 3.9; m.cutie((x, .1, -1.6), (2.6, .2, 1.6), "#7A5636" if n else "#8A7458", r=.03)
        if n == 0: buruieni(m, (x, .1, -1.6), 6, int(s) + 3); continue
        flori(m, x - 1.1, x + 1.1, -2.2, -1.0, [0, 4, 8, 11, 13, 15][n], int(s) + 5, ("#FF5C8A", "#FFD21F", "#FFFFFF", "#B45CFF", "#FF8A3D") if n > 1 else ("#C98AA0", "#C9B87A"), r=.13 + .012 * n)
        if n >= 3: m.cutie((x, .16, -2.42), (2.7, .3, .12), "#E8E0D0", r=.02); m.adauga(tufa("#4FBF5A", .5, "#FF5C8A", 2), (x + s * 1.6, 0, -.6))
        if n >= 4: m.strung((x, .2, -.2), [(.35, 0), (.45, .5), (.05, .55)], "#E8703D", n=9); m.sfera((x, 1.15, -.2), .55, "#4FBF5A", n=9, m=6, grad="#2F8A3A"); [m.sfera((x + .5 * math.cos(t), 1.2 + .4 * math.sin(t * 2), -.2 - .5 * abs(math.sin(t))), .11, "#FF9AD0", n=5, m=3) for t in (.4, 1.2, 2.0, 2.8)]
        if n >= 5: [m.adauga(fluture(c), (x + a, 1.3 + b, -2.0), (0, 30 * a, 20)) for a, b, c in ((-.7, .3, "#FFB02E"), (.6, .7, "#5CC0FF"))]
def fluture(c): m = Model(""); m.capsula((0, -.1, 0), (0, .1, 0), .025, .025, "#3A2A44", n=4); [m.placa((s * .14, .05, 0), [(-.13, -.02), (.12, -.16), (.16, .18), (-.13, .06)] if s > 0 else [(.13, -.02), (-.12, -.16), (-.16, .18), (.13, .06)], .02, c, lumina=.3) for s in (-1, 1)]; return m
@M
def gr_pergola(m, n):
    z = 2.5; q = cul("#F0E6D8", n); P = [(x, zz) for x in (-3.0, -1.0, 1.0, 3.0) for zz in (z - .8, z + .8)]
    for i, (x, zz) in enumerate(P): h = 2.8 if n else (2.6, 1.2, .8, 2.0, 1.9, .6, 2.5, 1.4)[i]; m.cutie((x, h / 2, zz), (.24, h, .24), q, r=.02)
    if n == 0: m.cutie((-1.4, 2.4, z - .8), (3.4, .16, .16), q, rot=(0, 0, 9), r=0); return
    [m.cutie((0, 2.85, z + s * .8), (7.0, .2, .2), q, r=.02) for s in (-1, 1)]; [m.cutie((-3.2 + 6.4 * i / 8, 3.02, z), (.14, .16, 2.4), q, r=0) for i in range(9)]
    if n >= 2: r = random.Random(9); [m.sfera((r.uniform(-3.2, 3.2), 3.1 + r.uniform(0, .2), z + r.uniform(-1, .9)), r.uniform(.3, .5), "#4FBF5A", n=7, m=4, grad="#2F8A3A") for _ in range(4 + 2 * n)]
    if n >= 3: r = random.Random(5); [m.strung((-3.0 + .6 * i, 2.75, z - 1.0), [(.02, -.5 - .2 * (i % 2)), (.15, -.12), (.1, 0)], ("#B48BFF", "#D8A8FF")[i % 2], n=6, lumina=.2) for i in range(11)]
    if n >= 4: [m.adauga(banca("#E8D8B8"), (x, 0, z), (0, 90, 0)) for x in (-2.0, 2.0)]; [lampa(m, (s * 3.5, 0, z - 1.3), n, 1.7, "#5A7A6A") for s in (-1, 1)]
    if n >= 5: ghirlanda(m, (-3.0, 2.6, z - .95), (3.0, 2.6, z - .95), 12, .2, ("#FFE27A", "#FFB0D8"))


# ---------------------------------------------------------------- 9. Orașul din nori
NOR = "#FFFFFF"
def norisor(m, p, s=1.0, k=4, sam=1, c=NOR):
    r = random.Random(sam); [m.sfera((p[0] + (i - (k - 1) / 2) * .75 * s, p[1] + r.uniform(-.1, .12) * s, p[2] + r.uniform(-.3, .3) * s), (.62 + .2 * (i % 2)) * s, c, n=9, m=5, grad="#C9D8FF", luciu=0) for i in range(k)]
def elice(m, p, r, c, n, pale=3, ax=0):
    for i in range(pale): a = 2 * math.pi * i / pale + .3; m.cutie((p[0] + r / 2 * math.cos(a), p[1] + r / 2 * math.sin(a), p[2]), (r, r * .22, .06), c, rot=(0, 0, math.degrees(a)), r=0)
    m.sfera(p, r * .16, AUR if n > 2 else "#8D93A6", n=8, m=5, luciu=1)
@M
def nori_insula(m, n):
    q = cul("#8AD84F", n); m.strung((0, -.1, 1.2), [(.6, -.4), (3.6, -.25), (4.4, .1), (4.2, .3)], cul("#B98A6A", max(1, n)), n=16, scara=(1.15, 1, .75)); m.cil((0, .24, 1.2), 4.3, .2, q, n=16, scara=(1.15, 1, .75))
    norisor(m, (-4.6, 0, -1.0), .9, 4, 1); norisor(m, (4.4, 0, -1.2), 1.0, 4, 2)
    if n == 0: buruieni(m, (-1.5, .3, -1.0), 6, 3, "#9AA86A"); moloz(m, (2.0, .3, -.8), .8, 3); return
    if n >= 2: norisor(m, (0, -.1, -2.4), .9, 6, 3); [m.adauga(tufa("#5FC84A", .4, "#FF9AD0", i), (x, .32, z)) for i, (x, z) in enumerate(((-3.4, .2), (3.3, .6)))]
    if n >= 3: m.adauga(copac("#7FD84F", h=2.8, r=.75, forme=2, sam=5), (-4.0, .3, 2.0)); m.banda([-.5, .5], [-1.7, .1], .36, lambda i, j: "#F0E0C0")
    if n >= 4: flori(m, -3.2, -1.0, -1.3, -.6, 8, 4); flori(m, 1.2, 3.0, -1.2, -.5, 8, 6); m.tub([(4.6, .3, .9), (5.0, .1, .5), (5.1, -.3, .3)], [.2, .24, .3], "#7FD8FF", n=6, lumina=.4)
    if n >= 5: [m.tor((0, .1, 1.6), 5.6 + .22 * i, .11, c, n=26, m=4, rot=(-90, 0, 0), arc=180, lumina=.75, umbra=False) for i, c in enumerate(("#8F6BFF", "#5CB8FF", "#6BE86B", "#FFE14A", "#FF9A3D", "#FF5C6E"))]
@M
def nori_turn(m, n):
    turn(m, (-.6, .3, 1.8), 1.45, 4.0, n, "#FFF0E0", r2=1.05, sam=51, trim="#8FB8F0", k=12)
    if n: usa(m, (-.6, .35, .38), .85, 1.6, n, "#5C8AF0", "#FFFFFF"); con(m, (-.6, 4.3, 1.8), 1.15, 1.5, n, "#5C8AF0", 12)
    if n >= 2: geam(m, (-.6, 2.9, .58), .7, .75, n, "#FF8A5C", "#FFD21F")
@M
def nori_aripi(m, n):
    p = (-.6, 4.35, .25); q = cul("#FFFFFF", n)
    if n == 0: m.cutie((1.6, .55, -.6), (2.6, .5, .08), "#A89A8C", rot=(70, 20, 10), r=0); return
    m.cil((p[0], p[1], .6), .14, .8, "#8A5A33", n=6, rot=(90, 0, 0)); R = 2.3
    for i in range(4):
        a = math.pi / 2 * i + .45; ca, sa = math.cos(a), math.sin(a); m.cutie((p[0] + R / 2 * ca, p[1] + R / 2 * sa, p[2]), (R, .1, .1), "#8A5A33", rot=(0, 0, math.degrees(a)), r=0)
        if n == 1 and i == 2: continue
        m.cutie((p[0] + R * .6 * ca - .24 * sa, p[1] + R * .6 * sa + .24 * ca, p[2] - .02), (R * .74, .5, .05), q if n < 4 else ("#FF8A9A", "#FFD86A", "#8AD8FF", "#A8E88A")[i], rot=(0, 0, math.degrees(a)), r=0)
        if n >= 3: [m.cutie((p[0] + R * f * ca - .24 * sa, p[1] + R * f * sa + .24 * ca, p[2] - .06), (.05, .5, .04), "#8A5A33", rot=(0, 0, math.degrees(a)), r=0) for f in (.4, .62, .84)]
        if n >= 5: m.sfera((p[0] + R * 1.02 * ca, p[1] + R * 1.02 * sa, p[2]), .13, AUR, n=6, m=4, luciu=1)
    m.sfera((p[0], p[1], p[2] - .1), .24, "#E8503D" if n < 4 else AUR, n=8, m=5, luciu=.9)
@M
def nori_casa(m, n): corp(m, (2.5, .3, 1.8), (2.4, 1.9, 2.2), n, "#FFD0A8", trim="#FFFFFF", sam=53); acoperis(m, (2.5, 2.2, 1.8), 2.5, 2.8, 1.2, n, "#FF8A5C", horn=n >= 2); usa(m, (3.0, .35, .68), .7, 1.35, n, "#8F5CE8"); geam(m, (2.0, 1.35, .68), .65, .65, n, "#8F5CE8", "#FFFFFF")
def balon(m, p, r, c1, c2, n, cos=True):
    x, y, z = p; q1, q2 = cul(c1, n), cul(c2, n); k = 12
    m.strung(p, [(r * .3, -r * 1.15), (r * .72, -r * .7), (r * 1.0, 0), (r * .86, r * .55), (r * .45, r * .9), (.02, r)], q1, n=k, grad=lambda co, nn: (q1 if int((math.atan2(co.z - z, co.x - x) / (2 * math.pi) * k + .5) % k) % 2 else q2), luciu=.6, unghi=80)
    if cos: m.cutie((x, y - r * 1.95, z), (r * .55, r * .42, r * .55), cul("#C98B4F", n), r=.03); [m.cil((x + a * r * .24, y - r * 1.45, z + b * r * .24), .02, r * .75, "#8A5A33", n=3) for a in (-1, 1) for b in (-1, 1)]
@M
def nori_baloane(m, n):
    if n == 0: m.sfera((-3.4, .45, -.6), (.9, .2, .6), "#A88A90", n=8, m=4, neted=False); m.cutie((-4.3, .5, -.5), (.5, .4, .5), "#85705C", rot=(0, 20, 20), r=0); return
    C = [("#FF5C6E", "#FFE9D0"), ("#5CB8FF", "#FFFFFF"), ("#FFC93A", "#FF8A3D"), ("#8F6BFF", "#FFD0F0"), ("#5CD67A", "#FFF6B0")]; P = [(-4.2, 4.6, 1.2, .95), (4.7, 5.4, 2.0, 1.05), (-3.2, 7.3, 2.6, .7), (2.6, 7.6, 2.8, .75), (5.5, 3.3, .6, .55)]
    for i in range(n): balon(m, P[i][:3], P[i][3], *C[i], n)
    for i in range(min(2, n)): x, y, z, r = P[i]; m.tub([(x, y - 2.1 * r, z), (x * .82, .4, z)], .025, "#E8D9B8", n=3)
    if n >= 5: stea(m, (-4.2, 4.7, .22), .3); stea(m, (4.7, 5.5, .92), .3)
@M
def nori_pod(m, n):
    q = cul("#D8A86A", n); k = 8
    for i in range(k):
        if n == 0 and i not in (0, 1, 7): continue
        f = (i + .5) / k; m.cutie((-1.9 + 3.8 * f, .55 + .55 * math.sin(math.pi * f), -3.0), (3.8 / k * .88, .1, 1.0), q, rot=(0, 0, 26 * math.cos(math.pi * f)), r=0)
    norisor(m, (-2.7, .1, -3.0), .7, 3, 8); norisor(m, (2.7, .1, -3.0), .7, 3, 9)
    if n: [m.tub([(-1.9 + 3.8 * f, 1.15 + .55 * math.sin(math.pi * f), -3.0 + s * .48) for f in (0, .25, .5, .75, 1)], .05 if n < 3 else .07, "#E8D9B8" if n < 3 else ALB if n < 5 else AUR, n=5, luciu=.7) for s in (-1, 1)]; [m.cil((-1.9 + 3.8 * f, .85 + .55 * math.sin(math.pi * f), -3.48), .04, .65, q if n < 3 else ALB, n=4) for f in (0, .25, .5, .75, 1)]
    if n >= 4: [m.sfera((s * 1.95, 1.35, -3.48), .17, "#FFE27A", n=7, m=5, lumina=1) for s in (-1, 1)]
    if n >= 5: [m.placa((-1.4 + .7 * i, 1.28 + .5 * math.sin(math.pi * (i + .7) / 5.4), -3.55), [(-.13, .1), (.13, .1), (0, -.2)], .02, ("#FF5C6E", "#FFD21F", "#5CB8FF", "#8AE05C", "#B48BFF")[i]) for i in range(5)]


# 9b. Portul de baloane
@M
def port_platforma(m, n):
    podea(m, -5.0, 2.4, -2.0, 1.6, 1.0, n, "#D8A86A", sam=55); [norisor(m, (x, .1, z), .95, 4, i + 11) for i, (x, z) in enumerate(((-3.6, -2.2), (0, -2.5), (3.4, -1.8)))]
    if n >= 2: balustrada(m, (-5.0, -1.95), (-2.0, -1.95), 1.0, n, .65); balustrada(m, (.4, -1.95), (2.4, -1.95), 1.0, n, .65); scara(m, (-.8, 0, -3.3), 1.6, 4, n, "#E8D8C8", (.24, .32))
    if n >= 3: [lampa(m, (x, 1.0, -1.8), n, 1.5, "#5C6BA8") for x in (-4.9, 2.3)]
    if n >= 4: m.cil((-4.6, 2.9, 1.2), .07, 3.8, ALB, n=5); m.strung((-4.25, 4.5, 1.2), [(.34, 0), (.14, 1.3)], "#FF7A3D", n=8, rot=(0, 0, -82), capace=False); m.strung((-3.85, 4.56, 1.2), [(.27, 0), (.22, .3)], ALB, n=8, rot=(0, 0, -82), capace=False)
    if n >= 5: ghirlanda(m, (-4.9, 2.9, -1.8), (2.3, 2.9, -1.8), 13, .35)
@M
def port_balon(m, n):
    x, z = -2.0, .3
    if n == 0: m.sfera((x, 1.15, z), (1.7, .3, 1.0), "#A88A90", n=10, m=4, neted=False); m.cutie((x + 1.9, 1.35, z), (.9, .7, .9), "#85705C", rot=(0, 0, 24), r=0); return
    balon(m, (x, 5.4 if n > 1 else 4.6, z), 1.9 if n > 1 else 1.3, "#FF5C6E", "#FFE9D0" if n < 3 else "#FFD21F", n, cos=False); r = 1.0; m.cutie((x, 1.55, z), (1.3, .95, 1.2), cul("#C98B4F", n), r=.05, conic=1.1); [m.tub([(x + a * .6, 2.0, z + b * .55), (x + a * .55, 3.5, z + b * .5)], .03, "#8A5A33", n=3) for a in (-1, 1) for b in (-1, 1)]
    if n >= 2: m.strung((x, 2.35, z), [(.16, 0), (.14, .2), (.02, .75)], "#FFB02E", n=7, lumina=1); m.cil((x, 2.2, z), .18, .3, "#8D93A6", n=8, luciu=1)
    if n >= 3: m.tor((x, 2.05, z), .72, .07, ALB if n < 5 else AUR, n=4, m=4, rot=(0, 45, 0)); [m.sfera((x + a * .72, 1.5, z - .5), .16, "#C9A86A", n=6, m=4) for a in (-1, 1)]
    if n >= 4: stea(m, (x, 5.4, z - 1.95), .6, "#FFFFFF"); m.tor((x, 5.0, z), 1.93, .08, ALB, n=16, m=4)
    if n >= 5: m.tor((x, 5.9, z), 1.8, .08, AUR, n=16, m=4, luciu=1); steag(m, (x, 7.25, z), .8)
@M
def port_depozit(m, n):
    corp(m, (4.5, .3, 1.6), (2.8, 2.3, 2.6), n, "#8FC8F0", sam=57); acoperis(m, (4.5, 2.6, 1.6), 2.9, 3.2, 1.3, n, "#8F5CE8"); usa(m, (4.5, .35, .28), 1.3, 1.7, n, "#FF8A3D")
    if n >= 1: m.adauga(lada(.7), (3.0, .3, -.6))
    if n >= 3: m.adauga(lada(.5, "#E0B070"), (3.0, 1.0, -.6)); m.adauga(butoi("#5C8AD8"), (5.6, .3, -.6))
    if n >= 4: [balon(m, (5.3 + .35 * i, 3.4 + .5 * i, .2), .3, c, ALB, n, cos=False) for i, c in enumerate(("#FF5C6E", "#FFD21F", "#5CD67A")[:2])]; m.tub([(5.3, 3.0, .2), (5.5, 1.2, -.5)], .015, ALB, n=3)
    norisor(m, (4.6, .05, .4), .8, 4, 21)


# 9c. Turnul vremii
@M
def vreme_turn(m, n):
    turn(m, (0, .2, 1.6), 1.6, 5.2, n, "#E8E4FF", r2=1.15, benzi="#A8C8FF" if n >= 3 else None, sam=61, trim="#8F6BFF", k=12); [norisor(m, (x, .1, z), 1.0, 4, i + 31) for i, (x, z) in enumerate(((-2.4, .2), (2.4, .2)))]
    if n: usa(m, (0, .25, .05), 1.0, 1.8, n, "#8F6BFF"); m.cil((0, 5.55, 1.6), 1.55, .3, cul("#8F6BFF", n), n=12)
    if n >= 2: geam(m, (0, 3.2, .3), .7, .85, n, "#FF8AB8", "#FFD21F")
    if n >= 3: m.sfera((0, 5.7, 1.6), 1.25, "#9FE0FF", n=14, m=6, taie=0, luciu=1, lumina=.25)
    if n >= 4: m.cil((0, 4.5, .4), .5, .12, ALB, n=12, rot=(90, 0, 0)); [m.cutie((.12 * a, 4.5 + .1 * b, .3), (.05, .36, .04), "#FF4F5E", rot=(0, 0, 40), r=0) for a, b in ((1, 1),)]; [m.sfera((.38 * math.cos(t), 4.5 + .38 * math.sin(t), .32), .04, "#5C6BA8", n=4, m=3) for t in [math.pi / 4 * i for i in range(8)]]
@M
def vreme_girueta(m, n):
    y = 7.0 if n >= 1 else .6; x, z = 0, 1.6
    if n == 0: m.cil((2.3, .5, -1.2), .05, 1.6, "#85808C", n=5, rot=(0, 0, 65)); m.cutie((3.0, .6, -1.2), (.7, .5, .06), "#85808C", rot=(30, 0, 30), r=0); return
    m.cil((x, y - .55, z), .06, 2.0, cul("#5C6BA8", n), n=5); c = cul(AUR, n)
    m.placa((x, y + .5, z), [(-1.0, .0), (-.6, .28), (-.6, .08), (.55, .08), (.8, .32), (1.05, .32), (.85, 0), (1.05, -.32), (.8, -.32), (.55, -.08), (-.6, -.08), (-.6, -.28)], .1, c, luciu=1)
    if n >= 2: [m.cil((x + a * .5, y - .1, z + b * .5), .03, 1.0, c, n=4, rot=(90 if b else 0, 0, 90 if a else 0)) for a, b in ((.01, 0), (0, .01))]
    if n >= 3:  # cocoșul
        m.sfera((x, y + .95, z), (.42, .3, .14), "#FF7A5C", n=8, m=5, luciu=.6); m.sfera((x - .36, y + 1.28, z), (.18, .2, .12), "#FF7A5C", n=7, m=5, luciu=.6); m.strung((x - .52, y + 1.26, z), [(.07, 0), (.01, .18)], AUR, n=5, rot=(0, 0, 90)); [m.sfera((x - .36 + .1 * i, y + 1.5 - .04 * i, z), .08, "#FF3B4A", n=5, m=3) for i in (-1, 0, 1)]; [m.tub([(x + .3, y + 1.0, z), (x + .6, y + 1.3 + .15 * i, z), (x + .8, y + 1.05 + .28 * i, z)], [.09, .08, .02], ("#5CB8FF", "#8F6BFF", "#5CD67A")[i], n=5) for i in range(3)]
    if n >= 4: [(m.cil((x + 1.5 * math.cos(t) * .55, y - .7, z + 1.5 * math.sin(t) * .55), .03, .85, "#8D93A6", n=3, rot=(0, -math.degrees(t), 90)), m.sfera((x + 1.2 * math.cos(t), y - .7, z + 1.2 * math.sin(t)), .2, "#FF5C6E", n=8, m=5, taie=-.1, rot=(90, -math.degrees(t), 0))) for t in (.3, 2.4, 4.5)]
    if n >= 5: m.tor((x, y + .5, z), 1.25, .05, AUR, n=20, m=4, rot=(90, 0, 0), luciu=1)
@M
def vreme_paratrasnet(m, n):
    x, z = 4.1, 1.0; norisor(m, (x, .1, z - .6), .8, 4, 41)
    if n == 0: m.cil((x, .8, z), .12, 1.4, "#85808C", n=6, rot=(0, 0, 14)); m.cil((x - .7, .3, z - .6), .09, 1.8, "#85808C", n=5, rot=(70, 60, 0)); return
    m.cil((x, .4, z), .7, .5, cul("#8F6BFF", n), n=10, r2=.5); m.cil((x, 2.6, z), .13, 4.4, cul("#5C6BA8", n), n=7, r2=.07); m.strung((x, 4.75, z), [(.12, 0), (.01, .8)], AUR if n > 1 else "#8D93A6", n=6, luciu=1)
    [m.tor((x, 1.4 + .6 * i, z), .34 - .03 * i, .08, cul("#FF8A5C", n), n=10, m=5, luciu=.8) for i in range(min(5, n + 1))]
    if n >= 3: m.sfera((x, 4.7, z), .34, "#C8B8FF", n=10, m=7, luciu=1, lumina=.5)
    if n >= 4: norisor(m, (x, 6.6, z), .75, 4, 43, "#B8B0E8"); m.placa((x, 5.75, z - .1), [(.1, .5), (-.28, -.05), (-.02, -.05), (-.16, -.5), (.3, .12), (.05, .12), (.28, .5)], .1, "#FFE14A", lumina=1)
    if n >= 5: norisor(m, (-4.2, 5.2, 1.2), .8, 4, 45); [m.sfera((-4.9 + .4 * i, 4.0 - .3 * (i % 2), 1.0), (.07, .15, .07), "#5CC8FF", n=5, m=4, lumina=.6) for i in range(4)]; m.sfera((-3.6, 5.9, 1.9), .7, "#FFD84A", n=12, m=8, lumina=.9)


# ---------------------------------------------------------------- 10. Stația spațială
MET, ALBS, ACC, ENERGIE = "#7C88B0", "#F0F4FF", "#FF7A3D", "#4FE8FF"
def modul(m, p, r, h, n, c=ALBS, k=14, sam=1):
    x, y, z = p; q = cul(c, n); m.cil((x, y + h / 2, z), r, h if n else h * .5, q, n=k, bizou=.08, grad=intuneca(q, .72), luciu=.7)
    if n == 0: moloz(m, (x + r, y, z - r * .7), .8, sam, "#6E7488", lemn=False); m.cutie((x - r * .3, y + h * .55, z - r * .8), (r * .9, .1, .6), "#6E7488", rot=(24, 10, 18), r=0)
    if n >= 3: m.tor((x, y + h * .82, z), r * 1.0, .06, ACC, n=k, m=4)
def hublou(m, p, r, n): m.cil((p[0], p[1], p[2]), r * 1.3, .12, cul(MET, n), n=10, rot=(90, 0, 0), luciu=.9); m.cil((p[0], p[1], p[2] - .08), r, .08, "#4A5468" if n < 2 else ENERGIE if n < 5 else "#FFE58A", n=10, rot=(90, 0, 0), lumina=[0, 0, .5, .7, .8, 1][n], luciu=1)
@M
def cup_baza(m, n):
    modul(m, (0, 0, 1.6), 2.9, 1.7, n, sam=71, k=18)
    if n == 0: return
    m.cutie((0, .85, -1.3), (1.5, 1.6, .5), cul(MET, n), r=.08); [m.panou((s * .32, .85, -1.57), .58, 1.3, "#4A5468" if n < 2 else "#2F6FC8", "-z", luciu=.9) for s in (-1, 1)]
    if n >= 2: [hublou(m, (2.6 * math.sin(a), 1.0, 1.6 - 2.86 * math.cos(a)), .24, n) for a in (-.62, .62)]; m.cutie((0, .1, -2.1), (1.7, .2, 1.4), MET, r=.04)
    if n >= 4: [m.cutie((s * .85, .85, -1.6), (.1, 1.5, .08), ENERGIE, r=0, lumina=1) for s in (-1, 1)]; m.cutie((0, 1.78, -1.5), (1.7, .16, .5), ACC, r=.04)
    if n >= 5: m.tor((0, .3, 1.6), 3.0, .09, AUR, n=20, m=4, luciu=1)
@M
def cup_cupola(m, n):
    y, z = 1.7, 1.6
    if n == 0: [m.tor((0, y - .8, z), 2.5, .07, "#6E7488", n=9, m=4, rot=(90, a, 0), arc=t) for a, t in ((20, 100), (80, 60))]; return
    m.sfera((0, y, z), 2.55, ["", "#6E8494", "#7FD0FF", "#8FDCFF", "#9FE6FF", "#B0F0FF"][n], n=18, m=8, taie=0, luciu=1, lumina=[0, 0, .15, .25, .3, .35][n], grad="#3F6FC8" if n > 1 else "#4A5468")
    [m.tor((0, y, z), 2.58, .055 + .01 * n, cul(ALBS, n) if n < 5 else AUR, n=20, m=4, rot=(90, a, 0), arc=180, luciu=.9) for a in ((0, 60, 120) if n > 1 else (30,))]; m.tor((0, y, z), 2.6, .1, cul(MET, n), n=20, m=4)
    if n >= 3: m.tor((0, y + 1.35, z), 2.2, .05, cul(ALBS, n), n=20, m=4)
    if n >= 4: m.cil((0, y + 2.6, z), .5, .22, ACC, n=10)
@M
def cup_inel(m, n):
    p = (0, 3.0, 1.6); q = cul(MET, n)
    if n == 0: m.tor((3.4, .3, -1.2), 1.4, .16, "#6E7488", n=8, m=5, rot=(20, 0, 24), arc=130); return
    m.tor(p, 3.7, .14 + .02 * n, q if n < 3 else ALBS, n=26, m=5, rot=(14, 0, 12), luciu=.8)
    if n >= 2: [m.sfera(P, .22, ENERGIE, n=7, m=5, lumina=1) for P in inel(p, 3.7, 14, 12, 6)]
    if n >= 3: [m.cutie(P, (.7, .5, .7), ACC, rot=(14, 0, 12), r=.08) for P in inel(p, 3.7, 14, 12, 3, .5)]
    if n >= 4: m.tor(p, 4.15, .05, ENERGIE, n=26, m=4, rot=(14, 0, 12), lumina=1)
    if n >= 5: m.tor(p, 3.35, .06, AUR, n=26, m=4, rot=(14, 0, 12), luciu=1)
def inel(p, r, ux, uz, k, f=0.0):
    from mathutils import Matrix, Vector
    M4 = Matrix.Rotation(math.radians(ux), 4, "X") @ Matrix.Rotation(math.radians(uz), 4, "Z")
    return [tuple(M4 @ Vector((r * math.cos(2 * math.pi * (i + f) / k), 0, r * math.sin(2 * math.pi * (i + f) / k))) + Vector(p)) for i in range(k)]
@M
def cup_laborator(m, n):
    x, z = -4.6, .6; q = cul(ALBS, n)
    if n == 0: m.cil((x, .5, z), .9, 1.4, "#7C8090", n=10, rot=(0, 20, 84)); return
    m.cil((x, 1.1, z), 1.0, 2.6, q, n=12, rot=(90, 0, 0), bizou=.15, luciu=.8, grad=intuneca(q, .75)); [m.cutie((x, .2, z + s * .8), (1.6, .4, .3), cul(MET, n), r=.04) for s in (-1, 1)]; hublou(m, (x, 1.15, z - 1.32), .5, n); m.cil((x + 1.3, 1.0, z + .6), .4, 1.2, cul(MET, n), n=9, rot=(0, 0, 90))
    if n >= 3: m.cil((x, 2.35, z), .06, .7, MET, n=5); m.sfera((x, 2.75, z), .13, "#FF5C5C", n=6, m=4, lumina=1); [m.tor((x, 1.1, z + s * .7), 1.02, .06, ACC, n=12, m=4, rot=(90, 0, 0)) for s in (-1, 1)]
    if n >= 4: [(m.cil((x + a, .5, z - 2.0), .2, .7, "#BDF4FF", n=8, luciu=1, lumina=.25), m.cil((x + a, .36, z - 2.0), .17, .4, c, n=8, lumina=.8)) for a, c in ((-.6, "#7CFF6B"), (0, "#FF6BC8"), (.6, "#FFE14A"))]
    if n >= 5: m.sfera((x, 1.15, z - 1.34), .3, "#7CFF6B", n=9, m=6, lumina=.7); m.tor((x, 1.15, z - 1.42), .62, .05, AUR, n=14, m=4, rot=(90, 0, 0), luciu=1)
@M
def cup_panouri(m, n):
    x, z = 4.9, 1.2; m.cil((x, 1.4, z), .1, 2.8, cul(MET, max(1, n)), n=6) if n else m.cil((x, .5, z), .1, 1.0, "#6E7488", n=6, rot=(0, 0, 16))
    for i in range(max(1, min(3, (n + 1) // 2 + (n > 0)))) if n else [0]:
        y = 1.6 + 1.05 * i
        if n == 0: m.cutie((x - .4, .3, z - .9), (1.9, .08, .9), "#4A5468", rot=(18, 20, 6), r=0); break
        m.cutie((x, y, z - .1), (2.4, .95, .08), cul(ALBS, n) if n < 5 else AUR, rot=(28, 0, 0), r=.02, luciu=.8)
        for a in range(4): m.cutie((x - .87 + .58 * a, y, z - .16), (.52, .82, .05), "#4A6078" if n == 1 else ("#2F5FD8", "#3F7BFF")[(a + i) % 2], rot=(28, 0, 0), r=0, luciu=1, lumina=.1 if n < 4 else .3)
    if n >= 4: [m.cil((x + s * .9, .35, z - 1.6), .28, .7, ACC, n=9, luciu=.7) for s in (-1, 1)]; m.tub([(x - .9, .7, z - 1.6), (x, 1.0, z - 1.6), (x + .9, .7, z - 1.6)], .05, ENERGIE, n=5, lumina=1)
    if n >= 5: m.placa((x, .45, z - 1.95), [(.1, .3), (-.18, -.03), (0, -.03), (-.1, -.3), (.2, .07), (.02, .07), (.16, .3)], .06, "#FFE14A", lumina=1)
@M
def cup_far(m, n):
    y, z = 4.3, 1.6
    if n == 0: m.cil((-2.2, .3, -1.9), .14, 1.8, "#6E7488", n=6, rot=(80, 40, 0)); return
    m.cil((0, y + .6, z), .13, 1.5, cul(MET, n), n=7); m.sfera((0, y + 1.55, z), .28 + .04 * n, "#6E8494" if n == 1 else "#FFE14A" if n < 4 else ENERGIE, n=10, m=7, lumina=L(n))
    if n >= 3: [m.cutie((s * .42, y + 1.0, z), (.7, .08, .1), ALBS, rot=(0, 0, s * 26), r=0) for s in (-1, 1)]
    if n >= 4: [m.tor((0, y + 1.55, z), r, .045, ENERGIE, n=16, m=4, rot=(u, 0, v), lumina=1, umbra=False) for r, u, v in ((.8, 20, 30), (1.0, -30, 50))]
    if n >= 5: m.strung((0, y + 1.8, z), [(.12, 0), (.5, 3.0)], "#C8FAFF", n=8, capace=False, lumina=.85, umbra=False); stea(m, (0, y + 1.55, z - .5), .3)


# 10b. Rampa de lansare
@M
def ra_rampa(m, n):
    q = cul(MET, n); m.cutie((0, .3, .8), (6.0, .6, 4.0), q, r=.08, conic=.94); m.cil((-.4, .66, .8), 1.5, .16, "#4A5478", n=14)
    if n == 0: moloz(m, (1.6, .6, -.4), 1.0, 3, "#6E7488", lemn=False); return
    [m.cutie((-2.7 + .6 * i, .62, -1.1), (.32, .04, .22), "#FFD21F" if n > 1 else "#A89A70", rot=(0, 30, 0), r=0) for i in range(10)]
    if n >= 2: scara(m, (1.9, 0, -2.0), 1.1, 3, n, ALBS, (.2, .3)); m.tor((-.4, .72, .8), 1.3, .06, "#FFD21F", n=16, m=4)
    if n >= 3: [m.cil((x, .8, z), .14, .4, ACC, n=8) for x in (-2.7, 2.7) for z in (-.8, 2.4)]; [m.sfera((x, 1.05, z), .12, ENERGIE, n=6, m=4, lumina=1) for x in (-2.7, 2.7) for z in (-.8, 2.4)]
    if n >= 4: [m.sfera((s * 3.9, 1.0, 1.2), 1.0, ALBS, n=12, m=8, luciu=.9) for s in (1,)]; m.tor((3.9, 1.0, 1.2), 1.02, .07, ACC, n=14, m=4)
    if n >= 5: m.cutie((-4.2, .8, -.6), (1.4, 1.3, .8), ALBS, r=.08); m.panou((-4.2, .95, -1.02), 1.1, .7, "#1D2A50", "-z"); [m.panou((-4.55 + .23 * i, .8 + .06 * i, -1.05), .15, .2 + .12 * i, ENERGIE, "-z", lumina=1) for i in range(4)]
@M
def ra_racheta(m, n):
    x, z = -.4, .8; q = cul(ALBS, n)
    if n == 0: m.strung((x + .8, 1.2, z - .3), [(.75, 0), (.8, 1.2), (.7, 2.0)], "#7C8090", n=10, rot=(0, 0, 76)); m.strung((-2.6, 1.0, z - .6), [(.6, 0), (.03, 1.0)], "#8A7078", n=9, rot=(80, 0, 0)); return
    m.strung((x, 1.1, z), [(.55, 0), (.85, .5), (.95, 1.8), (.85, 3.2), (.55, 4.3)], q, n=14, luciu=.8, grad=intuneca(q, .8)); m.strung((x, 5.4, z), [(.55, 0), (.34, .75), (.03, 1.4)], cul("#FF4F5E", n), n=14, luciu=.8); m.strung((x, .75, z), [(.6, 0), (.42, .35)], "#4A5478", n=10)
    for a in (-90, 30, 150): m.placa((x + .95 * math.cos(math.radians(a)), 1.5, z + .95 * math.sin(math.radians(a))), [(-.25, 1.1), (-.25, -.2), (.65, -.75), (.5, .15)], .12, cul("#FF4F5E", n), rot=(0, -a, 0), r=.02, luciu=.6)
    if n >= 2: hublou(m, (x, 4.0, z - .76), .32, n)
    if n >= 3: [m.tor((x, y, z), r, .06, "#FF4F5E", n=14, m=4, umbra=False) for y, r in ((2.1, .93), (4.75, .7))]; hublou(m, (x, 3.0, z - .9), .2, n)
    if n >= 4: [m.strung((x + s * 1.05, 1.0, z + .3), [(.24, 0), (.3, .3), (.3, 1.9), (.03, 2.6)], ALBS, n=9, luciu=.8) for s in (-1, 1)]; stea(m, (x, 2.2, z - 1.0), .3)
    if n >= 5: m.strung((x, .95, z), [(.03, -.75), (.4, -.3), (.5, 0)], "#FFB02E", n=9, lumina=1); [m.sfera((x + a, .85, z + b), .42, "#FFFFFF", n=8, m=5, lumina=.3) for a, b in ((-1.1, -.5), (-.4, -1.0), (.7, -.9), (1.2, -.2))]; m.tor((x, 5.45, z), .62, .06, AUR, n=14, m=4, luciu=1, umbra=False)
@M
def ra_turn(m, n):
    x, z = 1.7, 1.6; q = cul(ACC, n); H = 5.8 if n else 2.2
    [m.cutie((x + a, .6 + H / 2, z + b), (.14, H, .14), q, r=0) for a in (-.45, .45) for b in (-.45, .45)]
    for i in range(int(H / 1.1)): [m.cutie((x, 1.1 + 1.1 * i, z + s * .45), (.95, .1, .1), q, r=0) for s in (-1, 1)]; n > 1 and m.cutie((x, 1.65 + 1.1 * i, z - .45), (.08, 1.3, .08), q, rot=(0, 0, 40 if i % 2 else -40), r=0)
    if n == 0: m.cutie((x + .8, .75, z - 1.6), (.14, 3.0, .14), "#6E7488", rot=(84, 30, 0), r=0); return
    m.cutie((x - .75, 4.4, z - .3), (1.2, .22, .5), cul(MET, n), r=.03)
    if n >= 2: m.cutie((x, 6.6, z), (1.3, .5, 1.3), ALBS, r=.05)
    if n >= 3: m.cutie((x - .75, 2.8, z - .3), (1.2, .16, .4), MET, r=.03); m.cil((x, 7.2, z), .05, .9, MET, n=5); m.sfera((x, 7.7, z), .15, "#FF4F4F", n=7, m=5, lumina=1)
    if n >= 4: [m.cutie((x, 1.2 + 1.1 * i, z - .52), (.9, .08, .06), ENERGIE, r=0, lumina=1) for i in range(5)]
    if n >= 5: steag(m, (x + .4, 6.85, z - .4), 1.0); m.cutie((x + .75, 4.5, z), (.7, 1.0, .9), "#8FDCFF", r=.05, luciu=1, lumina=.3)


# 10c. Antena
@M
def an_soclu(m, n): modul(m, (0, 0, 1.4), 1.8, 1.4, n, sam=81); n and m.cil((0, 2.1, 1.4), .8, 1.6, cul(MET, n), n=10, r2=.5); n >= 2 and usa(m, (0, .05, -.38), .75, 1.2, n, ACC, MET); n >= 4 and [hublou(m, (s * 1.15, .8, .0), .2, n) for s in (-1, 1)]; n >= 5 and m.tor((0, 1.35, 1.4), 1.86, .08, AUR, n=16, m=4, luciu=1)
@M
def an_farfurie(m, n):
    if n == 0: m.strung((3.0, .2, -.8), [(.2, 0), (1.0, .2), (1.5, .55)], "#7C8090", n=12, rot=(24, 0, 18), capace=False); m.strung((3.0, .26, -.8), [(1.5, .5), (1.0, .15), (.2, 0)], "#6E7488", n=12, rot=(24, 0, 18), capace=False); return
    q = cul(ALBS, n); r = [0, 1.7, 2.1, 2.4, 2.6, 2.8][n]; p = (0, 3.6, 1.2); u = (-52, 0, -14)
    m.strung(p, [(.25, 0), (r * .62, r * .16), (r, r * .46)], intuneca(hexa(MET), .9), n=18, rot=u, capace=False); m.strung(p, [(r, r * .46), (r * .62, r * .2), (.25, .05), (.01, .04)], q, n=18, rot=u, capace=False, luciu=.8)
    from mathutils import Matrix, Vector
    M4 = Matrix.Translation(p) @ Matrix.Rotation(math.radians(u[0]), 4, "X") @ Matrix.Rotation(math.radians(u[2]), 4, "Z"); T = lambda *v: tuple(M4 @ Vector(v))
    F = T(0, r * .95, 0); [m.tub([T(r * .8 * math.cos(a), r * .32, r * .8 * math.sin(a)), F], .045, cul(MET, n), n=4) for a in (.3, 2.4, 4.5)]; m.sfera(F, .2, ACC if n < 4 else ENERGIE, n=8, m=5, lumina=0 if n < 2 else .8)
    if n >= 3: m.tor(T(0, r * .46, 0), r, .07, ACC if n < 5 else AUR, n=20, m=4, rot=u, luciu=1)
    if n >= 4: [m.tor(T(0, r * (1.15 + .28 * i), 0), .4 + .28 * i, .045, ENERGIE, n=16, m=3, rot=u, lumina=1, umbra=False) for i in range(n - 2)]
@M
def an_relee(m, n):
    for i, (x, z, h) in enumerate(((-4.2, .6, 2.6), (4.2, .8, 3.2), (-2.9, -1.6, 1.7), (2.9, -1.7, 1.9))[:2 if n < 3 else 4]):
        if n == 0: m.cil((x, .4, z), .16, .9, "#6E7488", n=6, rot=(0, 0, 18 - 30 * i)); continue
        m.cil((x, .2, z), .5, .4, cul(MET, n), n=8, r2=.35); m.cil((x, h / 2, z), .09, h, cul(ALBS, n), n=6); m.sfera((x, h + .15, z), .24, "#6E8494" if n == 1 else ENERGIE if i % 2 else "#FFE14A", n=8, m=5, lumina=L(n)); n >= 2 and [m.tor((x, h * f, z), .22, .05, ACC, n=8, m=4) for f in (.5, .7)]
    if n >= 4: m.tub([(-4.2, 2.75, .6), (-1.4, 2.1, 1.4)], .03, ENERGIE, n=4, lumina=1); m.tub([(4.2, 3.35, .8), (1.4, 2.1, 1.4)], .03, ENERGIE, n=4, lumina=1)
    if n >= 5: m.adauga(robot(), (0, 0, -2.0))
def robot(c=ALBS):
    m = Model(""); m.sfera((0, .5, 0), (.36, .4, .32), c, n=10, m=7, luciu=.9); m.sfera((0, 1.05, 0), (.4, .3, .34), c, n=10, m=7, luciu=.9); m.sfera((0, 1.05, -.2), (.3, .19, .18), "#1D2A50", n=9, m=6, luciu=1); [m.sfera((s * .12, 1.07, -.37), .055, ENERGIE, n=6, m=4, lumina=1) for s in (-1, 1)]; m.cil((0, 1.42, 0), .025, .25, MET, n=4); m.sfera((0, 1.58, 0), .07, "#FF5C5C", n=5, m=4, lumina=1); [m.capsula((s * .4, .65, 0), (s * .55, .35, -.1), .08, .09, ACC, n=6) for s in (-1, 1)]; m.cil((0, .08, 0), .26, .12, MET, n=10); return m


# 10d. Sera spațială
@M
def se_sera(m, n):
    m.cutie((0, .25, 1.2), (7.0, .5, 3.4), cul(ALBS, n), r=.06, luciu=.6); z = 1.2
    if n == 0: [m.tor((x, .5, z), 1.6, .07, "#6E7488", n=12, m=4, rot=(-90, 90, 0), arc=t) for x, t in ((-3.2, 180), (-.8, 70), (2.6, 110))]; return
    [m.tor((-3.3 + 6.6 * i / 4, .5, z), 1.65, .07 if n < 4 else .1, cul(ALBS, n) if n < 5 else AUR, n=16, m=4, rot=(-90, 90, 0), arc=180, luciu=.8) for i in range(5)]
    bm_c = "#6E8494" if n == 1 else "#8FE8FF"; m.cil((0, .5, z + .1), 1.55, 6.5, bm_c, n=16, rot=(0, 0, 90), luciu=1, lumina=.05 if n < 2 else .2, grad=lambda p, nn: amesteca(hexa("#2F8A6A") if n > 1 else hexa("#4A5A54"), hexa(bm_c), min(1, max(0, (p.y - .5) / 1.3))))
    if n >= 2: [m.cutie((0, 2.05, z - .35), (6.6, .08, .08), ALBS, r=0)]; m.cutie((0, .5, z - 1.72), (7.0, .14, .1), ACC, r=0)
    if n >= 3: m.cil((3.6, 1.0, z), .9, .5, MET, n=12, rot=(0, 0, 90)); [m.cil((-3.7, 1.0, z), .9, .5, MET, n=12, rot=(0, 0, 90))]
@M
def se_plante(m, n):
    for i, x in enumerate((-2.6, -1.3, 0, 1.3, 2.6)):
        z = -1.4; m.cutie((x, .25, z), (1.05, .5, .8), cul("#7C88B0", n), r=.05); m.cutie((x, .5, z), (.9, .06, .65), "#5A3F2C", r=0)
        if n == 0: i % 2 == 0 and buruieni(m, (x, .5, z), 3, i, "#8A8A5A"); continue
        k = (i + n) % 5; h = .35 + .13 * n; c = ("#5FD86A", "#3FC88A", "#8AE05C", "#4FD8B0", "#6BE04F")[i]
        m.strung((x, .5, z), [(.06, 0), (.04, h)], "#3FA85A", n=5); [m.sfera((x + .2 * math.cos(t), .5 + h * .6, z + .2 * math.sin(t)), (.2, .06, .1), c, n=6, m=3, rot=(0, -math.degrees(t), 24)) for t in (0, 2.1, 4.2)]
        if n >= 2: m.sfera((x, .55 + h, z), .14 + .03 * n, ("#FF5C5C", "#FFB02E", "#B45CFF", "#FF6BC8", "#FFE14A")[i], n=8, m=5, luciu=.7, lumina=.15 if n < 4 else .4)
        if n >= 4: [m.sfera((x + s * .28, .5 + h * .75, z - .1), .11, ("#FF5C5C", "#FFB02E", "#B45CFF", "#FF6BC8", "#FFE14A")[i], n=6, m=4, luciu=.7, lumina=.3) for s in (-1, 1)]
    if n >= 3: [m.adauga(tufa("#5FE88A", .45, "#FF6BC8", i), (s * 4.5, 0, -.6)) for i, s in enumerate((-1, 1))]
    if n >= 5: m.strung((4.7, 0, .9), [(.16, 0), (.12, 1.2), (.1, 2.0)], "#5FA86A", n=7); [m.tub([(4.7, 2.0, .9), (4.7 + .8 * math.cos(t), 2.5, .9 + .8 * math.sin(t)), (4.7 + 1.2 * math.cos(t), 1.9, .9 + 1.2 * math.sin(t))], [.1, .16, .02], "#6BFFB0", n=5, lumina=.4) for t in (.5, 1.8, 3.1, 4.3, 5.5)]
@M
def se_lumina(m, n):
    for x in ((-2.0, 2.0) if n < 3 else (-2.6, 0, 2.6)):
        if n == 0: m.cutie((x, .3, -2.3), (1.2, .2, .3), "#6E7488", rot=(0, 20 * x, 10), r=0); continue
        m.cil((x, 2.5, .3), .05, 1.7, cul(MET, n), n=5); m.cutie((x, 3.3, -.2), (1.5, .16, .5), cul(MET, n), r=.04); m.cutie((x, 3.2, -.2), (1.3, .08, .36), "#6E8494" if n == 1 else "#FF9AF0", r=0, lumina=L(n)); m.tub([(x, 3.3, .3), (x, 3.3, -.2)], .05, cul(MET, n), n=5)
    if n >= 4: m.sfera((0, 4.7, 1.2), .6, "#FFE14A", n=12, m=8, lumina=1); [m.strung((.85 * math.cos(a), 4.7 + .85 * math.sin(a), 1.2), [(.1, 0), (.01, .34)], "#FFB02E", n=5, rot=(0, 0, math.degrees(a) - 90), lumina=1) for a in [math.pi / 4 * i for i in range(8)]]; m.cil((0, 3.4, 1.2), .06, 1.5, MET, n=5)
    if n >= 5: m.tor((0, 4.7, 1.2), 1.5, .06, AUR, n=20, m=4, rot=(70, 0, 20), luciu=1); m.sfera((1.4, 5.2, .9), .2, "#5CB8FF", n=8, m=6); m.sfera((-1.35, 4.25, .8), .16, "#FF8A5C", n=8, m=6)


# 10e. Reactorul
@M
def re_reactor(m, n):
    p = (0, 0, 1.4); modul(m, p, 2.0, 1.1, n, MET, sam=91)
    if n == 0: m.sfera((-.6, 1.0, 1.0), .7, "#5A5468", n=8, m=6, neted=False); return
    m.sfera((0, 2.9, 1.4), 1.05 + .06 * n, ["", "#6A7488", "#3FA8FF", ENERGIE, "#6CF4FF", "#B0FFFF"][n], n=14, m=10, lumina=L(n), luciu=1); [m.tub([(1.5 * math.cos(a), 1.0, 1.4 + 1.5 * math.sin(a)), (1.75 * math.cos(a), 2.2, 1.4 + 1.75 * math.sin(a)), (1.3 * math.cos(a), 3.6, 1.4 + 1.3 * math.sin(a))], [.2, .15, .08], cul(ALBS, n), n=6, luciu=.8) for a in (-.6, .6, 1.8, math.pi - .6, math.pi + .6)]
    if n >= 3: m.cil((0, 4.7, 1.4), .7, .4, MET, n=12, r2=.45); m.strung((0, 4.0, 1.4), [(.12, 0), (.4, .5)], ENERGIE, n=8, lumina=1)
    if n >= 4: hublou(m, (0, .55, -.62), .28, n); [m.cutie((s * .9, .55, -.4), (.5, .5, .1), ACC, rot=(0, -s * 24, 0), r=.03) for s in (-1, 1)]
    if n >= 5: m.tor((0, 1.1, 1.4), 2.05, .09, AUR, n=18, m=4, luciu=1); m.strung((0, 4.9, 1.4), [(.3, 0), (.12, 3.0)], "#C8FFFF", n=8, capace=False, lumina=1, umbra=False)
@M
def re_inele(m, n):
    p = (0, 2.9, 1.4)
    if n == 0: m.tor((3.0, .25, -1.0), 1.3, .13, "#6E7488", n=10, m=5, rot=(16, 0, 12), arc=150); m.tor((-3.1, .2, -.6), 1.0, .12, "#6E7488", n=8, m=5, rot=(-12, 0, 8), arc=120); return
    R = [(1.9, 20, 0), (2.25, -40, 25), (2.6, 70, -30), (2.95, 8, 50)]; C = [ALBS, ACC, ENERGIE, AUR]
    for i in range(min(4, n if n > 1 else 1)): r, u, v = R[i]; m.tor(p, r, .1 if i != 2 else .06, cul(C[i], n), n=26, m=5, rot=(u, 0, v), luciu=1, lumina=1 if i == 2 else 0, umbra=False)
    if n >= 3: [m.sfera(P, .2, "#FFE14A", n=7, m=5, lumina=1) for P in inel(p, 1.9, 20, 0, 3)]
    if n >= 5: [m.sfera(P, .22, "#FF6BC8", n=7, m=5, lumina=1) for P in inel(p, 2.95, 8, 50, 4)]
@M
def re_scuturi(m, n):
    for i, s in enumerate((-1, 1)):
        x = s * 4.3; q = cul(ALBS, n)
        if n == 0: m.cutie((x, .25, -.2), (1.7, .16, 1.4), "#7C8090", rot=(14, s * 20, s * 12), r=0); continue
        m.cutie((x, .25, .6), (1.7, .5, 1.6), cul(MET, n), r=.06); m.cutie((x, 1.7, .6), (.36, 2.6, 2.0), q, rot=(0, 0, -s * 8), r=.08, luciu=.8); m.cutie((x - s * .5, 1.5, -.1), (1.2, 1.9, .24), q, rot=(0, s * 24, 0), r=.08, luciu=.8)
        if n >= 2: m.cutie((x - s * .5, 1.5, -.27), (.7, 1.1, .1), "#2F5FD8", rot=(0, s * 24, 0), r=.03)
        if n >= 3: m.placa((x - s * .53, 1.5, -.36), [(0, .4), (.3, .2), (.24, -.2), (0, -.42), (-.24, -.2), (-.3, .2)], .06, ENERGIE, rot=(0, s * 24, 0), lumina=.9)
        if n >= 4: m.cutie((x, 3.1, .6), (.5, .2, 2.1), ACC, rot=(0, 0, -s * 8), r=.04); m.sfera((x + s * .1, 3.4, .6), .2, ENERGIE, n=8, m=5, lumina=1)
        if n >= 5: m.adauga(robot("#FFE9C0" if s < 0 else ALBS), (s * 2.7, 0, -2.0), (0, -s * 14, 0)); m.cutie((x - s * .5, 2.5, -.12), (1.3, .12, .3), AUR, rot=(0, s * 24, 0), r=.02, luciu=1)


LUMI_2 = [[cab_corp, cab_acop, cab_cupola, cab_telescop, cab_semineu, cab_sanie], [pat_gheata, pat_tribuna, pat_lumini],
          [forja_zid, forja_cuptor, forja_horn, forja_nicovala, forja_macara, forja_lava], [bai_bazin, bai_pavilion, bai_izvor], [clop_turn, clop_clopot, clop_scara],
          [tem_trepte, tem_sanctuar, tem_coloane, tem_statui, tem_altar, tem_creasta], [tab_corturi, tab_sapatura, tab_atelier], [gr_fantana, gr_flori, gr_pergola],
          [nori_insula, nori_turn, nori_aripi, nori_casa, nori_baloane, nori_pod], [port_platforma, port_balon, port_depozit], [vreme_turn, vreme_girueta, vreme_paratrasnet],
          [cup_baza, cup_cupola, cup_inel, cup_laborator, cup_panouri, cup_far], [ra_rampa, ra_racheta, ra_turn], [an_soclu, an_farfurie, an_relee], [se_sera, se_plante, se_lumina], [re_reactor, re_inele, re_scuturi]]
