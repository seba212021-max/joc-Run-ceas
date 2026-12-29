"""Lumea 9 – Orașul din nori: alee de marmură între insule plutitoare, apoi portul de baloane. Plăci care cad și curenți de aer."""
from drumuri import *

ROZ, VIO, AUR, NOR = "#FFB3D0", "#A98CF0", "#FFC928", "#FFFFFF"


def norisor(m, p, s=1.0, k=4, sam=1, c=NOR):
    """Nor jos, din bile turtite cu puține fețe."""
    r = random.Random(sam); n, q = (8, 4) if aproape() else (6, 3)
    for i in range(k): m.sfera((p[0] + (i - (k - 1) / 2) * .75 * s, p[1] + r.uniform(-.1, .12) * s, p[2] + r.uniform(-.3, .3) * s), (.62 + .2 * (i % 2)) * s, c, n=n, m=q, grad="#C9D8FF", luciu=0)


def insula(i=0, casa=True):
    m = M(""); m.strung((0, 0, 0), [(.1, -3.4), (1.2, -2.0), (2.3, -.7), (2.9, -.1), (2.7, .15)], "#B48A6A", n=9, neted=False, grad="#7A5A6A"); m.cil((0, .14, 0), 2.85, .3, "#7DD66A", n=9, r2=2.6)
    if casa:
        c = ("#FFD9E8", "#FFF0C8", "#D8E4FF")[i % 3]; a = ("#F0608A", "#8F6CF0", "#4F9AE8")[i % 3]; m.cil((0, 1.6, 0), 1.05, 2.8, c, r2=.92, n=9, grad=intuneca(hexa(c), .86)); m.strung((0, 2.95, 0), [(1.45, 0), (.7, 1.1), (.02, 2.1)], a, n=9, luciu=.5); m.cutie((1.0, .85, 0), (.2, 1.3, .8), a, r=.03); m.sfera((0, 5.1, 0), .16, AUR, n=6, m=4, luciu=1)
        m.cil((.98, 2.2, 0), .32, .12, "#BDEBFF", n=8, rot=(0, 0, 90), lumina=.5); m.cil((0, 2.2, -1.0), .32, .12, "#BDEBFF", n=8, rot=(90, 0, 0), lumina=.5)
    else: m.adauga(copac(("#FF9AC8", "#8BE07A")[i % 2], "#A87A5A", 3.6, 1.3, 3, i), (0, .2, 0))
    m.adauga(tufa("#5CC85A", .45, None, i), (1.7, .2, -1.2)); return m


def balonas(c1, c2, r=1.4):
    m = M(""); n = 10; m.strung((0, 0, 0), [(r * .3, -r * 1.25), (r * .75, -r * .6), (r, .1), (r * .75, r * .68), (.02, r)], c1, n=n, luciu=.6, grad=lambda p, q: hexa(c1) if int((math.atan2(q.z, q.x) / (2 * math.pi) * n) % n) % 2 else hexa(c2)); m.cutie((0, -r * 1.95, 0), (r * .5, r * .36, r * .5), "#C98B4F", r=.03); [m.cil((s * r * .22, -r * 1.55, 0), .025, r * .6, "#FFFFFF", n=3) for s in (-1, 1)]; return m


