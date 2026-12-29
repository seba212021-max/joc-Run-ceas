"""Lumea 5 – Canionul: deșert cu stânci roșii și șine, apoi un pod de lemn peste prăpastie. Vagonete și prăpăstii."""
from drumuri import *
from cladiri import cactus

ROCA = ["#D8663A", "#E88A50", "#C9563A", "#F0A060"]


def mesa(h=7, r=2.6, i=0, n=8):
    m = M(""); k = 4 if aproape() else 3
    for j in range(k): f = j / k; m.cil((0, h * (j + .5) / k, 0), r * (1.12 - .3 * f), h / k + .02, ROCA[(i + j) % 4], n=n, r2=r * (1.02 - .3 * f), neted=False, luciu=.02)
    m.cil((0, h + .08, 0), r * .84, .2, "#F6B878", n=n, neted=False); return m


def arc_piatra():
    m = M(""); m.tub([(-7.4, -.3, 0), (-6.6, 3.6, 0), (-4.2, 6.6, .3), (0, 7.7, 0), (4.4, 6.5, -.3), (6.7, 3.5, 0), (7.4, -.3, 0)], [2.0, 1.5, 1.35, 1.1, 1.3, 1.5, 2.0], "#D8663A", n=6, neted=False, luciu=.02, grad=lambda p, n: hexa(ROCA[int(p.y * .9 + 9) % 4])); return m


def roata(m, p, r, c="#8A5230"):
    m.tor(p, r, r * .13, c, n=11, m=3, rot=(0, 0, 90)); [m.cutie(p, (.08, r * 1.9, .09), c, rot=(a, 0, 0), r=0) for a in (0, 60, 120)]; m.cil(p, r * .2, .2, "#FFC928", n=6, rot=(0, 0, 90))


def caruta(): m = M(""); m.cutie((0, 1.0, 0), (1.5, .5, 2.8), "#A8683A", r=.04); [roata(m, (s * .85, .6, z), .6) for s in (-1, 1) for z in (-.8, .9)]; [m.adauga(lada(.6, c), (x, 1.24, z)) for x, z, c in ((-.3, -.7, "#D9A05A"), (.35, .1, "#C98B4A"))]; m.sfera((-.2, 1.35, .7), (.5, .35, .5), "#FFD23A", n=7, m=4, luciu=1); return m


def craniu(): m = M(""); m.sfera((0, .3, 0), (.26, .28, .34), "#FFF6E0", n=8, m=5); m.tub([(-.2, .45, .05), (-.55, .55, .05), (-.7, .85, .05)], [.09, .07, .01], "#FFF6E0", n=5); m.tub([(.2, .45, .05), (.55, .55, .05), (.7, .85, .05)], [.09, .07, .01], "#FFF6E0", n=5); return m


