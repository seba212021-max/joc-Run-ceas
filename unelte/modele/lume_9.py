"""Lumea 10 – Stația spațială: pistă pe Lună, printre cratere și module, apoi tunelul inelar. Gravitație mică și porți laser cu ritm."""
from drumuri import *
from cladiri_2 import robot

MET, ACC, EN, ALBS = "#8FA0C8", "#FF7A3D", "#4FE8FF", "#E8ECFA"


def modul(i=0):
    m = M(""); m.cil((0, 1.3, 0), 1.5, 2.2, ALBS, n=12, luciu=.8, grad="#A8B4D8"); m.sfera((0, 2.4, 0), 1.45, ("#5C8AF0", "#FF8A5C", "#8F6CF0")[i % 3], n=11, m=5, taie=0, luciu=1); m.tor((0, 2.38, 0), 1.5, .1, ACC, n=11, m=3, luciu=.8); m.cil((0, .15, 0), 1.75, .3, MET, n=12, luciu=.7); m.cutie((1.42, 1.05, 0), (.3, 1.5, .9), MET, r=.05, luciu=.8); m.cutie((1.55, 1.05, 0), (.12, 1.25, .65), EN, r=0, lumina=.7)
    for a in (-1.0, 1.0, -1.57, 2.2): m.sfera((1.48 * math.cos(a), 1.6, 1.48 * math.sin(a)), .2, "#FFF0A8", n=6, m=4, lumina=.9)
    m.cil((0, 4.3, 0), .03, 1.0, MET, n=4); m.sfera((0, 4.85, 0), .11, "#FF5C5C", n=5, m=3, lumina=1); return m


def panouri(k=2):
    m = M(""); m.cil((0, 1.1, 0), .1, 2.2, MET, n=6, luciu=.8); m.cil((0, .1, 0), .4, .2, MET, n=8)
    for q in range(k): s = -1 if q % 2 else 1; m.cutie((0, 2.3, s * 1.35), (.08, 1.5, 2.3), "#2F5FD0", rot=(0, 0, 28), r=0, luciu=1); aproape() and [m.cutie((.06, 2.3, s * (.65 + .7 * j)), (.08, 1.5, .05), "#BFD4FF", rot=(0, 0, 28), r=0) for j in range(3)]
    return m


def rover():
    m = M(""); m.cutie((0, .8, 0), (1.3, .5, 2.2), ALBS, r=.1, luciu=.8); m.sfera((0, 1.15, -.4), (.55, .45, .6), EN, n=9, m=5, taie=0, lumina=.4, luciu=1); [m.cil((s * .8, .4, z), .4, .3, "#4A5478", n=9, rot=(0, 0, 90)) for s in (-1, 1) for z in (-.8, .8)]; m.cil((.3, 1.5, .8), .03, 1.0, MET, n=4); m.sfera((.3, 2.0, .8), .1, ACC, n=5, m=3, lumina=1); return m


