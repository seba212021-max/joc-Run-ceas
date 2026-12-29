"""Lumea 6 – Arctica: sat de iglu-uri printre brazi ninși, apoi peștera de gheață. Porțiuni de gheață pe care aluneci mai mult."""
from drumuri import *
from cladiri_2 import pinguin

ZAP, GHT = "#EAF4FF", "#8FD8FF"


def iglu():
    m = M(""); m.sfera((0, 0, 0), 2.2, "#E2F0FF", n=12, m=6, taie=0, grad="#A8C8F0", luciu=.4); m.cil((2.0, .72, 0), .85, 1.3, "#D4E8FF", n=10, rot=(0, 0, 90), luciu=.4); m.cil((2.6, .68, 0), .6, .2, "#2F4A7A", n=9, rot=(0, 0, 90)); m.cil((2.68, .6, 0), .4, .1, "#FFD98A", n=8, rot=(0, 0, 90), lumina=.8)
    if aproape(): [m.tor((0, y, 0), math.sqrt(4.84 - y * y) + .01, .035, "#A8C8F0", n=12, m=3) for y in (.7, 1.35)]
    return m


def cristal(h=2.2, c=GHT, sam=0):
    m = M(""); r = random.Random(sam)
    for k in range(4 if aproape() else 2): a = r.uniform(0, 6.3); hh = h * (1 if k == 0 else r.uniform(.4, .7)); m.strung((0 if k == 0 else .35 * h * .5 * math.cos(a), 0, 0 if k == 0 else .35 * h * .5 * math.sin(a)), [(hh * .13, 0), (hh * .18, hh * .6), (.01, hh)], c, n=5, neted=False, rot=(0 if k == 0 else 22 * math.sin(a), 0, 0 if k == 0 else -22 * math.cos(a)), luciu=1, lumina=.3)
    return m


def om_zapada(f="#E8343A"):
    m = M(""); m.sfera((0, .55, 0), .62, "#FFFFFF", n=10, m=6, grad="#B8D0F0"); m.sfera((0, 1.35, 0), .44, "#FFFFFF", n=9, m=6); m.tor((0, 1.05, 0), .34, .1, f, n=10, m=5); m.strung((0, 1.35, -.42), [(.07, 0), (.01, .4)], "#FF8A2E", n=5, rot=(-90, 0, 0)); [m.sfera((s * .15, 1.48, -.4), .05, "#2B2A38", n=4, m=3) for s in (-1, 1)]; m.cil((0, 1.78, 0), .4, .06, "#2B2A38", n=9); m.cil((0, 1.98, 0), .26, .4, "#2B2A38", n=9); m.cil((0, 1.85, 0), .27, .1, f, n=9); return m


