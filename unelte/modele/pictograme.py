"""Modele mari, văzute de aproape: cufărul care se deschide, podiumul și obiectele din care se randează pictogramele."""
import math
from trusa import Model, hexa, intuneca

LEMN = [("#A8643A", "#FFC94A"), ("#7A4BC2", "#FFD84F"), ("#1F86D8", "#D9F4FF")]      # gratuit, zilnic, de diamante


def cufar(fel=0):
    """Osul 0 = lada, osul 1 = capacul, cu balamaua în spate."""
    lemn, metal = LEMN[fel]; b = hexa(lemn); m = Model("", [(0, 0, 0), (0, .62, .45)])
    for i, y in enumerate((.12, .33, .53)): m.cutie((0, y, 0), (1.42, .2, .9), intuneca(b, [.86, 1, .92][i]), r=.03, luciu=.35)
    m.cutie((0, .60, 0), (1.22, .02, .72), "#2A1A14", r=0)
    m.cutie((0, .61, 0), (1.12, .05, .62), "#FFD94F", r=0, lumina=.55)      # aurul dinăuntru
    for x in (-.64, 0, .64): m.cutie((x, .32, -.0), (.15, .64, .97), metal, r=.03, luciu=1)
    for z in (-.45, .45): m.cutie((0, .60, z), (1.5, .09, .09), metal, r=.03, luciu=1)
    for x in (-.7, .7): m.cutie((x, .60, 0), (.1, .09, .98), metal, r=.03, luciu=1)
    for i in range(9):      # monede așezate la întâmplare
        x, z = -.48 + .24 * (i % 5) + .08 * (i // 5), -.2 + .3 * (i // 5) + .06 * (i % 2); m.cil((x, .66 + .02 * (i % 3), z), .13, .045, "#FFC61A", n=10, rot=(18 * (i % 3 - 1), 0, 14 * (i % 2)), luciu=1)
    # capacul: jumătate de cilindru
    def arc(r, x0, x1, c, l):
        n = 8; p = [(r * math.cos(math.pi * i / n), r * .82 * math.sin(math.pi * i / n)) for i in range(n + 1)]
        m.placa(((x0 + x1) / 2, .66, 0), p, x1 - x0, c, rot=(0, 90, 0), r=0, luciu=l, os=1, unghi=30)
    arc(.45, -.71, .71, b, .35)
    for x in (-.64, 0, .64): arc(.485, x - .075, x + .075, metal, 1)
    m.cutie((0, .60, -.5), (.26, .28, .1), metal, r=.04, luciu=1, os=1); m.cil((0, .60, -.56), .05, .04, "#2A1A14", n=10, rot=(90, 0, 0), os=1)
    return m


def moneda():
    m = Model("")
    m.strung((0, 0, 0), [(.36, -.03), (.38, -.06), (.47, -.06), (.5, -.03), (.5, .03), (.47, .06), (.38, .06), (.36, .03)], "#FFC61A", n=40, rot=(90, 0, 0), luciu=1, unghi=35)
    for z in (-.05,):      # lăbuța
        m.sfera((0, -.09, z), (.15, .12, .035), "#D07E08", n=16, luciu=.6)
        for x, y in ((-.17, .06), (-.065, .15), (.065, .15), (.17, .06)): m.sfera((x, y, z), (.055, .07, .035), "#D07E08", n=12, luciu=.6)
    return m


def diamant():
    m = Model(""); m.strung((0, 0, 0), [(0, -.46), (.42, .10), (.27, .32), (0, .32)], "#8CF2FF", n=8, neted=False, luciu=1, grad="#1E9BEA"); return m


def cheie():
    m = Model(""); c = "#FF9F4D"
    m.tor((0, .23, 0), .17, .075, c, n=28, m=12, rot=(90, 0, 0), luciu=1); m.cil((0, -.15, 0), .07, .56, c, n=16, luciu=1, bizou=.02)
    for y, l in ((-.36, .24), (-.20, .17)): m.cutie((.05 + l / 2, y, 0), (l, .1, .11), c, r=.02, luciu=1)
    return m


def fragment():
    """Piesă de puzzle: două ieșituri, două scobituri."""
    p = []; s = .3
    def latura(a, b, semn):
        dx, dy = b[0] - a[0], b[1] - a[1]; nx, ny = dy, -dx
        p.append(a)
        for i in range(9):
            t = math.radians(220 - (-50 + 280 * i / 8)); cx, h = .5 + .17 * math.cos(t), .13 + .17 * math.sin(t)
            p.append((a[0] + dx * cx + nx * h * semn, a[1] + dy * cx + ny * h * semn))
    c = [(-s, -s), (s, -s), (s, s), (-s, s)]
    for i, q in enumerate((1, 1, -1, -1)): latura(c[i], c[(i + 1) % 4], q)
    m = Model(""); m.placa((0, 0, 0), p, .2, "#B48CFF", r=.02, luciu=.8); return m


def podium():
    """Ecranul Personaje: fundal cu o pată de lumină și un podium cu margine aurie. Personajul stă la y = 0."""
    m = Model(""); a, b = hexa("#0B0B13"), hexa("#4A4180")
    inele = [(0, 1), (1.2, .92), (2.4, .62), (3.8, .28), (5.5, .08), (14, 0)]
    for (r0, k0), (r1, k1) in zip(inele, inele[1:]):
        m.strung((0, 1.1, 6), [(r1, 0), (r0, .0001)], b, n=28, rot=(-90, 0, 0), capace=False, lumina=1, luciu=0,
                 grad=lambda p, n, r0=r0, k0=k0, r1=r1, k1=k1: tuple(x + (y - x) * (k0 + (k1 - k0) * min(1, max(0, (math.hypot(p.x, p.y - 1.1) - r0) / (r1 - r0)))) for x, y in zip(a, b)))
    m.strung((0, 0, 0), [(1.28, -.62), (1.28, -.34), (1.18, -.30)], "#211F38", n=36, capace=False, luciu=.5, unghi=30)
    m.strung((0, 0, 0), [(1.18, -.30), (1.05, -.30), (1.05, -.09)], "#2C2949", n=36, capace=False, luciu=.5, unghi=30)
    m.strung((0, 0, 0), [(1.05, -.09), (1.08, -.05), (1.05, -.01), (0.95, 0)], "#FFC94A", n=36, capace=False, luciu=1, unghi=60, lumina=0)
    m.strung((0, 0, 0), [(0.95, 0), (.55, .0001), (0, .0002)], "#4B4578", n=36, capace=False, luciu=.3, grad=lambda p, n: tuple(x + (y - x) * min(1, math.hypot(p.x, p.z) / 0.95) for x, y in zip(hexa("#6B62A8"), hexa("#38335C"))))
    return m


def lista():
    j = dict(raze=48, distanta=.8, tarie=.6, sol=False)
    return [("podium", podium, (), dict(coace=False))] + [(f"cufar_{i}", cufar, (i,), j) for i in range(3)] + [("ic_aur", moneda, (), j), ("ic_diamant", diamant, (), j), ("ic_cheie", cheie, (), j), ("ic_fragment", fragment, (), j)]