def drum(v):
    m = M(""); r = random.Random(130 + v); lemn = v >= 3
    cale(m, "#E0A066" if not lemn else "#B9773F", 5 if not lemn else 10, margine="#F6C88A" if not lemn else "#8A5230", trotuar="#EDB06A" if not lemn else None, c2="#D6935A" if not lemn else "#A86A36", borduri=.1 if not lemn else .2)
    for b in (-2, 0, 2):        # șinele, câte una pe bandă
        if aproape(): [m.panou((b, .012, .5 + z), 1.35, .3, "#8A5A3A" if not lemn else "#7A4A28", "y") for z in range(0, 20, 1 if not lemn else 2)]
        [m.cutie((b + s * .5, .05, 10), (.08, .09, 20), "#C8CEDC", r=0, luciu=.9) for s in (-1, 1)]
    if not lemn:
        teren(m, "#F0A860", "#DE9450", inalt=lambda x, z: .5 * max(0, abs(x) - 8) / 6)
        for s in (-1, 1):
            m.adauga(mesa(r.uniform(6, 10), 2.7, v + s), (s * 10.6, .1, [4, 15, 9][v] + 2 * s)); m.adauga(mesa(r.uniform(3, 5), 1.7, v + 2 + s, 7), (s * 8.4, .1, [14, 5, 18][v] + s)); m.adauga(mesa(12, 3.4, v + 1, 7), (s * 15.4, .2, [12, 5, 17][v]))
            m.adauga(cactus(2.2), (s * 6.2, .1, [8.5, 11, 3][v] + s)); m.adauga(cactus(1.3, "#5CB86A"), (s * 5.6, .1, [17, 2, 13][v] + s)); m.adauga(piatra(.55, ROCA[v], v), (s * 5.7, .1, [2, 16.5, 7.5][v] + s)); aproape() and m.adauga(tufa("#C9B04A", .35, None, v), (s * 5.4, .1, [11, 7, 16][v] + s))
        if v == 0: m.adauga(caruta(), (6.6, .1, 4.5), (0, 20, 0))
        if v == 1: m.adauga(arc_piatra(), (0, 0, 11))
        if v == 2: m.adauga(craniu(), (-5.6, .1, 11.5), (0, 200, 0)); m.cutie((5.5, 1.0, 9.5), (.12, 2.0, .12), "#8A5230", r=0); m.placa((5.5, 1.75, 9.4), [(-.7, -.22), (.5, -.22), (.8, 0), (.5, .22), (-.7, .22)], .08, "#C98B4F")
    else:           # pod de lemn peste prăpastie
        for s in (-1, 1):
            m.cutie((s * 3.3, -.5, 10), (.4, 1.0, 20), "#7A4A28", r=0); m.cutie((s * 3.5, 1.15, 10), (.12, .12, 20), "#A8683A", r=0); m.cutie((s * 3.5, .7, 10), (.08, .1, 20), "#A8683A", r=0)
            for k in range(5 if aproape() else 3): z = (2 + 4 * k) if aproape() else 3.3 + 6.7 * k; m.cutie((s * 3.5, .65, z), (.16, 1.2, .16), "#8A5230", r=0); m.cutie((s * 3.9, -3.2, z), (.26, 6.6, .26), "#7A4A28", rot=(0, 0, s * 9), r=0)
            for k in range(2): z = 4 + 10 * k + v; m.cil((s * 3.5, 1.7, z), .05, .9, "#5B6377", n=4); m.sfera((s * 3.5, 2.2, z), (.17, .22, .17), "#FFE27A", n=6, m=4, lumina=1); m.cil((s * 3.5, 2.44, z), .2, .08, "#5B6377", n=6)
            for k in range(3): m.adauga(mesa(r.uniform(11, 17), r.uniform(2.6, 3.6), k + v, 7), (s * r.uniform(9.6, 13.4), -9, 3 + 6.6 * k + r.uniform(-1, 1)))
        m.banda([-17, -3.6], [0, 20], -8.6, lambda i, j: "#A84A3A"); m.banda([3.6, 17], [0, 20], -8.6, lambda i, j: "#A84A3A")
        if v == 4:      # intrarea unei mine
            simetric(lambda s, q: m.cutie((s * 4.3, 2.6, 10), (.5, 5.6, .5), "#8A5230", r=0)); m.cutie((0, 5.4, 10), (9.6, .55, .6), "#A8683A", r=0); m.cutie((0, 4.7, 9.65), (2.6, .8, .12), "#FFE0A0", r=.03); m.sfera((0, 4.7, 9.55), (.34, .28, .1), "#FFC21E", n=6, m=4, luciu=1); simetric(lambda s, q: (m.cil((s * 2.9, 4.9, 9.7), .02, .6, "#5B6377", n=3), m.sfera((s * 2.9, 4.45, 9.7), .2, "#FFE27A", n=6, m=4, lumina=1)))
    return m


def jos0():
    m = M(""); simetric(lambda s, q: m.cutie((s * .8, .42, .35), (.16, .84, .16), "#8A5230", r=0)); dungi_sus(m, .55, .26, 1.7, .24); m.cutie((0, .22, .32), (1.6, .13, .08), "#C98B4F", r=0); simetric(lambda s, q: m.cutie((s * .8, .9, .35), (.24, .1, .24), "#C98B4F", r=0)); return m