def drum(v):
    m = M(""); r = random.Random(210 + v)
    cale(m, "#D8CEDF" if v < 3 else "#E0C9A8", 5, margine=AUR, c2="#C8BCD6" if v < 3 else "#D2B890", borduri=.22, linie="#FFFFFF" if v < 3 else "#A8764A"); simetric(lambda s, q: (m.cutie((s * 3.4, -.32, 10), (.3, .9, 20), "#C9A6E0" if v < 3 else "#B98A5C", r=0), m.cutie((s * 1.7, -1.0, 10), (3.4, .6, 20), "#A98CC8" if v < 3 else "#8A6444", r=0)))
    for s in (-1, 1):
        for k in range(4 if aproape() else 2):      # marea de nori de sub drum
            z = (2.5 + 5 * k) if aproape() else 5 + 10 * k; x = s * (6.6 + 2.4 * (k % 2)); norisor(m, (x, -3.4 + .5 * (k % 2), z), 2.7, 3 if aproape() else 2, k + v, "#FFFFFF"); (k % 2 == 0) and norisor(m, (s * 13.4, -2.6, z + 1), 4.4, 2, k + v + 5, "#F4E4FF")
        if v < 3:
            m.adauga(insula(v + (s > 0), True), (s * 8.6, -.4, [5, 14, 9][v] + 2 * s), scara=(-s, 1, 1)); m.adauga(insula(v + (s > 0) + 1, False), (s * 7.4, -.9, [14.5, 4.5, 18][v] - s), scara=.72)
            for k in range(2): z = 4 + 10 * k + v; m.cil((s * 3.42, 1.1, z), .11, 1.8, "#FFFFFF", n=6); m.sfera((s * 3.42, 2.15, z), .24, "#FFF0A8", n=7, m=5, lumina=1); m.tor((s * 3.42, 1.9, z), .16, .05, AUR, n=7, m=4, luciu=1)
        else:
            m.adauga(balonas(("#FF6A8A", "#5CB8FF", "#FFB02E")[v - 3], "#FFFFFF", 1.7), (s * 7.4, 4.6, [5, 13, 9][v - 3] + 3 * s)); m.adauga(balonas(("#8F6CF0", "#FFC93A", "#4FD0A0")[v - 3], "#FFE9F4", 1.3), (s * 11.4, 7.2, [15, 4, 17][v - 3] - 2 * s))
            m.cutie((s * 6.0, .0, [12, 6, 3][v - 3]), (4.6, .24, 3.0), "#D2A878", r=0); m.cil((s * 6.6, -1.4, [12, 6, 3][v - 3]), .3, 2.8, "#A87A5A", n=6); m.adauga(lada(.8, "#E0B07A"), (s * 6.4, .1, [12.5, 6.5, 3.5][v - 3])); m.adauga(lada(.55, "#C98B4F"), (s * 5.4, .1, [11.4, 5.4, 2.4][v - 3]))
            for k in range(3 if aproape() else 2): z = (3 + 7 * k) if aproape() else 5 + 10 * k; m.cil((s * 3.42, .8, z), .09, 1.3, "#A8764A", n=5); m.sfera((s * 3.42, 1.55, z), .15, AUR, n=6, m=4, luciu=1)
            m.cutie((s * 3.42, 1.2, 10), (.07, .07, 20), "#FFFFFF", r=0)
    if v == 1:       # curcubeu peste drum
        [m.tor((0, -1.2, 14), 9.4 - .4 * k, .21, c, n=14 if aproape() else 9, m=3, rot=(-90, 0, 0), arc=180, lumina=.5) for k, c in enumerate(("#FF6A7A", "#FFB04A", "#FFE66A", "#7ADE8A", "#6AB8FF"))]
    if v == 4:
        for s in (-1, 1): m.cil((s * 4.3, 2.8, 10), .2, 5.6, "#FFFFFF", n=7); m.sfera((s * 4.3, 5.8, 10), .32, AUR, n=7, m=5, luciu=1)
        n = 9 if aproape() else 5; [m.placa((-4 + 8 * (k + .5) / n, 5.15 - .8 * (1 - ((k + .5) / n * 2 - 1) ** 2), 10), [(-.32, .3), (.32, .3), (0, -.4)], .04, ("#FF6A8A", "#FFC93A", "#5CB8FF", "#8F6CF0")[k % 4], lumina=.3) for k in range(n)]
    return m


def jos0():
    m = M(""); simetric(lambda s, q: (m.cil((s * .82, .45, .35), .1, .9, "#FFFFFF", n=7), m.sfera((s * .82, .98, .35), .15, AUR, n=7, m=5, luciu=1))); dungi_sus(m, .55, .28, 1.5, .24); norisor(m, (0, .05, .4), .5, 4, 2); return m
