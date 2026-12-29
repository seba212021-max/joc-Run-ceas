"""Lumea 4 – Pădurea: potecă printre brazi și ciuperci, apoi satul din copacii uriași. Bușteni care se rostogolesc, ciuperci-trambulină."""
from drumuri import *

VERDE = ["#3F9F4A", "#57B83E", "#2F8F56"]


def ciuperca(h=1.2, r=.7, c="#E8453C", pui=False):
    m = M(""); m.strung((0, 0, 0), [(r * .34, 0), (r * .26, h * .5), (r * .3, h * .8)] if aproape() else [(r * .34, 0), (r * .28, h * .8)], "#FFF0DA", n=7, capace=False); m.strung((0, h * .68, 0), [(r * .3, -.02), (r, .02), (r * .88, h * .22), (r * .5, h * .42), (.001, h * .5)] if aproape() else [(r * .3, -.02), (r, .02), (r * .7, h * .36), (.001, h * .5)], c, n=10, capace=False, luciu=.5, grad=lambda p, n: hexa("#FFE3C4") if n.y < -.2 else hexa(c))
    if aproape(): [m.sfera((r * .66 * math.cos(a), h * .68 + h * .3, r * .66 * math.sin(a)), r * .13, "#FFFFFF", n=5, m=3) for a in (.4, 1.9, 3.3, 4.8)]; m.sfera((0, h * 1.17, 0), r * .16, "#FFFFFF", n=5, m=3)
    return m


def feriga(c="#4FBF4A", sam=0):
    m = M(""); n = 5 if aproape() else 3
    for i in range(n): a = 2 * math.pi * i / n + sam; m.placa((.42 * math.cos(a), .42, .42 * math.sin(a)), [(-.45, -.1), (-.1, .13), (.45, .0), (-.1, -.13)], .03, c, rot=(0, -math.degrees(a), 18))
    return m


def gigant(casa=True, i=0):
    """Copac uriaș cu ușă, ferestre și scăriță de ciuperci; fața spre +x."""
    m = M(""); m.strung((0, 0, 0), [(2.5, -.2), (1.7, .9), (1.45, 3.0), (1.5, 6.0), (2.0, 8.5)], "#96643A", n=10, grad="#5F3C20", neted=True)
    for a in (.2, 1.5, 2.9, 4.2, 5.4): m.tub([(1.4 * math.cos(a), .9, 1.4 * math.sin(a)), (2.4 * math.cos(a), .35, 2.4 * math.sin(a)), (3.2 * math.cos(a), -.1, 3.2 * math.sin(a))], [.5, .36, .1], "#85562F", n=5) if aproape() else None
    [m.sfera((2.2 * math.cos(a), 9 + .8 * (k % 2), 2.2 * math.sin(a)), 2.6, VERDE[(i + k) % 3], n=7, m=4, grad="#1F6A3A", luciu=.05) for k, a in enumerate((.5, 2.6, 4.6))]
    if casa:
        if aproape(): m.cil((1.55, 1.15, 0), .62, .5, "#FFE0A0", n=12, rot=(0, 0, 90));
        m.cil((1.68, 1.15, 0), .5, .4, ("#D8503C", "#3F7FD8", "#E8A22E")[i % 3], n=12, rot=(0, 0, 90), luciu=.5); aproape() and m.sfera((1.92, 1.1, .22), .06, "#FFD54A", n=5, m=3, luciu=1)
        for y, z in ((3.1, -.5), (4.7, .4)): aproape() and m.cil((1.4, y, z), .46, .3, "#FFE9C4", n=10, rot=(0, 0, 90)); m.cil((1.47, y, z), .34, .26, "#FFE27A", n=10, rot=(0, 0, 90), lumina=.8)
        m.cil((-.1, 3.4, -1.42), .4, .3, "#FFE27A", n=9, rot=(90, 0, 0), lumina=.8); [m.strung((1.5 + .1 * k, 1.9 + .55 * k, 1.1 - .55 * k), [(.02, -.08), (.42, 0), (.02, .16)], "#F2A65A", n=7) for k in range(4 if aproape() else 0)]
    return m


