"""Lumea 2 – Orașul neon: bulevard de noapte cu reclame, apoi viaduct peste oraș. Tramvaie și semafoare."""
from drumuri import *

ROZ, CYAN, GALB, MOV = "#FF3FA8", "#2FE6FF", "#FFE14A", "#B45CFF"
PER = ["#4A3FA0", "#5C3A94", "#35509E", "#6A3580", "#3E3A8C", "#2F5C94"]


def zgarie(i, w=5, d=8, h=13):
    """Turn cu ferestre aprinse și muchii de neon; fața spre drum este +x."""
    m = M(""); r = random.Random(i); c = PER[i % 6]; e = (ROZ, CYAN, GALB, MOV)[i % 4]; x = w / 2 + .02; m.cutie((0, h / 2, 0), (w, h, d), c, r=0, grad="#241C50", sub=(1, 3, 1))
    f = (GALB, CYAN, "#FF8AD0", "#FFF3B0"); n = 4 if aproape() else 2
    for q in range(int((h - 4.6) / 1.9)):
        for k in range(n):
            if r.random() < .68: m.panou((x + .03, 5.2 + 1.9 * q, d * ((k + .5) / n - .5)), d / n * .5, 1.05, f[r.randrange(4)], lumina=.75)
        if r.random() < .8: m.panou((w * r.choice((-.22, .2)), 5.2 + 1.9 * q, -d / 2 - .03), 1.3, 1.05, f[r.randrange(4)], "-z", lumina=.75)
    m.cutie((0, h + .1, 0), (w + .24, .2, d + .24), e, r=0, lumina=.85); m.cutie((x + .05, h / 2 + 1.8, -d / 2), (.16, h - 3.6, .16), e, r=0, lumina=.85)
    m.panou((x + .04, 1.55, 0), d * .84, 2.5, "#1B1640", luciu=1); m.panou((x + .08, 1.5, -d * .2), d * .36, 1.9, f[i % 4], lumina=.6); m.panou((x + .1, 1.3, d * .22), 1.5, 2.2, "#FF8AD0" if i % 2 else "#7DF0FF", lumina=.55); m.cutie((x + .5, 3.15, 0), (1.1, .2, d * .88), e, r=0, lumina=.8)
    return m


def reclama(i):
    """Firmă verticală cu un simbol vesel, spre jucător."""
    m = M(""); c = (ROZ, CYAN, GALB)[i % 3]; m.cutie((0, 0, 0), (1.5, 3.6, .3), "#1B1640", r=.05, luciu=.8); [m.cutie((s * .76, 0, -.06), (.09, 3.7, .3), c, r=0, lumina=1) for s in (-1, 1)]; [m.cutie((0, s * 1.82, -.06), (1.6, .09, .3), c, r=0, lumina=1) for s in (-1, 1)]
    if i % 3 == 0: m.strung((0, .7, -.2), [(.02, -.45), (.42, .1), (.45, .25), (.02, .3)], "#FF8AD0", n=9, rot=(0, 0, 0), scara=(1, 1, .3), lumina=.9); m.sfera((0, 1.1, -.2), (.4, .36, .12), "#FFF3B0", n=9, m=5, lumina=.9)
    elif i % 3 == 1: m.capsula((.18, .5, -.2), (.18, 1.35, -.2), .06, .06, GALB, n=5, lumina=1); m.sfera((-.02, .45, -.2), (.26, .2, .1), GALB, n=8, m=4, lumina=1); m.cutie((.38, 1.25, -.2), (.4, .16, .1), GALB, rot=(0, 0, -25), r=0, lumina=1)
    else: m.placa((0, .9, -.2), [(.5 * (1 if k % 2 == 0 else .45) * math.sin(math.pi * k / 5), .5 * (1 if k % 2 == 0 else .45) * math.cos(math.pi * k / 5)) for k in range(10)], .1, ROZ, lumina=1)
    [m.cutie((0, -.35 - .42 * k, -.18), (1.0 - .2 * (k % 2), .2, .06), ("#FFFFFF", c)[k % 2], r=0, lumina=.9) for k in range(3)]; return m


def palmier_neon(c=CYAN):
    m = M(""); m.cil((0, 1.9, 0), .07, 3.8, ROZ, n=5, lumina=.9); m.cil((0, .15, 0), .5, .3, "#2A2350", n=8)
    for i in range(6 if aproape() else 4): a = math.pi * i / 3; m.tub([(0, 3.8, 0), (.6 * math.cos(a), 4.15, .6 * math.sin(a)), (1.25 * math.cos(a), 3.7, 1.25 * math.sin(a))], [.05, .07, .03], c, n=4, lumina=.95)
    return m


