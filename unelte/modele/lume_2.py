"""Lumea 3 – Insula: promenadă pe plajă, apoi pod de lemn peste mare. Valuri și scânduri lipsă."""
from drumuri import *

NISIP, LEMN = "#FFE0A0", "#C98B4F"


def umbrela(c="#FF5C7A"):
    m = M(""); m.cil((0, 1.3, 0), .05, 2.6, "#FFFFFF", n=5, rot=(0, 0, 6)); n = 8
    m.strung((-.12, 2.35, 0), [(1.35, 0), (.8, .42), (.02, .62)], c, n=n, neted=False, rot=(0, 0, 6), capace=False, grad=lambda p, q: hexa("#FFFFFF") if int((math.atan2(q.z, q.x) / (2 * math.pi) * n) % n) % 2 else hexa(c)); m.strung((-.12, 2.35, 0), [(.02, .5), (1.33, -.03)], "#D8B890", n=n, capace=False, rot=(0, 0, 6)) if aproape() else None
    m.cutie((.9, .22, .3), (.7, .12, 1.7), "#FFFFFF", r=.03); m.cutie((.9, .3, .3), (.5, .06, 1.6), c, r=0); return m


def coliba(c="#F2A65A", i=0):
    """Bungalou de paie, cu fața spre +x."""
    m = M(""); m.cutie((0, .5, 0), (4.6, .22, 5.2), LEMN, r=0); [m.cil((x, .1, z), .13, .9, "#8A5A33", n=5) for x in (-1.8, 2) for z in (-2.2, 2.2)]; m.cutie((-.3, 1.75, 0), (3.6, 2.3, 4.2), c, r=.05, grad=intuneca(hexa(c), .8)); m.strung((-.2, 2.85, 0), [(3.4, -.1), (1.9, .95), (.05, 2.3)], "#D9A84E", n=8, neted=False, grad="#9A6A2A", scara=(.95, 1, 1.05), rot=(0, 22.5, 0))
    m.panou((1.53, 1.55, -.6), 1.0, 1.85, "#2F9AA8", luciu=.5); fereastra(m, (1.5, 1.85, 1.1), 1.0, .95); fereastra(m, (-.3, 1.85, -2.12), 1.2, .95, spre="-z"); m.cutie((2.75, .3, -.6), (.9, .16, 1.2), LEMN, rot=(0, 0, -14), r=0); [m.sfera((2.1, 2.72, -1.8 + .6 * k), .1, ("#FF5C7A", "#FFE14A", "#5CD6FF")[k % 3], n=5, m=3, lumina=.6) for k in range(7 if aproape() else 0)]; return m


def barca(c="#FF5C5C", vela="#FFFFFF"):
    m = M(""); m.strung((0, 0, 0), [(.1, -1.9), (.62, -1.2), (.78, 0), (.6, 1.1), (.05, 2.1)], c, n=9, rot=(90, 0, 0), scara=(1, 1, .75), luciu=.6); m.cutie((0, .42, -.2), (1.2, .1, 2.6), "#FFF3DF", r=0); m.cil((0, 2.0, .3), .06, 3.4, "#C98B4F", n=5); m.placa((0, .75, .2), [(-.1, 0), (-1.9, 0), (-.1, 2.8)], .05, vela, rot=(0, 90, 0)); m.placa((0, .75, .45), [(.05, 0), (1.3, 0), (.05, 2.3)], .05, "#FFC94A", rot=(0, 90, 0)); return m


def delfin():
    m = M(""); m.tub([(0, -.5, -1.0), (0, .35, -.5), (0, .55, .1), (0, .25, .7), (0, -.2, 1.05)], [.06, .26, .32, .24, .08], "#5C9AD8", n=8, grad=lambda p, n: hexa("#DCEEFF") if n.y < -.4 else hexa("#5C9AD8"), luciu=.9); m.placa((0, .8, .0), [(-.25, 0), (.25, 0), (-.2, .35)], .06, "#4A86C4", rot=(0, 90, 0)); return m