def drum(v):
    m = M(""); r = random.Random(150 + v)
    cale(m, "#C4DAF2" if v < 3 else "#8FC4EC", 5, margine="#FFFFFF", trotuar="#DCEBFA" if v < 3 else "#A8D0F0", c2="#B4CEEC" if v < 3 else "#7FB8E6", linie="#FFFFFF" if v < 3 else "#D8F4FF")
    if v < 3:
        teren(m, "#E4F0FC", "#BCD6F2", inalt=lambda x, z: .8 * max(0, abs(x) - 7.5) / 6 * (1 + .4 * math.sin(z * .628 + x)), luciu=.3)
        for s in (-1, 1):
            c = [("i", "b"), ("b", "i"), ("b", "b")][v][s > 0]
            if c == "i": m.adauga(iglu(), (s * 10.0, .15, 9.5 + 2 * s), scara=(-s, 1, 1))
            for k in range(3): z = 3 + 6.6 * k + r.uniform(-1, 1); (c == "b" or k != 1) and m.adauga(brad(["#2F8A78", "#2A7A82", "#3A9A70"][k], r.uniform(5, 7), 1.7, zapada="#FFFFFF"), (s * r.uniform(8, 9.6), .2, z))
            m.adauga(brad("#2F8A78", 8, 2.1, zapada="#FFFFFF"), (s * 14, 1, 7 + 4 * s)); m.adauga(felinar("#3C5A8A", 3.6, "#FFE27A"), (s * 4.5, .15, [3, 14, 8.5][v]))
            aproape() and m.sfera((s * 5.6, .1, [15, 7, 2][v]), (1.0, .55, 1.3), "#FFFFFF", n=8, m=4, taie=0)
        if v == 0: m.adauga(om_zapada(), (5.8, .15, 6), (0, 30, 0))
        if v == 1: [m.adauga(pinguin(c), (-5.8 - .4 * (k % 2), .15, 5 + .9 * k), (0, 60 - 20 * k, 0)) for k, c in enumerate(("#FF4F5E", "#FFC928", "#5CD66A")[:3 if aproape() else 1])]
        if v == 2: m.adauga(om_zapada("#3FA85A"), (-5.9, .15, 13), (0, -30, 0)); m.cutie((5.7, .5, 5), (.6, .1, 2.0), "#D8343A", r=.02); [m.cutie((5.7 + q, .2, 5), (.06, .3, 1.8), "#FFC928", r=0) for q in (-.25, .25)]; m.adauga(lada(.5, "#5C9AE8"), (5.7, .55, 5.3))
    else:           # peștera de gheață: pereți înclinați, turțuri, cristale care luminează
        for s in (-1, 1):
            m.grila(*sorted((s * 4.9, s * 12.5)), 0, 20, 4 if aproape() else 2, 6 if aproape() else 3, lambda p, n: amesteca(hexa("#5FA8E4"), hexa("#C8ECFF"), .5 + .5 * math.sin(p.z * .942 + p.y * 1.7)), y=.1, inalt=lambda x, z: 1.35 * max(0, abs(x) - 5.4) * (1 + .16 * math.sin(z * .942 + abs(x))), luciu=.8, neted=False)
            m.adauga(cristal(2.8, ("#8FF0FF", "#B8A8FF", "#8FD8FF")[v - 3], v + s), (s * 5.7, .2, [5, 13, 9][v - 3] + 2 * s)); m.adauga(cristal(1.6, ("#D0A8FF", "#8FF0FF", "#FFB8F0")[v - 3], v + 4 + s), (s * 5.3, .1, [14, 4, 17][v - 3] - s))
        z = [10, 6, 14][v - 3]; m.tub([(-8.6, 3.4, z), (-6.3, 6.4, z), (-2.6, 8.2, z), (2.6, 8.2, z), (6.3, 6.4, z), (8.6, 3.4, z)], [1.3, 1.05, .9, .9, 1.05, 1.3], "#A8DCFF", n=6 if aproape() else 5, neted=False, luciu=.9, grad="#6FB4EC")
        for k in range(7 if aproape() else 4): x = -4.8 + 9.6 * k / (6 if aproape() else 3); m.strung((x, 7.5 - .05 * x * x, z), [(.005, -r.uniform(1, 2)), (.26, 0)], "#E4F8FF", n=5, neted=False, luciu=1, lumina=.25)
    return m


def jos0():
    m = M(""); m.cutie((0, .2, .4), (1.8, .4, .5), "#E8F4FF", r=.08, luciu=.5, grad="#A0C4EC"); simetric(lambda s, q: (m.cil((s * .82, .5, .35), .07, 1.0, "#D8343A", n=6), m.sfera((s * .82, 1.05, .35), .12, "#FFFFFF", n=6, m=4))); dungi_sus(m, .62, .27, 1.55, .22); return m
def inalt0():
    m = M(""); simetric(lambda s, q: (m.cil((s * .95, 1.35, .4), .11, 2.7, "#FFFFFF", n=7), [m.cil((s * .95, .4 + .7 * k, .4), .115, .3, "#E8343A", n=7) for k in range(4)])); m.cutie((0, 2.65, .4), (2.2, .24, .3), "#D8ECFF", r=.05, luciu=.6); placuta(m, 1.74, .37); [m.strung((x, 2.55, .4), [(.004, -.42 - .1 * (k % 2)), (.08, 0)], "#BFEAFF", n=5, luciu=1, lumina=.3) for k, x in enumerate((-.75, -.4, 0, .4, .75))]; return m