def drum(v):
    m = M(""); r = random.Random(70 + v)
    cale(m, "#3E3870", 8, margine="#2A2350", linie=CYAN, trotuar="#574E96" if v < 3 else None, lum=.9, c2="#453E7A")
    for s in (-1, 1): m.banda(sorted((s * 3.24, s * 3.42)), [0, 20], .175, lambda i, j: ROZ if v < 3 else CYAN, lumina=.9)
    if v < 3:
        teren(m, "#2C2658", "#241E4C")
        for s in (-1, 1):
            for k in range(2): i = v * 4 + k * 2 + (s > 0); m.adauga(zgarie(i, h=[13, 9.6, 16, 11.4][i % 4]), (s * 9.0, .1, 5 + 10 * k), scara=(-s, 1, 1)); (k + v + (s > 0)) % 2 and m.adauga(reclama(i + v), (s * 5.7, 6.4, 1.2 + 10 * k))
            m.adauga(palmier_neon((CYAN, "#5CFF9A", GALB)[v]), (s * 4.45, .15, 10)); m.adauga(felinar("#2A2350", 3.8, ("#FF9AD8", "#9AF4FF")[s > 0]), (s * 4.5, .15, 0.3))
            if aproape(): z = 14.6 if s > 0 else 4.4; m.cutie((s * 4.75, .75, z), (.55, 1.2, 1.0), ROZ if s > 0 else "#3FD8A0", r=.06, luciu=.8); m.panou((s * 4.75 - s * .3, .9, z), .7, .6, "#FFF3B0", "x", lumina=.8) if s < 0 else None; m.panou((s * 4.75, 1.0, z - .52), .4, .5, "#FFF3B0", "-z", lumina=.8)
    else:           # viaduct: parapet luminos, orașul mai jos
        for s in (-1, 1):
            m.cutie((s * 3.7, .1, 10), (.42, 1.0, 20), "#4F4690", r=0, sub=(1, 1, 4)); m.cutie((s * 3.7, .68, 10), (.2, .14, 20), (ROZ, CYAN, GALB)[v - 3], r=0, lumina=.9); m.cutie((s * 3.3, -1.5, 10), (1.0, 2.4, 20), "#2C2660", r=0)
            [m.cutie((s * 3.95, 1.4, 2.5 + 5 * k), (.12, 2.0, .12), "#6A60B0", r=0) for k in range(4 if aproape() else 0)]
            for k in range(3): i = v * 3 + k + (s > 0) * 5; h = r.uniform(9, 15); x = s * (8.2 + 3.4 * (k % 2) + r.uniform(0, 1)); m.adauga(zgarie(i, 4.6, 5.4, h), (x, -6.5, 3.2 + 6.6 * k), scara=(-s, 1, 1))
        m.banda([-17, -3.8], [0, 10, 20], -6.4, lambda i, j: "#231C4A"); m.banda([3.8, 17], [0, 10, 20], -6.4, lambda i, j: "#231C4A")
        c = (CYAN, ROZ, MOV)[v - 3]        # arc luminos peste drum
        for s in (-1, 1): m.cutie((s * 4.25, 2.4, 10), (.3, 5.6, .5), "#4F4690", r=0); m.cutie((s * 4.05, 2.6, 9.7), (.1, 5.0, .1), c, r=0, lumina=1)
        m.tub([(-4.25, 5.1, 10), (-3, 6.1, 10), (0, 6.6, 10), (3, 6.1, 10), (4.25, 5.1, 10)], .2, "#4F4690", n=5); m.tub([(-4.1, 5.0, 9.75), (-2.9, 5.85, 9.75), (0, 6.3, 9.75), (2.9, 5.85, 9.75), (4.1, 5.0, 9.75)], .07, c, n=4, lumina=1)
        if v == 4: [m.cutie((-1.5 + k, 5.85, 9.6), (.6, .16, .1), (GALB, ROZ)[k % 2], rot=(0, 0, 20), r=0, lumina=1) for k in range(4)]
    return m


def jos0():
    m = M(""); simetric(lambda s, q: (m.cil((s * .82, .42, .35), .12, .84, "#2A2350", n=8, luciu=.8), m.sfera((s * .82, .9, .35), .13, CYAN, n=7, m=4, lumina=1), m.cil((s * .82, .05, .35), .24, .1, "#574E96", n=8))); dungi_sus(m, .56, .33, 1.5, .24); m.cutie((0, .24, .35), (1.5, .07, .07), GALBEN, r=0, lumina=1); return m