def inalt0():
    """Tăbliță purtată de două baloane."""
    m = M(""); placuta(m, 1.72, .4); m.cutie((0, 2.22, .4), (1.9, .1, .2), AUR, r=.02, luciu=1); m.cutie((0, 1.22, .4), (1.9, .08, .2), AUR, r=.02, luciu=1); simetric(lambda s, q: (m.sfera((s * .55, 3.0, .4), (.42, .5, .42), ("#FF6A8A", "#8F6CF0")[s > 0], n=9, m=6, luciu=.9), m.cil((s * .55, 2.4, .4), .02, .4, "#FFFFFF", n=3))); return m
def fulger():
    """Nor de furtună supărat."""
    m = M("")
    for x, y, z, q in ((-.45, .75, .8, .6), (.45, .75, .8, .6), (0, 1.2, .85, .68), (0, .55, .7, .55)): m.sfera((x, y, z), (q, q * .85, q * .8), "#7A74B0", n=9, m=6, grad="#4A4488", luciu=.1)
    for s in (-1, 1): m.sfera((s * .3, 1.42, .28), (.15, .17, .08), "#FFFFFF", n=7, m=5, lumina=.5); m.sfera((s * .27, 1.38, .2), .07, "#1B1A2C", n=5, m=3); m.cutie((s * .3, 1.64, .22), (.34, .08, .08), "#3A3470", rot=(0, 0, s * 22), r=0)
    m.placa((0, .12, .5), [(-.1, .5), (.2, .5), (.06, .2), (.22, .2), (-.12, -.12), (0, .12), (-.16, .12)], .1, "#FFE14A", lumina=1); semn_x(m, .82, .06, .38); return m
def coloane_x():
    m = M(""); [(m.cil((x, .95, .7), .3, 1.6, "#F4ECFF", n=9, grad="#B8A0D8"), m.cutie((x, .1, .7), (.74, .2, .8), AUR, r=.02, luciu=.8), m.cutie((x, 1.82, .7), (.76, .2, .8), AUR, r=.02, luciu=.8)) for x in (-.55, .55)]; m.cutie((0, 1.02, .7), (.6, 1.4, .3), "#D8C4F0", r=0); m.cutie((0, 2.02, .7), (1.9, .22, 1.0), "#F4ECFF", r=.03); semn_x(m, 1.0, .3, .42); return m
def vant():
    """Curent de aer: săgeți albe spre +x (oglindit pentru stânga), 5 m."""
    m = M("")
    for k in range(4):
        z = .6 + 1.25 * k
        for x in (-2.1, 0, 2.1): m.placa((x, .06, z), [(-.7, -.09), (.2, -.09), (.2, -.3), (.8, 0), (.2, .3), (.2, .09), (-.7, .09)], .02, "#7AE4FF" if (k + int(x)) % 2 else "#FFFFFF", rot=(90, 0, 0), lumina=.9)
    for y, z, l in ((.9, .9, 1.6), (1.7, 2.3, 2.2), (1.2, 3.8, 1.8)): m.tub([(-3.0, y, z), (-1, y + .22, z), (.6, y - .05, z), (l, y + .2, z), (l + .55, y + .55, z), (l + .2, y + .85, z), (l - .1, y + .6, z)], [.01, .045, .055, .06, .055, .045, .01], "#E8FBFF", n=4, lumina=.9)
    return m
def platforma():
    m = M(""); m.cutie((0, 1.5, 4), (1.9, .4, 7.98), "#F4ECFF", r=0, grad="#C9A6E0", sub=(1, 1, 3)); [m.cutie((s * .93, 1.66, 4), (.1, .12, 7.98), AUR, r=0, luciu=1) for s in (-1, 1)]; [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), "#A98CF0", r=0) for i in range(4)]
    for k in range(5 if aproape() else 3): z = (.9 + 1.55 * k) if aproape() else 1.3 + 2.7 * k; m.sfera((-.4 + .8 * (k % 2), .8, z), (.85, .72, 1.0), "#FFFFFF", n=8, m=5, grad="#D0B8F0", luciu=.05)
    return m