def drum(v):
    m = M(""); r = random.Random(90 + v)
    cale(m, "#E0AE74", 10, margine="#FFF3DF", trotuar=NISIP if v < 3 else None, c2="#D49E62", borduri=.1 if v < 3 else .2)
    if aproape(): [m.banda([-3.2, 3.2], [z, z + .05], .012, lambda i, j: "#A87444") for z in [1.0 * k for k in range(20)]]
    [m.banda([s - .05, s + .05], [0, 20], .02, lambda i, j: "#FFF3DF") for s in (-1, 1)]
    if v < 3:
        teren(m, NISIP, "#F2CC84", departe=17, inalt=lambda x, z: -.09 * max(0, x - 8) * 1.2 if x > 0 else .25 * max(0, -x - 9) / 8)
        apa(m, "#2FC4E8", "#8AF0F4", 9.6 + .4 * v, 17, -.12, (1,)); m.banda([9.3 + .4 * v, 9.8 + .4 * v], [0, 5, 10, 15, 20], -.06, lambda i, j: "#FFFFFF", lumina=.3)
        m.adauga(coliba(("#FFD9A0", "#9ADBE8", "#FFB3C8")[v]), (-10.4, .2, [6, 14, 9][v])); m.adauga(palmier(5.4, sam=v), (-6.4, .1, [13.5, 5, 16.5][v])); m.adauga(palmier(6.2, sam=v + 4), (6.4, .1, [4, 15, 9.5][v])); m.adauga(palmier(4.6, sam=v + 2), (-13.6, .2, [16, 6, 18][v]))
        m.adauga(umbrela(("#FF5C7A", "#FFB02E", "#3FB5E8")[v]), (6.9, .0, [11, 5.5, 16][v])); m.adauga(barca(("#FF5C5C", "#3F7FD8", "#FFB02E")[v]), (13.8, -.1, [15, 11, 4][v]), (0, 20 * v - 20, 0))
        if aproape():
            m.adauga(piatra(.6, "#C9B8A8", v), (6.0, 0, [17, 2, 2.4][v])); [m.sfera((-5.6 - .3 * k, .28, [9, 9.6, 3][v] + .5 * k), .16, ("#FF8A5C", "#FFFFFF")[k % 2], n=6, m=4, luciu=.5) for k in range(3)]; m.adauga(tufa("#4FBF5A", .6, "#FF5C8A", v), (-5.9, .1, [2, 18, 5.5][v]))
            z = [3, 10, 13][v]; m.adauga(gard(4, .8, "#FFFFFF", 5), (-5.3, .1, z)); m.tor((5.5, .45, [8, 9, 6][v]), .3, .1, "#FF5C5C", n=10, m=5, rot=(70, 0, 0))
    else:           # podul peste mare
        apa(m, "#1FA8DC", "#5CDCF0", 3.6, 18, -1.5); simetric(lambda s, q: m.cutie((s * 3.3, -.45, 10), (.35, .9, 20), "#A06A3A", r=0))
        for s in (-1, 1):
            for k in range(4): z = 2.5 + 5 * k; m.cil((s * 3.5, .3, z), .17, 3.4, "#8A5A33", n=6); m.sfera((s * 3.5, 2.05, z), .2, "#FFFFFF" if k % 2 else "#FF5C5C", n=6, m=4)
            if aproape(): [m.tub([(s * 3.5, y, z), (s * 3.5, y - .28, z + 2.5), (s * 3.5, y, z + 5)], .045, "#FFF3DF", n=4) for y in (1.65, 1.0) for z in (-2.5, 2.5, 7.5, 12.5)]
            else: m.cutie((s * 3.5, 1.3, 10), (.06, .08, 20), "#FFF3DF", r=0)
        [m.adauga(piatra(r.uniform(1.0, 1.9), "#B8A494", k + v), (s * r.uniform(7, 13), -1.6, r.uniform(2, 18))) for k in range(2) for s in (-1, 1)]
        if v == 3: m.adauga(barca(), (8.4, -1.3, 13), (0, 200, 0), 1.2); m.adauga(delfin(), (-6.6, -1.1, 6)); m.adauga(delfin(), (-7.9, -1.3, 8.4))
        if v == 4: m.sfera((-11, -1.7, 12), (4.6, 1.4, 4.2), NISIP, n=11, m=4, taie=0); m.adauga(palmier(5.6, sam=3), (-11.4, -.5, 12)); m.adauga(palmier(4.4, sam=8), (-9.8, -.6, 10.6)); m.adauga(barca("#3F7FD8"), (9.8, -1.3, 5), (0, 150, 0), 1.1)
        if v == 5: m.adauga(coliba("#FFD9A0"), (-9.6, -1.1, 8)); m.adauga(coliba("#9ADBE8"), (9.6, -1.1, 14), scara=(-1, 1, 1)); m.adauga(delfin(), (7, -1.1, 4)); m.cutie((-5.4, -.6, 8), (3.8, .16, 1.4), LEMN, r=0)
    return m