def felinar_ciuperca(c="#FFD98A"): m = M(""); m.cil((0, .75, 0), .07, 1.5, "#F2E3CC", n=5); m.strung((0, 1.35, 0), [(.12, 0), (.42, .06), (.28, .3), (.02, .4)], c, n=9, lumina=.75); return m


def drum(v):
    m = M(""); r = random.Random(110 + v)
    cale(m, "#C08E58", 6, margine="#8FC23F", trotuar="#7DBB3C" if v < 3 else "#6FAF3E", c2="#B5824C", borduri=.12); [m.banda([s - .07, s + .07], [q, q + 1.7], .015, lambda i, j: "#E0B988") for s in (-1, 1) for q in range(0, 20, 4)]
    if aproape(): [m.adauga(piatra(r.uniform(.12, .2), "#A89A80", k), (s * 3.35, .08, r.uniform(0, 20))) for k in range(4) for s in (-1, 1)]
    teren(m, "#66B23C", "#4A942F", inalt=lambda x, z: .5 * max(0, abs(x) - 7) / 5 * (1 + .5 * math.sin(z * .628 + x)))
    for s in (-1, 1):
        if v < 3:
            for k in range(4 if aproape() else 3): m.adauga(brad(["#2F9A58", "#3FAE4A", "#278A50"][(k + v) % 3], r.uniform(5.5, 7.5), r.uniform(1.5, 1.9)), (s * r.uniform(8.2, 9.6), .2, (2.5 + 5 * k if aproape() else 3 + 7 * k) + r.uniform(-1, 1)))
            m.adauga(brad("#2A8A4C", 8.5, 2.3), (s * 13.4, .6, 9 + v))
            m.adauga(ciuperca(1.5, .85, ("#E8453C", "#F0A02E", "#B45CE0")[(v + (s > 0)) % 3]), (s * 5.9, .1, [6, 14, 10][v] + s * 2)); m.adauga(ciuperca(.8, .45, "#F0A02E"), (s * 6.6, .1, [7.3, 15.4, 11.3][v] + s * 2))
            m.adauga(tufa(VERDE[(v + 1) % 3], .75, "#FF8ACB" if s > 0 else "#FFE14A", v), (s * 5.8, .1, [16, 4, 3][v])); m.adauga(feriga(sam=v), (s * 5.6, .1, [1.5, 9, 16.5][v])); m.adauga(feriga("#6FCF4A", v + 2), (s * 6.8, .1, [12, 18, 6][v]))
        else:
            m.adauga(gigant(True, v + (s > 0)), (s * 9.2, 0, [5, 14, 9][v - 3] + 3 * s), scara=(-s, 1, 1)); m.adauga(brad("#2F9A58", 7, 1.8), (s * 9.8, .3, ([5, 14, 9][v - 3] + 3 * s + 10) % 20)); m.adauga(felinar_ciuperca(("#FFD98A", "#9AF0FF")[s > 0]), (s * 5.3, .1, [12, 5, 16][v - 3])); m.adauga(felinar_ciuperca("#FFB0E0"), (s * 5.5, .1, [2, 15, 6][v - 3])); m.adauga(ciuperca(1.1, .65, "#8A6CF0"), (s * 6.0, .1, [17, 9, 11][v - 3])); m.adauga(feriga(sam=v), (s * 5.8, .1, [9, 1, 19][v - 3]))
    if v >= 3:      # punte de frânghie peste potecă, cu lampioane
        z = [9, 11, 6][v - 3]; p = [(-7.8, 6.6, z + .4), (-4, 5.9, z), (0, 5.6, z), (4, 5.9, z), (7.8, 6.6, z + .4)]; m.tub(p, .1, "#8A5A33", n=4); m.tub([(x, y + .9, q) for x, y, q in p], .06, "#E0C08A", n=4)
        for k in range(9 if aproape() else 5): x = -5.2 + 10.4 * k / (8 if aproape() else 4); y = 5.6 + .0165 * x * x; m.cutie((x, y + .06, z), (.75, .08, .9), "#C08A50", r=0); k % 2 and (m.cil((x, y - .35, z), .02, .5, "#8A5A33", n=3), m.sfera((x, y - .7, z), (.2, .24, .2), ("#FFD98A", "#FF9AC8", "#9AF0FF")[k % 3], n=7, m=5, lumina=.9))
    return m