def groapa():
    m = M(""); m.panou((0, .01, .5), 2.0, 1.0, "#8FC4FF", "y", lumina=.4); m.panou((0, .014, .3), 1.3, .22, "#FFFFFF", "y", lumina=.6); m.panou((.3, .015, .52), 1.2, .2, "#E4F2FF", "y", lumina=.6); m.panou((0, .016, .9), 2.0, .2, "#A98CC8", "y"); m.panou((0, .018, .985), 2.0, .03, AUR, "y"); m.panou((0, .018, .015), 2.0, .03, AUR, "y"); return m


def sef():
    """Corabia norilor. Oase: 1 elicea, 2 pânzele, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 1.9, -2.7), (0, 2.6, .4), (0, 1.0, -.3), (0, 2.9, -1.4))); L = "#A8623A"
    m.strung((0, 1.7, 0), [(.7, -2.4), (1.15, -1.5), (1.25, 0), (1.0, 1.4), (.05, 3.0)], L, n=11, rot=(90, 0, 0), scara=(1, 1, .85), luciu=.5, grad="#5A2C2A"); m.cutie((0, 2.45, -.2), (2.3, .2, 4.0), "#D8A060", r=.03); m.cutie((0, 2.75, -1.7), (2.2, .9, 1.4), L, r=.08); [m.cutie((s * 1.12, 2.85, .3), (.1, .5, 3.0), AUR, r=0, luciu=1) for s in (-1, 1)]; [m.cil((s * .55, 2.75, -2.42), .24, .08, "#FFF0A8", n=9, rot=(90, 0, 0), lumina=.9) for s in (-1, 1)]
    m.cil((0, 4.4, .4), .1, 4.0, "#8A5A3A", n=6); m.placa((0, 4.4, .3), [(-1.7, -1.1), (1.7, -1.1), (1.35, 1.2), (-1.35, 1.2)], .1, "#7A4FD0", os=2, lumina=.0); m.placa((0, 4.45, .22), [(-.5, .1), (0, -.5), (.5, .1), (.25, .5), (0, .25), (-.25, .5)], .06, AUR, os=2, luciu=1); m.placa((0, 6.6, .4), [(0, 0), (.9, -.2), (0, -.5)], .05, "#E8343A", os=2)
    m.cil((0, 1.9, -2.55), .16, .4, AUR, n=7, rot=(90, 0, 0), os=1, luciu=1); [m.sfera((.62 * math.cos(a), 1.9 + .62 * math.sin(a), -2.75), (.55, .17, .05), "#FFE9F4", n=8, m=4, rot=(0, 0, math.degrees(a)), os=1) for a in (0, 1.571, 3.142, 4.712)]
    simetric(lambda s, q: (norisor(m, (s * 1.2, .7, .9), .8, 3, 3), norisor(m, (s * 1.2, .7, -1.2), .8, 3, 6), m.placa((s * 1.1, 2.2, 0), [(0, -.8), (s * 1.9, -1.3), (s * 2.3, -.3), (s * 1.2, .3), (0, .7)], .08, "#FFE9F4", rot=(78, 0, 0), os=2)))
    m.cutie((0, 1.02, -.3), (.95, .16, .95), "#5A2C2A", r=.03, os=3); m.sfera((0, .8, -.3), .3, ROSU, n=9, os=3); pilot(m, (0, 3.6, -1.6)); return m


def cer():
    def s(m):
        r = random.Random(4)
        for i in range(12): a = math.radians(-54 + i * 9.8); d = 172; [m.sfera(((d * math.sin(a)) + r.uniform(-8, 8), -6 + r.uniform(-3, 5), d * math.cos(a)), (r.uniform(12, 18), r.uniform(9, 17), 8), ("#FFF6FB", "#FFE9F6")[(i + k) % 2], n=9, m=5) for k in range(2)]
    return comune.cer("#6F8CFF", "#FFB8E0", "#FFE1EE", siluete=s, nori=[(-25, 27, 9), (12, 36, 11), (33, 22, 8)], soare=("#FFFBE0", 6, 21, 9))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", fulger), ("plin_2", coloane_x), ("vant_0", vant), ("groapa", groapa), ("rampa", rampa("#A98CF0", "#E4D4FF", "#FFC928")), ("platforma", platforma)]