def jos0():
    m = M(""); simetric(lambda s, q: (m.cil((s * .8, .45, .35), .1, .9, "#8A5A33", n=6), m.tor((s * .8, .62, .35), .16, .05, "#FFF3DF", n=8, m=4))); dungi_sus(m, .5, .28, 1.6, .24); m.cil((0, .2, .35), .08, 1.6, "#C98B4F", n=6, rot=(0, 0, 90)); return m
def inalt0():
    """Plăci de surf atârnate pe o bară."""
    m = M(""); comune.stalpi(m, "#C98B4F", 2.8); m.cil((0, 2.6, .4), .08, 2.1, "#8A5A33", n=6, rot=(0, 0, 90)); placuta(m, 1.75, .36); [m.tub([(s * .6, 2.6, .4), (s * .6, 2.15, .4)], .03, "#FFF3DF", n=4) for s in (-1, 1)]; m.sfera((0, 2.42, .46), (.9, .14, .06), "#FFE14A", n=10, m=4, luciu=.8); return m
def butoaie():
    m = M("")
    for x, y, z in ((-.42, 0, .5), (.42, 0, .5), (0, .86, .5), (-.42, 0, 1.2), (.42, 0, 1.2)): m.adauga(butoi("#D8504A" if y else "#C97B3E"), (x, y, z), scara=1.05)
    semn_x(m, .95, .05, .36); return m
def stanca():
    m = M(""); m.adauga(piatra(1.0, "#A89484", 3, 1.0), (0, 0, .85)); m.adauga(piatra(.62, "#C0AC9A", 5, 1.1), (.18, .85, .85)); m.sfera((-.42, 1.32, .55), (.24, .17, .2), "#FF5A3C", n=8, m=5, luciu=.7)
    for s in (-1, 1): m.sfera((-.42 + s * .32, 1.42, .45), (.13, .11, .1), "#FF5A3C", n=6, m=4, luciu=.7); m.sfera((-.42 + s * .09, 1.52, .46), .055, "#FFFFFF", n=5, m=3)
    semn_x(m, .72, .0, .38); return m
def val():
    """Val de 6 m care vine din lateral; creasta e spre mijlocul drumului (+x)."""
    m = M(""); k = 7 if aproape() else 4
    for i in range(k):
        z = 6 * (i + .5) / k; h = 1.75 + .25 * math.sin(i * 2.2); g = 6 / k * .62
        m.sfera((-.25, h * .38, z), (.85, h * .62, g * 1.25), "#2AAEEC", n=9, m=5, luciu=1, grad="#1580D0"); m.sfera((.32, h * .84, z), (.5, .3, g * 1.1), "#FFFFFF", n=7, m=4, lumina=.35); m.sfera((.62, .22, z + .3), (.42, .24, g * .8), "#E8FBFF", n=6, m=3, lumina=.3)
    semn_x(m, 1.0, -.12, .36); return m
def platforma():
    """Ponton pe butoaie."""
    m = M(""); m.cutie((0, 1.6, 4), (1.94, .2, 7.98), LEMN, r=0, sub=(1, 1, 8), grad=lambda p, n: hexa(("#D49E62", "#C08648")[int(p.z * 1.01) % 2]) if n.y > .5 else hexa("#8A5A33")); [m.cutie((s * .92, 1.72, 4), (.1, .1, 7.98), "#FFF3DF", r=0) for s in (-1, 1)]; [m.cil((0, .78, z), .74, 1.8, c, n=9, rot=(0, 0, 90), grad="#1F5F9A") for z, c in ((1.0, "#3F9AD8"), (3.0, "#FFB02E"), (5.0, "#3F9AD8"), (7.0, "#FF6A5C"))]; [m.cutie((0, 1.715, 1 + 2 * i), (1.2, .02, .35), "#FFE14A", r=0) for i in range(4)]; return m