def bulgare():
    m = M(""); m.sfera((0, .92, .95), 1.0, "#F4FAFF", n=12, m=8, grad="#A8C4EC", luciu=.3); m.cil((0, .05, .95), .9, .1, "#D4E6FA", n=10); [m.cutie((s * .85, 1.35, .7), (.5, .08, .08), "#8A5A33", rot=(0, 0, s * 35), r=0) for s in (-1, 1)]; semn_x(m, .95, -.08, .44); return m
def zid_gheata():
    m = M("")
    for x, y, w in ((-.44, .32, .84), (.44, .32, .84), (0, .98, .9), (-.68, .98, .4), (.68, .98, .4), (-.44, 1.62, .84), (.44, 1.62, .84)): m.cutie((x, y, .7), (w, .6, 1.0), "#A8E0FF" if (x * 10 + y * 3) % 2 > 1 else "#8FD0FA", r=.05, luciu=1, lumina=0)
    semn_x(m, .98, .16, .42); return m
def plug():
    """Plugul de zăpadă vine din față."""
    m = M(""); m.placa((0, .75, .35), [(-.45, -.65), (.15, -.65), (.3, 0), (.15, .7), (-.1, .75), (-.02, 0)], 1.86, "#FFC928", rot=(0, 90, 0), luciu=.7); m.cutie((0, 1.35, 2.5), (1.6, 1.4, 3.0), "#E8343A", r=.12, luciu=.8, grad="#8A1A2A"); m.cutie((0, 2.3, 2.0), (1.4, .8, 1.5), "#BDEBFF", r=.1, luciu=1, grad="#4B7EA8"); m.cutie((0, 2.74, 2.0), (1.5, .12, 1.6), "#E8343A", r=.04); m.cil((0, 2.9, 2.0), .14, .22, "#FFB02E", n=7, lumina=1)
    simetric(lambda s, q: (m.cutie((s * .72, .42, 2.5), (.4, .8, 3.4), "#2B2A38", r=.18), m.sfera((s * .55, 1.8, .95), .15, "#FFF8D0", n=7, m=4, lumina=1))); semn_x(m, .82, -.12, .42); return m
def gheata_mare():
    """Bloc de gheață cu un pește prins înăuntru."""
    m = M(""); m.cutie((0, 1.02, .85), (1.72, 2.04, 1.5), "#7FD0FA", r=.14, luciu=1, lumina=.0, grad="#4F9AE0"); m.strung((0, 2.02, .85), [(.75, 0), (.6, .14), (.01, .24)], "#FFFFFF", n=10); m.strung((-.3, 1.95, .07), [(.004, -.5), (.12, 0)], "#FFFFFF", n=5); m.strung((.45, 1.95, .07), [(.004, -.35), (.1, 0)], "#FFFFFF", n=5); m.sfera((-.05, 1.5, .1), (.3, .17, .06), "#FF9A3D", n=9, m=5, lumina=.3); m.placa((.32, 1.5, .1), [(0, 0), (.2, .17), (.2, -.17)], .05, "#FF9A3D", lumina=.3); semn_x(m, .82, .06, .4); return m
def gheata():
    """Fâșie de gheață pe tot drumul (unitate de 1 m)."""
    m = M(""); m.panou((0, .022, .5), 6.36, 1.0, "#8FE8FF", "y", luciu=1, lumina=.25); [m.panou((x, .028, .5), .22, 1.0, "#E8FCFF", "y", luciu=1, lumina=.5) for x in (-2.5, -.4, 1.7)]; [m.panou((x, .028, .5), .08, 1.0, "#E8FCFF", "y", lumina=.5) for x in (-2.1, 0, 2.1)]; [m.panou((s * 3.1, .03, .5), .16, 1.0, "#FFFFFF", "y") for s in (-1, 1)]; return m