def jos0():
    m = M(""); simetric(lambda s, q: (m.cil((s * .8, .42, .35), .11, .84, "#85562F", n=6), m.strung((s * .8, .78, .35), [(.05, 0), (.24, .02), (.02, .22)], "#E8453C", n=8))); dungi_sus(m, .5, .27, 1.55, .24); m.cil((0, .18, .35), .09, 1.6, "#A8703A", n=6, rot=(0, 0, 90)); return m
def inalt0():
    m = M(""); simetric(lambda s, q: m.tub([(s * 1.0, 0, .4), (s * .92, 1.4, .4), (s * .75, 2.5, .4)], [.17, .12, .1], "#85562F", n=6)); m.tub([(-1.05, 2.45, .4), (-.3, 2.72, .4), (.4, 2.62, .4), (1.05, 2.5, .4)], .13, "#96643A", n=6); placuta(m, 1.74, .36); [m.tub([(s * .62, 2.6, .4), (s * .62, 2.15, .4)], .03, "#4F9A3A", n=4) for s in (-1, 1)]; [m.sfera((x, 2.76, .4), (.34, .22, .3), VERDE[k % 3], n=7, m=4) for k, x in enumerate((-.75, 0, .7))]; return m
def bolovan():
    m = M(""); m.adauga(piatra(1.02, "#8D93A0", 4, 1.05), (0, 0, .9)); m.sfera((.05, 1.42, .9), (.82, .36, .78), "#5CB84A", n=9, m=4, luciu=.05); m.adauga(ciuperca(.5, .3), (.42, 1.62, .7)); semn_x(m, .8, -.12, .42); return m
def perete():
    """Perete de trunchiuri legate."""
    m = M(""); [m.cil((-.66 + .44 * i, 1.0 + .08 * (i % 2), .6), .23, 2.0 + .16 * (i % 2), "#96643A", n=7, grad="#5F3C20") for i in range(4)]; [m.cil((-.66 + .44 * i, 2.02 + .16 * (i % 2), .6), .2, .05, "#F0D0A0", n=7) for i in range(4)]; [m.cutie((0, y, .36), (1.84, .13, .1), "#E0C08A", r=0) for y in (.4, 1.72)]; [m.cil((-.44 + .44 * i, .95, 1.1), .23, 1.9, "#85562F", n=6) for i in range(3)]; semn_x(m, 1.08, .28, .42); return m
def bustean():
    """Se rostogolește: centrul în origine, axa pe x."""
    m = M(""); m.cil((0, 0, 0), .42, 1.8, "#A8703A", n=8, rot=(0, 0, 90), grad="#A8703A"); [m.cil((s * .92, 0, 0), .37, .03, "#F0D0A0", n=8, rot=(0, 0, 90)) for s in (-1, 1)]; [m.tor((x, 0, 0), .42, .055, GALBEN, n=8, m=4, rot=(0, 0, 90), lumina=.45) for x in (-.6, 0, .6)]; m.cutie((.3, .42, 0), (.2, .12, .2), "#85562F", r=0); m.cutie((-.3, -.42, 0), (.2, .12, .2), "#85562F", r=0); return m
def butuci():
    """Zid scund de trunchiuri: se sare de pe ciupercă."""
    m = M(""); [m.cil((-.66 + .44 * i, .36, .5), .22, .72, "#96643A", n=7) for i in range(4)]; [m.cil((-.66 + .44 * i, .74, .5), .19, .05, "#F0D0A0", n=7) for i in range(4)]; dungi_sus(m, .42, .24, 1.7, .22); m.cil((0, .3, 1.1), .28, 1.7, "#85562F", n=7, rot=(0, 0, 90)); return m