def groapa():
    """Scânduri lipsă: apa se vede dedesubt (unitate de 1 m)."""
    m = M(""); m.panou((0, .01, .5), 2.0, 1.0, "#0F6FA8", "y", luciu=.8); m.panou((0, .02, .8), 2.0, .4, "#0A4F80", "y"); m.panou((0, .025, .32), 1.4, .05, "#7DE8F4", "y", lumina=.5); m.panou((.4, .025, .5), .8, .04, "#7DE8F4", "y", lumina=.5); m.panou((0, .03, .975), 2.0, .05, "#6A4224", "y")
    for x, l in ((-.8, .12), (-.25, .07), (.3, .13), (.8, .08)): m.panou((x, .03, l / 2), .36, l, "#B07A44", "y"); m.panou((-x, .03, .95 - l / 3), .3, l * .7, "#B07A44", "y")
    return m


def sef():
    """Submarinul-rechin. Oase: 1 elicea, 2 cârma, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.3, -3.2), (0, 2.3, -2.5), (0, .9, -.6), (0, 3.1, -.6))); C, D = "#3F6FD8", "#FFC928"
    m.strung((0, 2.3, 0), [(.3, -3.0), (1.0, -2.2), (1.45, -.9), (1.5, .6), (1.1, 2.0), (.1, 3.1)], C, n=15, rot=(90, 0, 0), luciu=1, grad=lambda p, n: hexa("#F2F6FF") if p.y < 1.75 else hexa(C)); m.tor((0, 2.3, -.8), 1.46, .08, D, n=16, m=4, rot=(90, 0, 0), luciu=1)
    m.cil((0, 3.75, .3), .75, .9, C, n=12, luciu=.9); m.tor((0, 4.2, .3), .75, .08, D, n=12, m=4, luciu=1); m.tub([(.25, 4.1, .4), (.25, 5.1, .4), (.25, 5.15, -.0)], .09, D, n=6, luciu=1); simetric(lambda s, q: (m.cil((s * 1.42, 2.5, .3), .36, .16, D, n=12, rot=(0, 0, 90), luciu=1), m.cil((s * 1.5, 2.5, .3), .26, .1, "#9AF0FF", n=10, rot=(0, 0, 90), lumina=.7), m.placa((s * 1.8, 1.8, .2), [(-.6, 0), (.6, 0), (-.5, .9)], .12, "#2F56B0", rot=(90, 90, 0), luciu=.7)))
    for a in range(4): c, s = math.cos(a * math.pi / 2), math.sin(a * math.pi / 2); m.cutie((c * .85, 2.3 + s * .85, -2.45), (1.1 if a % 2 == 0 else .12, .12 if a % 2 == 0 else 1.1, .8), "#FF5C5C", r=.04, os=2, luciu=.7)
    m.cil((0, 2.3, -3.1), .17, .4, D, n=8, rot=(90, 0, 0), os=1, luciu=1); [m.cutie((0, 2.3, -3.25), (1.7, .3, .07), "#FFE9A8", rot=(0, 0, a), r=.03, os=1, luciu=1) for a in (0, 60, 120)]
    m.cutie((0, .85, -.6), (.9, .16, .9), "#1F3A78", r=.03, os=3); m.sfera((0, .66, -.6), .3, ROSU, n=9, os=3, luciu=1); pilot(m, (0, 4.1, -.25)); return m


def cer():
    def s(m): siluete_dealuri(["#7FD8B8", "#9AE4C8"], (8, 17), (14, 22), 7, 5)(m)
    return comune.cer("#1FA0FF", "#6FD8FF", "#C8FBFF", siluete=s, nori=[(-30, 21, 8), (10, 30, 11), (31, 17, 8), (-12, 41, 8)], soare=("#FFF9D0", -22, 40, 12))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", butoaie), ("plin_2", stanca), ("plin_4", val), ("groapa", groapa), ("rampa", rampa("#A06A3A", "#E0AE74", "#FF5C5C")), ("platforma", platforma)]