def inalt0():
    """Tăbliță holografică ținută de două drone."""
    m = M(""); placuta(m, 1.72, .4); m.cutie((0, 1.2, .4), (1.84, .07, .1), "#9AE4FF", r=0, lumina=1); m.cutie((0, 2.24, .4), (1.84, .07, .1), "#9AE4FF", r=0, lumina=1)
    simetric(lambda s, q: (m.cutie((s * .7, 2.55, .4), (.42, .2, .36), "#E8E4FF", r=.06, luciu=.9), m.cil((s * .7, 2.76, .4), .36, .03, CYAN, n=8, lumina=.8), m.cil((s * .7, 2.36, .4), .03, .25, "#6A60B0", n=4), m.sfera((s * .7, 2.55, .2), .06, ROZ, n=5, m=3, lumina=1))); return m
def automat_x():
    m = M(""); m.cutie((0, .98, .7), (1.6, 1.96, 1.2), "#E0305C", r=.1, seg=2, luciu=.8, grad="#8A1A4A"); m.cutie((0, 1.5, .1), (1.3, .62, .1), "#1B1640", r=.03); [m.cil((-.42 + .28 * i, 1.47, .06), .09, .38, (CYAN, GALB, "#5CFF9A", "#FFFFFF")[i], n=6, lumina=.6) for i in range(4)]; semn_x(m, .72, .06, .4); m.cutie((0, 2.02, .7), (1.5, .1, 1.1), CYAN, r=0, lumina=.9); return m
def boxe():
    m = M("")
    for x, y, w, h in ((-.43, .62, .82, 1.24), (.43, .62, .82, 1.24), (0, 1.62, 1.1, .76)):
        m.cutie((x, y, .7), (w, h, 1.1), "#2A2350", r=.05, luciu=.6); rr = w * .3; m.cil((x, y - h * .16, .12), rr, .1, ROZ, n=12, rot=(90, 0, 0), lumina=.6); m.cil((x, y - h * .16, .06), rr * .55, .06, "#1B1640", n=9, rot=(90, 0, 0), luciu=1); h > 1 and m.cil((x, y + h * .3, .12), rr * .45, .1, CYAN, n=8, rot=(90, 0, 0), lumina=.6)
    semn_x(m, 1.62, .02, .32); return m
def autobuz():
    """Vine din față, 11 m."""
    m = M(""); c = "#FF3F4F"; m.cutie((0, 1.35, 5.5), (1.8, 2.1, 10.9), c, r=.16, luciu=.9, grad="#8A1A3A", sub=(1, 1, 3)); m.cutie((0, .3, 5.5), (1.5, .2, 10.2), CYAN, r=0, lumina=1); m.cutie((0, 1.75, .04), (1.5, .8, .12), "#1B1640", r=.03, luciu=1); semn_x(m, .95, .0, .34); simetric(lambda s, q: (m.sfera((s * .66, .75, .04), .15, "#FFF8D0", n=8, m=4, lumina=1), m.cutie((s * .91, 1.8, 5.8), (.03, .7, 9.2), GALB, r=0, lumina=.6)))
    m.cutie((0, 2.5, .6), (1.2, .3, .4), "#1B1640", r=.03); m.cutie((0, 2.5, .37), (1.0, .18, .06), GALB, r=0, lumina=1); return m
def tramvai():
    m = M("")
    for z in (3, 9): m.cutie((0, 1.4, z), (1.84, 2.2, 5.7), "#E8304A", r=.18, luciu=.9, grad="#7A1540"); simetric(lambda s, q: m.cutie((s * .93, 1.8, z), (.03, .75, 4.6), "#9AF4FF", r=0, lumina=.65)); m.cutie((0, 2.56, z), (1.5, .14, 5.2), "#F2F4FA", r=.03)
    m.cutie((0, 1.2, 6), (1.4, 1.8, .5), "#2A2350", r=0); m.cutie((0, 1.85, .1), (1.45, .8, .12), "#1B1640", r=.04, luciu=1); semn_x(m, .95, .05, .36); simetric(lambda s, q: m.sfera((s * .68, .6, .1), .15, "#FFFBE0", n=8, m=4, lumina=1)); m.cutie((0, 2.42, .06), (.9, .24, .08), GALB, r=0, lumina=1); m.tub([(0, 2.6, 3), (0, 3.2, 3.6), (0, 3.7, 3.0)], .04, "#8A80D0", n=4); m.cutie((0, .16, 6), (1.3, .1, 11), CYAN, r=0, lumina=1); return m