def inalt0():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .95, 1.35, .4), (.18, 2.7, .18), "#8A5230", r=0), m.cutie((s * .75, 2.42, .4), (.55, .1, .1), "#8A5230", rot=(0, 0, s * -45), r=0))); m.cutie((0, 2.75, .4), (2.3, .2, .3), "#A8683A", r=0); placuta(m, 1.75, .38); [m.cil((s * .6, 2.42, .4), .03, .5, "#5B6377", n=4) for s in (-1, 1)]; return m
def dinamita():
    m = M(""); m.adauga(lada(1.6, "#B9773F"), (0, 0, .85)); semn_x(m, .8, .0, .42)
    for i in range(5): m.cil((-.4 + .2 * i, 1.78, .8), .1, .5, "#E8302E", n=6)
    m.cutie((0, 1.76, .69), (1.0, .08, .04), "#FFE0A0", r=0); m.tub([(0, 2.0, .8), (.1, 2.25, .8), (.3, 2.3, .8)], .025, "#FFE0A0", n=4); m.sfera((.32, 2.3, .8), .08, "#FFD23A", n=5, m=3, lumina=1); return m
def stanci():
    m = M(""); m.adauga(mesa(1.75, .95, 1, 7), (0, 0, .95)); m.adauga(piatra(.4, "#E88A50", 2), (-.6, 0, .3)); m.adauga(piatra(.35, "#C9563A", 3), (.65, 0, .35)); semn_x(m, .95, -.08, .4); return m
def diligenta():
    """Vine din față; fața ei este la z = 0."""
    m = M(""); m.cutie((0, 1.45, 2.3), (1.6, 1.5, 2.4), "#D8302E", r=.12, luciu=.6, grad="#7A1A24"); m.cutie((0, 2.28, 2.3), (1.7, .14, 2.6), "#FFC928", r=.03); m.cutie((0, .72, 2.3), (1.2, .14, 3.4), "#8A5230", r=0); m.cutie((0, 1.25, .75), (1.4, .7, .5), "#8A5230", r=.05); [roata(m, (s * .84, .5 if z < 2 else .62, z), .48 if z < 2 else .6, "#FFC928") for s in (-1, 1) for z in (1.0, 3.4)]; semn_x(m, 1.25, .46, .36); m.cil((0, .55, .3), .05, .9, "#8A5230", n=5, rot=(90, 0, 0)); simetric(lambda s, q: m.sfera((s * .66, 1.95, .98), .13, "#FFF3B0", n=6, m=4, lumina=1)); m.cutie((0, 2.55, 2.6), (1.2, .4, 1.2), "#A8683A", r=.04); return m
def vagonet():
    """6 m de vagonete cu aur, spre jucător."""
    m = M("")
    for z in (1.4, 4.4):
        m.cutie((0, 1.0, z), (1.5, 1.1, 2.5), "#8D93A6", r=.06, luciu=.8, grad="#4A4F63"); m.cutie((0, 1.6, z), (1.72, .16, 2.7), "#5B6377", r=.03, luciu=.8); m.sfera((0, 1.62, z), (.72, .42, 1.1), "#FFC21E", n=9, m=4, taie=0, luciu=1, neted=False); [m.cil((s * .55, .26, z + q), .26, .14, "#2B2A38", n=8, rot=(0, 0, 90), luciu=.8) for s in (-1, 1) for q in (-.8, .8)]
    m.cutie((0, .55, 2.9), (.2, .16, .8), "#2B2A38", r=0); semn_x(m, 1.05, .08, .42); m.sfera((0, 1.78, .12), .16, "#FFF8D0", n=7, m=4, lumina=1); return m
def platforma():
    """Vagon platformă, la 1,7 m."""
    m = M(""); m.cutie((0, 1.2, 4), (1.86, .95, 7.9), "#3F9F8A", r=.05, luciu=.5, grad="#1F5F58", sub=(1, 1, 3)); m.cutie((0, 1.66, 4), (1.94, .1, 7.98), "#C98B4F", r=0); [m.cutie((s * .95, 1.25, 4), (.04, .3, 7.2), "#FFE0A0", r=0) for s in (-1, 1)]; [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), "#FFE14A", r=0) for i in range(4)]; [m.cil((s * .7, .36, z), .36, .16, "#4A4F63", n=9, rot=(0, 0, 90), luciu=.8) for s in (-1, 1) for z in (1.2, 2.2, 5.8, 6.8)]; m.cutie((0, .6, 4), (1.0, .3, 7.0), "#2B2A38", r=0); return m