def drum(v):
    m = M(""); r = random.Random(230 + v)
    cale(m, "#5E688E" if v < 3 else "#525C86", 5, margine="#AEBBE0", trotuar="#7A84AC" if v < 3 else "#4A547C", c2="#566084" if v < 3 else "#4A547C", linie=EN, lum=.8); simetric(lambda s, q: m.banda(sorted((s * 3.24, s * 3.4)), [0, 20], .18, lambda i, j: (EN, ACC, "#B48BFF")[v % 3], lumina=.95))
    if aproape(): [m.banda([x - .5, x + .5], [z, z + .08], .013, lambda i, j: "#8FA0C8") for x in (-2, 0, 2) for z in (3, 9, 15)]
    if v < 3:
        teren(m, "#8A92BC", "#6E76A2", inalt=lambda x, z: .5 * max(0, abs(x) - 8) / 6 * (1 + .6 * math.sin(z * .628 + 1.3 * x)), luciu=.1)
        for s in (-1, 1):
            m.adauga(modul(v + (s > 0)), (s * 9.2, .15, [5, 14, 9][v] + 2 * s), scara=(-s * 1.15, 1.15, 1.15)); m.adauga(panouri(), (s * 7.0, .1, [14, 5, 17][v] - s), scara=(-s, 1, 1))
            for x, z, q in ((6.4, 9.8, .8), (12.4, 14, 1.8)): z = (z + 4 * v + 2 * s) % 16 + 2; m.tor((s * x, .12 + .5 * max(0, x - 8) / 6, z), q, .2 * q, "#A4ACD2", n=10 if aproape() else 7, m=3, luciu=0); m.cil((s * x, .14 + .5 * max(0, x - 8) / 6, z), q * .95, .05, "#565E88", n=11, luciu=0)
            m.adauga(piatra(.55, "#7A82AA", v + 2), (s * 5.6, .1, [18, 9, 3][v])); m.cil((s * 4.5, 1.0, [2, 12, 7][v]), .06, 1.8, MET, n=5); m.sfera((s * 4.5, 1.95, [2, 12, 7][v]), .16, EN, n=6, m=4, lumina=1)
        if v == 1: m.adauga(rover(), (6.4, .1, 18), (0, 200, 0)); 
        if v == 2: m.adauga(rover(), (-6.6, .1, 4.5), (0, 30, 0)); aproape() and m.adauga(robot(), (5.4, .15, 12.5), scara=1.0)
    else:           # tunelul: inele, geamuri mari spre spațiu
        for s in (-1, 1):
            m.cutie((s * 5.4, .7, 10), (1.0, 1.4, 20), "#98A6D0", r=0, sub=(1, 1, 3), grad="#5A6690"); m.cutie((s * 4.88, 1.15, 10), (.06, .16, 20), (EN, ACC, "#B48BFF")[v - 3], r=0, lumina=1); m.cutie((s * 5.5, 5.0, 10), (.9, .5, 20), "#98A6D0", r=0)
            for k in range(3): z = 1.7 + 6.66 * k; m.cutie((s * 5.4, 3.1, z), (.7, 3.6, .7), MET, r=0, luciu=.6); m.cutie((s * 5.03, 3.1, z), (.06, 3.0, .14), EN, r=0, lumina=1)
            for k in range(2 if aproape() else 0): z = 5 + 6.66 * k; m.cutie((s * 4.86, .75, z), (.1, .5, 1.6), "#2A3050", r=0); [m.cutie((s * 4.82, .75, z - .5 + .33 * q), (.06, .24, .2), ("#FF5C5C", "#FFE14A", "#5CFF8A", EN)[q], r=0, lumina=1) for q in range(4)]
            m.cutie((s * 11, -1.2, 10), (10, .3, 20), "#5E688E", r=0); m.adauga(panouri(), (s * 9.6, .6, 6 + 3 * (v - 3) + 2 * s), scara=(-s * 1.3, 1.3, 1.3)); m.adauga(modul(v + (s > 0)), (s * 11.5, -1.0, 15 - 3 * (v - 3)), scara=(-s, 1, 1))
        for k in range(2): z = 1.7 + 13.3 * k; m.tub([(-5.5, 5.0, z), (-3.6, 6.4, z), (0, 7.0, z), (3.6, 6.4, z), (5.5, 5.0, z)], .34, MET, n=5, luciu=.7); m.tub([(-5.1, 4.9, z - .28), (-3.4, 6.0, z - .28), (0, 6.6, z - .28), (3.4, 6.0, z - .28), (5.1, 4.9, z - .28)], .09, (EN, ACC, "#B48BFF")[v - 3], n=4, lumina=1)
        if v == 4: m.cutie((0, 5.6, 8.4), (3.4, .9, .2), "#1B2244", r=.05, luciu=1); [m.cutie((-1.2 + .4 * k, 5.45 + .06 * k, 8.27), (.24, .24 + .12 * k, .05), EN, r=0, lumina=1) for k in range(4)]; m.sfera((.95, 5.6, 8.27), (.26, .26, .05), ACC, n=8, m=4, lumina=.9)
    return m


def stalp(m, x, h, c=ALBS): m.cil((x, h / 2, .35), .13, h, c, n=8, luciu=.9); m.cil((x, .08, .35), .24, .16, "#4A5478", n=8); m.sfera((x, h, .35), .15, ACC, n=7, m=4, lumina=.8)
def jos0():
    m = M(""); simetric(lambda s, q: stalp(m, s * .82, .9)); dungi_sus(m, .56, .3, 1.46, .24); m.cutie((0, .25, .35), (1.46, .1, .1), MET, r=0, luciu=.8); return m