def trambulina():
    m = M(""); m.strung((0, 0, .6), [(.5, 0), (.4, .22)], "#FFF0DA", n=9); m.strung((0, .2, .6), [(.4, 0), (.98, .04), (.9, .2), (.55, .32), (.02, .36)], "#FF4FA0", n=14, luciu=.8, grad=lambda p, n: hexa("#FFE3C4") if n.y < -.2 else hexa("#FF4FA0")); [m.sfera((.66 * math.cos(a), .46, .6 + .66 * math.sin(a)), (.14, .06, .14), "#FFFFFF", n=6, m=3, lumina=.4) for a in (.5, 1.8, 3.2, 4.6, 5.7)]
    for z in (.35, .75): [m.cutie((s * .14, .57, z), (.38, .04, .12), "#FFFFFF", rot=(0, -s * 38, 0), r=0, lumina=1) for s in (-1, 1)]
    return m
def platforma():
    """Trunchi uriaș culcat."""
    m = M(""); m.strung((0, .82, 4), [(.9, -3.98), (.92, 0), (.9, 3.98)], "#96643A", n=10, rot=(90, 0, 0), grad=lambda p, n: hexa("#6FBF4A") if n.y > .55 else hexa("#A8703A") if n.y > 0 else hexa("#5F3C20"), neted=False); m.cutie((0, 1.66, 4), (1.7, .1, 7.98), "#7DC84F", r=0); [m.cutie((0, 1.72, 1 + 2 * i), (1.1, .02, .35), "#FFE14A", r=0) for i in range(4)]; m.cil((0, .82, .0), .78, .04, "#F0D0A0", n=11, rot=(90, 0, 0)); aproape() and m.adauga(ciuperca(.5, .28, "#F0A02E"), (-.8, 1.5, 2.2)); return m


def sef():
    """Bondarul de lemn: planor cu aripi de frunze. Oase: 1 elicea, 2 aripile, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.6, -2.75), (0, 3.4, .2), (0, .95, -.4), (0, 3.3, -.8))); L = "#A8703A"
    m.strung((0, 2.5, 0), [(.3, -2.5), (1.0, -1.9), (1.35, -.6), (1.3, .7), (.9, 1.8), (.2, 2.4)], L, n=12, rot=(90, 0, 0), grad="#6A4224"); [m.tor((0, 2.5, z), r, .11, c, n=13, m=4, rot=(90, 0, 0)) for z, r, c in ((-1.4, 1.2, "#FFC928"), (-.4, 1.36, "#2B2433"), (.6, 1.34, "#FFC928"), (1.4, 1.1, "#2B2433"))]
    m.cil((0, 2.6, -2.6), .2, .4, "#FFC928", n=8, rot=(90, 0, 0), os=1, luciu=1); [m.sfera((.75 * math.cos(a), 2.6 + .75 * math.sin(a), -2.75), (.62, .2, .05), "#8FD84A", n=8, m=4, rot=(0, 0, math.degrees(a)), os=1) for a in (0, 2.094, 4.189)]
    simetric(lambda s, q: ([m.sfera((s * (2.0 + .1 * k), 3.7 - .5 * k, .5 - 1.1 * k), (1.35 - .3 * k, .07, .6), ("#6FCF4A", "#9AE45C")[k], n=10, m=4, rot=(0, s * -12, s * 14), os=2, luciu=.5) for k in range(2)], m.tub([(s * .4, 3.5, 1.9), (s * .7, 4.2, 2.3), (s * 1.0, 4.4, 2.0)], .06, "#6A4224", n=4), m.sfera((s * 1.0, 4.4, 2.0), .17, "#FFC928", n=6, m=4, lumina=.6)))
    m.strung((0, 3.35, -.5), [(.85, 0), (.8, .25)], "#6A4224", n=12); m.cutie((0, 1.05, -.4), (.95, .16, .95), "#6A4224", r=.03, os=3); m.adauga(ciuperca(.6, .4, ROSU), (0, 1.0, -.4), (180, 0, 0), os=3); pilot(m, (0, 3.65, -.7)); return m


def cer(): return comune.cer("#4AA8E8", "#A8E4D8", "#DDF3B8", siluete=siluete_munti(["#8FC89A", "#A8D8A4", "#7DB88E"], (20, 38), 19, 6), nori=[(-26, 34, 7), (20, 38, 8)], soare=("#FFF6C4", 26, 36, 10))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", bolovan), ("plin_2", perete), ("jos_1", bustean), ("jos_2", butuci), ("trambulina_1", trambulina), ("rampa", rampa("#85562F", "#C08E58", "#FFE14A")), ("platforma", platforma)]