def groapa():
    m = M(""); m.panou((0, .01, .5), 2.0, 1.0, "#5A1F2E", "y"); m.panou((0, .015, .84), 2.0, .32, "#A84A3A", "y"); m.panou((0, .016, .66), 2.0, .1, "#8A3A34", "y"); m.panou((0, .02, .98), 2.0, .05, "#FFD9A0", "y"); m.panou((0, .02, .018), 2.0, .04, "#FFD9A0", "y"); [m.panou((x, .018, .8), .05, .36, "#7A3230", "y") for x in (-.7, -.1, .55)]; return m


def sef():
    """Locomotiva cu aripi. Oase: 1 volanta din spate, 2 aripile, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.2, -2.45), (0, 2.6, .4), (0, 1.0, -.5), (0, 3.3, -1.2))); C, D = "#C9302E", "#FFC928"
    m.cil((0, 2.3, 1.0), .95, 3.4, C, n=14, rot=(90, 0, 0), luciu=1); [m.tor((0, 2.3, z), .97, .07, D, n=14, m=4, rot=(90, 0, 0), luciu=1) for z in (-.4, 1.0, 2.4)]; m.cutie((0, 2.5, -1.3), (2.0, 2.2, 1.9), C, r=.12, luciu=.8, grad="#7A1A24"); m.cutie((0, 3.68, -1.3), (2.3, .18, 2.2), "#2B2A38", r=.05); m.cutie((0, 1.35, .3), (1.8, .3, 5.0), "#2B2A38", r=.05)
    m.strung((0, 3.1, 1.9), [(.25, 0), (.22, .8), (.5, 1.3), (.42, 1.4)], "#2B2A38", n=10, luciu=.7); m.sfera((0, 3.35, .7), .36, D, n=9, luciu=1); m.cil((0, 2.35, -2.3), .75, .1, "#5B6377", n=12, rot=(90, 0, 0))
    [m.cutie((0, 2.35, -2.42), (1.5, .16, .1), D, rot=(0, 0, a), r=0, os=1, luciu=1) for a in (0, 45, 90, 135)]; m.tor((0, 2.35, -2.42), .74, .1, D, n=14, m=4, rot=(90, 0, 0), os=1, luciu=1)
    simetric(lambda s, q: (m.placa((s * 1.0, 2.6, .5), [(0, -.7), (s * 2.4, -.2), (s * 2.6, .3), (0, .9)], .12, "#FFE0A0", rot=(90, 0, 0), os=2), [m.cutie((s * (1.5 + .6 * k), 2.6, .5), (.1, .2, 1.5 - .3 * k), "#8A5230", r=0, os=2) for k in range(3)], [roata(m, (s * .95, 1.2, z), .5, "#4A4F63") for z in (-1.2, .3, 1.7)], m.sfera((s * .7, 3.0, -2.28), .15, "#FFF3B0", n=6, m=4, lumina=1)))
    m.cutie((0, 1.05, -.5), (.95, .16, .95), "#4A4F63", r=.03, os=3); m.cil((0, .82, -.5), .24, .4, ROSU, n=8, os=3); pilot(m, (0, 3.95, -1.25)); return m


def cer(): return comune.cer("#3F9AE8", "#FFC98A", "#FFD9A0", siluete=siluete_munti(["#E8A070", "#F0B484", "#DC9068"], (16, 34), 17, 8, trunchi=.42), nori=[(-28, 27, 8), (18, 33, 9)], soare=("#FFF3C4", 20, 26, 14))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", dinamita), ("plin_2", stanci), ("plin_1", diligenta), ("plin_3", vagonet), ("groapa", groapa), ("rampa", rampa("#8A5230", "#D89A5C", "#FFE14A")), ("platforma", platforma)]