def inalt0():
    m = M(""); simetric(lambda s, q: stalp(m, s * .95, 2.7)); m.cutie((0, 2.6, .35), (1.9, .24, .34), MET, r=.04, luciu=.8); placuta(m, 1.74, .36); m.cutie((0, 1.24, .36), (1.8, .06, .1), EN, r=0, lumina=1); return m
def container():
    m = M(""); m.cutie((0, .95, .85), (1.72, 1.9, 1.5), "#E8504A", r=.1, luciu=.8, grad="#8A1F3A"); [m.cutie((s * .8, .95, .1), (.16, 1.9, .1), "#4A5478", r=0, luciu=.8) for s in (-1, 1)]; [m.cutie((0, y, .08), (1.4, .1, .08), "#FFE14A", r=0, lumina=.4) for y in (.18, 1.72)]; semn_x(m, .95, .06, .44); return m
def meteorit():
    m = M(""); m.sfera((0, .95, .95), (.95, .98, .9), "#6A6290", n=9, m=6, neted=False, grad="#3E3860"); [m.cil((.5 * math.cos(a), 1.0 + .5 * math.sin(a), .22), .16, .06, "#4A4470", n=7, rot=(90, 0, 0)) for a in (.6, 2.4, 5.2)]; [m.strung((x, 1.6, .8), [(.14, 0), (.1, .3), (.005, .6)], EN, n=5, neted=False, rot=(0, 0, -x * 50), lumina=.7) for x in (-.5, .1, .55)]; semn_x(m, .9, -.02, .42); return m
def naveta():
    """Vine din față: navetă de marfă, 4,2 m."""
    m = M(""); m.cutie((0, 1.05, 2.4), (1.6, 1.2, 3.4), ALBS, r=.2, seg=2, luciu=.9, grad="#98A6D0"); m.strung((0, 1.05, .85), [(.78, 0), (.6, .35), (.2, .6)], ACC, n=11, rot=(-90, 0, 0), luciu=.9); m.sfera((0, 1.55, 1.5), (.6, .5, .8), "#2A3A78", n=10, m=6, luciu=1); simetric(lambda s, q: (m.cil((s * .82, .55, 2.6), .28, 2.6, MET, n=8, rot=(90, 0, 0), luciu=.8), m.sfera((s * .82, .55, 1.28), .2, EN, n=7, m=4, lumina=1), m.placa((s * .7, 1.7, 3.6), [(-.6, 0), (.3, 0), (.5, .7), (.1, .7)], .1, ACC, rot=(0, 90, 0)))); semn_x(m, 1.05, .24, .42); return m
def laser_jos():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .86, .45, .3), (.22, .9, .4), "#4A5478", r=.04, luciu=.8), m.sfera((s * .86, .95, .3), .11, GALBEN, n=6, m=4, lumina=1))); [m.cutie((0, y, .3), (1.6, .09, .09), GALBEN, r=0, lumina=1) for y in (.2, .45, .7)]; return m
def laser_sus():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .9, 1.45, .3), (.18, 2.9, .4), "#4A5478", r=.04, luciu=.8), m.sfera((s * .9, 2.95, .3), .11, ALBASTRU, n=6, m=4, lumina=1))); [m.cutie((0, y, .3), (1.7, .09, .09), "#5CC8FF", r=0, lumina=1) for y in (1.3, 1.62, 1.94, 2.26, 2.58)]; m.cutie((0, 1.94, .24), (1.0, .56, .06), ALBASTRU, r=0, lumina=.15); semn_jos(m, 1.94, .17, .5); return m
def laser_plin():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .9, 1.1, .3), (.18, 2.2, .4), "#4A5478", r=.04, luciu=.8), m.sfera((s * .9, 2.25, .3), .12, ROSU, n=6, m=4, lumina=1))); [m.cutie((0, .25 + .32 * k, .3), (1.7, .1, .1), "#FF4F5E", r=0, lumina=1) for k in range(6)]; semn_x(m, 1.05, .18, .42); return m
def platforma():
    m = M(""); m.cutie((0, 1.0, 4), (1.86, 1.3, 7.9), ALBS, r=.1, luciu=.9, grad="#7A88B8", sub=(1, 1, 3)); m.cutie((0, 1.66, 4), (1.94, .1, 7.98), "#5E688E", r=0); [m.cutie((s * .95, 1.66, 4), (.06, .12, 7.98), EN, r=0, lumina=1) for s in (-1, 1)]; [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), ACC, r=0, lumina=.5) for i in range(4)]; [m.sfera((s * .93, 1.05, 1.2 + 1.9 * k), (.06, .26, .26), "#FFF0A8", n=7, m=4, lumina=.8) for s in (-1, 1) for k in range(4)]; m.cutie((0, .2, 4), (1.4, .16, 7.2), EN, r=0, lumina=1); return m