def platforma():
    m = M(""); m.cutie((0, .85, 4), (1.86, 1.5, 7.9), "#6FC4F4", r=.08, luciu=1, grad="#3F86D4", sub=(1, 1, 4)); m.cutie((0, 1.64, 4), (1.96, .14, 7.98), "#F4FAFF", r=0, luciu=.2); [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), "#FFC928", r=0) for i in range(4)]; [m.strung((s * .96, 1.6, .8 + 1.6 * k), [(.004, -.4 - .15 * (k % 2)), (.12, 0)], "#F4FAFF", n=4) for s in (-1, 1) for k in range(5)]; return m


def sef():
    """Sania cu balon și elice. Oase: 1 elicea, 2 cârmele, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.0, -2.7), (0, 2.6, -2.1), (0, 1.1, -.4), (0, 2.5, -.9))); C = "#2F86E8"
    m.cutie((0, 1.7, 0), (2.0, .9, 4.0), C, r=.2, seg=2, luciu=.9, grad="#1A4A9A"); m.strung((0, 1.7, 1.9), [(1.0, 0), (.7, .7), (.05, 1.3)], C, n=10, rot=(90, 0, 0), scara=(1, 1, .48), luciu=.9); simetric(lambda s, q: (m.tub([(s * 1.0, .7, -2.0), (s * 1.0, .65, 1.6), (s * 1.0, .9, 2.4), (s * 1.0, 1.5, 2.8)], .11, "#FFC928", n=6, luciu=1), [m.cil((s * 1.0, 1.0, z), .06, .7, "#FFC928", n=5) for z in (-1.4, 0, 1.4)], m.cutie((s * .55, 3.0, -2.1), (.1, 1.2, .8), "#FF5C5C", r=.03, os=2)))
    m.sfera((0, 5.1, .2), (1.9, 1.25, 2.3), "#F4FAFF", n=14, m=8, luciu=.6, grad="#9AC0F0"); [m.sfera((0, 5.1, .2), (1.93, 1.27, .28), "#E8343A", n=14, m=8), m.sfera((0, 5.1, 1.3), (1.72, 1.13, .2), "#E8343A", n=12, m=7), m.sfera((0, 5.1, -.9), (1.72, 1.13, .2), "#E8343A", n=12, m=7)]; [m.cil((x, 3.2, z), .03, 2.4, "#C98B4F", n=3, rot=(0, 0, x * 8)) for x in (-.9, .9) for z in (-1.1, 1.3)]
    m.cil((0, 2.0, -2.35), .2, .6, "#5B6377", n=7, rot=(90, 0, 0)); [m.cutie((0, 2.0, -2.72), (2.0, .28, .07), "#FFC928", rot=(0, 0, a), r=.03, os=1, luciu=1) for a in (0, 90)]; m.tor((0, 2.0, -2.6), 1.12, .07, "#E8F2FF", n=16, m=4, rot=(90, 0, 0))
    m.cutie((0, 1.15, -.4), (.95, .16, .95), "#1A4A9A", r=.03, os=3); m.sfera((0, .92, -.4), .32, ROSU, n=9, os=3); pilot(m, (0, 2.5, -1.0)); return m


def cer():
    def s(m):
        siluete_munti(["#A8C8EC", "#BCD8F4", "#98BCE4"], (22, 42), 15, 9, varf="#FFFFFF")(m)
    return comune.cer("#2F6FD8", "#8FD0FF", "#E6F4FF", siluete=s, nori=[(-14, 38, 9), (27, 35, 8)], soare=("#FFFDF0", -24, 30, 9))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", bulgare), ("plin_2", zid_gheata), ("plin_1", plug), ("plin_3", gheata_mare), ("gheata_0", gheata), ("rampa", rampa("#4F9AE0", "#E8F6FF", "#FFC928")), ("platforma", platforma)]