def semafor():
    """Portal cu semafoare, în fața tramvaielor."""
    m = M(""); simetric(lambda s, q: (m.cil((s * 3.75, 2.6, 0), .12, 5.2, "#574E96", n=6), m.cil((s * 3.75, .2, 0), .3, .4, "#2A2350", n=7))); m.cutie((0, 5.1, 0), (7.7, .2, .2), "#574E96", r=0)
    for x in (-2, 0, 2): m.cutie((x, 4.35, 0), (.5, 1.3, .3), "#1B1640", r=.06, luciu=.6); [m.cil((x, 4.75 - .4 * k, -.16), .15, .06, c, n=9, rot=(90, 0, 0), lumina=1 if k == 2 else 0) for k, c in enumerate(("#6A2030", "#6A5A20", "#4FFF7A"))]
    return m
def platforma():
    m = M(""); m.cutie((0, .95, 4), (1.86, 1.4, 7.9), "#6A4FE0", r=.06, luciu=.8, grad="#3A2A9A", sub=(1, 1, 3)); m.cutie((0, 1.66, 4), (1.94, .1, 7.98), "#8A80D8", r=0); [m.cutie((s * .93, 1.68, 4), (.09, .1, 7.98), CYAN, r=0, lumina=1) for s in (-1, 1)]; [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), GALB, r=0, lumina=.8) for i in range(4)]
    m.cutie((0, .12, 4), (1.5, .14, 7.4), ROZ, r=0, lumina=1); simetric(lambda s, q: m.cutie((s * .95, 1.05, 4), (.04, .5, 6.6), "#FFD0F0", r=0, lumina=.5)); return m


def sef():
    """Pisica-disc: platou de DJ zburător. Oase: 1 discul din spate, 2 boxele, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 3.3, -1.75), (0, 3.4, .4), (0, .9, -.4), (0, 2.35, -.9))); D = "#FF4FA8"
    m.strung((0, 1.75, 0), [(.5, -.75), (1.7, -.35), (2.25, 0), (1.9, .3), (1.2, .5)], "#4A36B0", n=16, luciu=1, grad="#2A1E78"); m.tor((0, 1.75, 0), 2.24, .1, CYAN, n=18, m=4, lumina=1); [m.sfera((2.0 * math.cos(a), 1.5, 2.0 * math.sin(a)), .13, GALB, n=5, m=3, lumina=1) for a in [math.pi / 4 * i for i in range(8)]]
    m.cutie((0, 2.75, .7), (2.6, 1.5, .8), "#2A2350", r=.1, luciu=.6)
    m.cutie((0, 3.3, .2), (.3, .3, 3.6), "#574E96", r=0); m.cil((0, 3.3, -1.72), .95, .1, "#17122F", n=16, rot=(90, 0, 0), os=1, luciu=1); m.cil((0, 3.3, -1.79), .36, .06, D, n=10, rot=(90, 0, 0), os=1, lumina=.7); m.cutie((.6, 3.3, -1.8), (.5, .09, .04), "#FFFFFF", r=0, os=1, lumina=.8); m.cutie((-.6, 3.3, -1.8), (.5, .09, .04), CYAN, r=0, os=1, lumina=.8)
    simetric(lambda s, q: (m.cutie((s * 1.75, 3.3, .5), (.95, 1.9, .9), "#5A3FC8", r=.1, os=2, luciu=.7), m.cil((s * 1.75, 2.95, .02), .36, .08, D, n=11, rot=(90, 0, 0), os=2, lumina=.7), m.cil((s * 1.75, 3.8, .02), .2, .08, CYAN, n=9, rot=(90, 0, 0), os=2, lumina=.7), m.strung((s * .85, 3.45, .7), [(.4, 0), (.02, .8)], "#4A36B0", n=4, neted=False, luciu=.8)))
    m.cutie((0, 1.0, -.4), (.9, .14, .9), "#17122F", r=.03, os=3); m.sfera((0, .82, -.4), .3, ROSU, n=9, os=3, luciu=1); pilot(m, (0, 2.35, -1.05)); return m


def cer(): return comune.cer("#120B3C", "#3A1E86", "#5B2A9E", siluete=siluete_oras(["#33206E", "#3E2880", "#2A1A60"], [GALB, CYAN, "#FF8AD0"]), soare=("#FFE9F6", -17, 33, 9), stele=60)


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", automat_x), ("plin_2", boxe), ("plin_1", autobuz), ("plin_3", tramvai), ("semafor", semafor), ("rampa", rampa("#4A36B0", "#8A6CFF", GALB)), ("platforma", platforma)]