def sef():
    """Farfuria zburătoare. Oase: 1 reactorul, 2 brațele, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.0, -2.3), (0, 2.2, 0), (0, 1.0, -.2), (0, 3.0, -.2)))
    m.strung((0, 2.1, 0), [(.8, -.75), (2.0, -.35), (2.6, 0), (2.1, .32), (1.2, .55)], "#A8B4DC", n=18, luciu=1, grad="#5A5C9A"); m.tor((0, 2.1, 0), 2.6, .12, ACC, n=20, m=4, luciu=1); [m.sfera((2.25 * math.cos(a), 1.78, 2.25 * math.sin(a)), .17, ("#5CFF8A", "#FFE14A", "#FF5CC8")[k % 3], n=6, m=4, lumina=1) for k, a in enumerate([math.pi / 6 * q for q in range(12)])]
    m.tor((0, 2.65, 0), 1.2, .12, MET, n=16, m=5, luciu=1); m.tub([(-1.15, 2.7, 0), (-.85, 3.7, 0), (0, 4.1, 0), (.85, 3.7, 0), (1.15, 2.7, 0)], .07, EN, n=5, lumina=.8); m.tub([(0, 2.7, 1.15), (0, 3.7, .85), (0, 4.1, 0)], .07, EN, n=5, lumina=.8); m.sfera((0, 4.15, 0), .16, ROSU, n=7, m=5, lumina=1)
    m.cil((0, 2.0, -2.2), .62, .3, "#4A5478", n=12, rot=(90, 0, 0), luciu=1); m.cil((0, 2.0, -2.38), .46, .08, EN, n=11, rot=(90, 0, 0), os=1, lumina=1); [m.cutie((0, 2.0, -2.45), (1.0, .13, .06), "#FFFFFF", rot=(0, 0, a), r=0, os=1, lumina=.9) for a in (0, 60, 120)]
    simetric(lambda s, q: (m.tub([(s * 2.2, 2.0, -.4), (s * 3.0, 1.7, -.8), (s * 3.1, 1.0, -1.1)], [.15, .13, .11], MET, n=6, os=2, luciu=1), m.tor((s * 3.1, .75, -1.15), .24, .08, ACC, n=9, m=4, rot=(90, 0, -90), arc=270, os=2, luciu=1)))
    m.cil((0, 1.1, -.2), .6, .18, "#4A5478", n=10, os=3); m.strung((0, .3, -.2), [(.75, -.4), (.42, .7)], "#8FF6FF", n=10, os=3, lumina=.8, capace=False); pilot(m, (0, 3.05, -.2)); return m


def cer():
    def s(m):
        siluete_munti(["#3A3A78", "#44468A", "#32326A"], (10, 20), 15, 13)(m); a = math.radians(-16); d = 186; h = math.radians(26); p = (d * math.sin(a) * math.cos(h), d * math.sin(h), d * math.cos(a) * math.cos(h))
        def pam(q, n): return hexa("#FFFFFF") if abs(n.y) > .86 else hexa("#4FC86A") if math.sin(5 * n.x + 2) * math.cos(4 * n.y + n.x * 3) > .25 else hexa("#3F8CF0")
        m.sfera(p, 21, "#3F8CF0", n=22, m=14, grad=pam); a = math.radians(24); h = math.radians(37); p = (d * math.sin(a) * math.cos(h), d * math.sin(h), d * math.cos(a) * math.cos(h)); m.sfera(p, 9, "#FFB870", n=14, m=9); m.tor(p, 14, 1.3, "#FFE0B0", n=22, m=4, rot=(62, 18, 0), scara=(1, 1, 1))
    return comune.cer("#0B0A2A", "#1E1A58", "#1E1B4B", siluete=s, stele=90)


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", container), ("plin_2", meteorit), ("plin_1", naveta), ("jos_1", laser_jos), ("inalt_1", laser_sus), ("plin_1r", laser_plin), ("rampa", rampa("#5E688E", "#A8B4DC", "#FF7A3D")), ("platforma", platforma)]
