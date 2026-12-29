"""Locul în care stau clădirile din meniuri: o fâșie de 17 m care se repetă, câte una pentru fiecare lume (l<lume>_scena)."""
import math, random
from trusa import Model, amesteca, hexa, intuneca
from recuzita import *

L2 = 8.52


def sol(m, c, c2=None, luciu=.03):
    """Terenul: în față e plat, în spate urcă ușor."""
    a = hexa(c); b = hexa(c2) if c2 else intuneca(a, .86)
    m.grila(-L2, L2, -9, 26, 10, 14, lambda p, n: amesteca(b, a, .5 + .5 * math.sin(p.z * .8 + 2 * math.sin(p.x * math.pi / 8.52)) * math.cos(p.x * math.pi / 8.52 * 2)), inalt=lambda x, z: .10 * max(0, z - 15), luciu=luciu)


def alee(m, c, c2, lat=1.6):
    """Aleea pe care stă personajul, de-a lungul clădirilor."""
    c, c2 = intuneca(hexa(c), .84), intuneca(hexa(c2), .84); m.banda([-L2 + L2 * i / 4 for i in range(9)], [-lat, lat], .02, lambda i, j: c if i % 2 else c2)


def dealuri(m, c, h=(3.5, 5.5), z=25, k=3, sam=1, jos=None):
    r = random.Random(sam)
    for i in range(k): hh = r.uniform(*h); m.sfera((-L2 + 17.04 * (i + .5) / k, 0, z + r.uniform(-1, 1)), (17.04 / k * .8, hh, 3), c, n=10, m=5, taie=0, grad=jos or intuneca(hexa(c), .75), luciu=0)


def munti(m, c, varf=None, h=(6, 9), z=26, k=3, sam=1, n=6):
    r = random.Random(sam)
    for i in range(k):
        hh = r.uniform(*h); x = -L2 + 17.04 * (i + .5) / k; w = 17.04 / k * .78; m.strung((x, 0, z), [(w, 0), (w * .55, hh * .5), (w * .16, hh * .9), (.05, hh)], c, n=n, rot=(0, r.uniform(0, 60), 0), neted=False, grad=intuneca(hexa(c), .65), luciu=0)
        if varf: m.strung((x, 0, z), [(w * .37, hh * .68), (w * .17, hh * .92), (.03, hh * 1.03)], varf, n=n, neted=False, capace=False, rot=(0, 0, 0), luciu=.2, lumina=0)


def imprastie(m, f, k, z=(17, 24), sam=1):
    r = random.Random(sam)
    for i in range(k): m.adauga(f(i), (-L2 + 17.04 * (i + .5) / k + r.uniform(-.6, .6), .10 * max(0, z[0] - 15), r.uniform(*z)), (0, r.uniform(0, 180), 0), r.uniform(.85, 1.2))


def s0(): m = Model(""); sol(m, "#7AD24A"); alee(m, "#F2DFC4", "#E9D2B2"); dealuri(m, "#5CBF46", sam=2); imprastie(m, lambda i: copac(["#57C83F", "#3FB04A", "#8BD13A"][i % 3], h=4.6, forme=2, sam=i), 5); [m.adauga(gard(5.6, .8), (x, 0, 16), (0, 90, 0)) for x in (-5.7, 0, 5.7)]; return m
def s1():
    m = Model(""); sol(m, "#3A3568", "#2E2A58", .3); alee(m, "#4F4888", "#443E78"); r = random.Random(3); m.banda([-L2, L2], [-1.72, -1.6], .03, lambda i, j: "#FF3FA8", lumina=.8); m.banda([-L2, L2], [1.6, 1.72], .03, lambda i, j: "#2FE6FF", lumina=.8)
    for i in range(6):
        h = r.uniform(7, 14); x = -7.1 + 2.84 * i; z = r.uniform(19, 24); m.cutie((x, h / 2, z), (2.5, h, 2.4), ("#4A3F96", "#5A3A8C", "#35509A")[i % 3], r=0, grad="#241E50"); c = ("#FFE14A", "#2FE6FF", "#FF7AC8")[i % 3]
        [m.panou((x + (a - 1) * .7, 1.4 + 1.5 * b, z - 1.22), .42, .7, c, "-z", lumina=.8) for a in range(3) for b in range(int(h / 1.5) - 1) if r.random() < .6]; m.cutie((x, h + .1, z), (2.5, .14, 2.4), ("#FF3FA8", "#2FE6FF")[i % 2], r=0, lumina=.8)
    return m
def s2(): m = Model(""); sol(m, "#FFE3A0", "#F2CC84"); alee(m, "#E0AE74", "#D4A068"); m.banda([-L2, L2], [16, 60], .35, lambda i, j: "#35C4E8", luciu=.8, lumina=.1); m.banda([-L2, L2], [15.2, 16.2], .37, lambda i, j: "#FFFFFF"); imprastie(m, lambda i: palmier(5 + i % 2, sam=i), 4, (12.5, 14.5), 2); dealuri(m, "#4FBF6A", (1.6, 3.2), 48, 2, 4); return m
def s3(): m = Model(""); sol(m, "#5CA83F", "#4A8F36"); alee(m, "#B98B5A", "#A87C4E"); dealuri(m, "#3A8A44", (4, 6), sam=6); imprastie(m, lambda i: brad(["#2F9A58", "#3FA84A", "#278A50"][i % 3], 6.5, 1.7), 7, (16, 23), 3); [m.adauga(tufa("#3FA83A", .6, "#FF8A5C" if i % 2 else None, i), (-7.5 + 3.4 * i, 0, 15.2)) for i in range(5)]; return m
def s4():
    m = Model(""); sol(m, "#F0A860", "#DE9450"); alee(m, "#C97B4A", "#BC7044"); r = random.Random(4)
    for i in range(4): h = r.uniform(4.5, 9); x = -6.4 + 4.26 * i; [m.cil((x, h * (j + .5) / 4, 23 + (i % 2) * 2), 2.3 - .22 * j, h / 4 + .02, ("#D8663A", "#E88A50", "#C9563A", "#F0A060")[(i + j) % 4], n=8, r2=2.15 - .22 * j, neted=False, luciu=0) for j in range(4)]
    import cladiri; imprastie(m, lambda i: cladiri.cactus(1.6 + .5 * (i % 3)), 4, (15.5, 18), 5); [m.adauga(piatra(.6, "#D8764A", i), (-5 + 5 * i, 0, 15.5)) for i in range(3)]; return m
def s5(): m = Model(""); sol(m, "#D2E2F4", "#B4CEEA", .4); alee(m, "#A4C4E4", "#98BADC"); munti(m, "#7FA8D8", "#FFFFFF", sam=5); imprastie(m, lambda i: brad("#2F8A78", 5, 1.4, zapada="#FFFFFF"), 6, (16, 21), 6); return m
def s6():
    m = Model(""); sol(m, "#6B5266", "#584456"); alee(m, "#8A6E80", "#7E6474"); munti(m, "#5E4058", None, (6, 10), sam=7, k=3); m.strung((0, 0, 27), [(6, 0), (3, 6), (1.5, 9.5), (1.2, 9.3)], "#4E3450", n=9, neted=False, luciu=0, grad="#7A3A40"); m.cil((0, 9.5, 27), 1.35, .2, "#FF8A2A", n=9, lumina=1); m.tub([(0, 9.4, 25.6), (.5, 6, 23.8), (-.3, 3, 22.2), (.4, .8, 20.6)], [.3, .35, .45, .7], "#FF7A1A", n=5, lumina=.9)
    [m.adauga(piatra(.7 + .3 * (i % 2), "#4A3650", i), (-7 + 3.6 * i, 0, 16)) for i in range(5)]; m.banda([-L2, L2], [18.2, 19.4], .5, lambda i, j: "#FF7A1A", lumina=.85); return m
def s7(): m = Model(""); sol(m, "#5FB04A", "#4C983E"); alee(m, "#D8C08A", "#CBB27C"); dealuri(m, "#3A9A50", (5, 7.5), sam=8); imprastie(m, lambda i: palmier(6.5 + i % 2, "#2FA85A", "#8A6A42", i), 5, (16, 20), 7); imprastie(m, lambda i: copac(["#3FA84A", "#2F9A50"][i % 2], h=6, r=2, forme=2, sam=i), 4, (20, 23), 8); [m.adauga(tufa("#4FBF4A", .7, "#FF5C8A" if i % 2 else "#FFB02E", i), (-7 + 3.5 * i, 0, 15.2)) for i in range(5)]; return m
def s8():
    import cladiri_2; m = Model(""); m.banda([-L2 + L2 * i / 4 for i in range(9)], [-1.7, 1.7], .02, lambda i, j: "#D8C6A4" if i % 2 else "#CCB892"); m.cutie((0, -.2, 0), (17.04, .4, 3.4), "#B8A27C", r=0); r = random.Random(8)
    m.grila(-L2, L2, -9, 26, 8, 8, lambda p, n: amesteca(hexa("#B4C6EC"), hexa("#D8E2F8"), .5 + .5 * math.sin(p.x * math.pi / 4.26 + p.z)), y=-.35, inalt=lambda x, z: .22 * math.sin(x * math.pi / 4.26) * math.cos(z * .9), luciu=0)
    [cladiri_2.norisor(m, (-7 + 3.5 * i, .1 + .5 * (i % 2), 16 + 2.5 * (i % 2)), 1.6, 4, i) for i in range(5)]; [cladiri_2.norisor(m, (-5 + 5.4 * i, 7 + 1.6 * (i % 2), 26), 1.5, 4, i + 9) for i in range(3)]; return m
def s9():
    m = Model(""); sol(m, "#8A90B8", "#767CA6", .3); alee(m, "#A2ACD2", "#949EC6"); r = random.Random(9); [m.banda([-L2, L2], [z, z + .1], .03, lambda i, j: "#4FE8FF", lumina=1) for z in (-1.72, 1.62)]
    [(m.tor((x, .02 + .1 * max(0, z - 15), z), q, .16, "#A8AED0", n=12, m=4, luciu=0), m.cil((x, .03 + .1 * max(0, z - 15), z), q * .95, .03, "#5E6490", n=12, luciu=0)) for x, z, q in ((-5.5, 16.5, 1.3), (1.5, 18.5, 1.8), (6.4, 15.8, .8), (-6.3, -4.5, .9), (5.4, -5.2, 1.1))]; munti(m, "#6E74A0", None, (2.5, 4.5), sam=10, k=4, n=5); return m


def lista(): return [(f"l{i}_scena", f, (), dict(raze=24, distanta=2.0, tarie=.55, det=.65)) for i, f in enumerate((s0, s1, s2, s3, s4, s5, s6, s7, s8, s9))] + [("schela", schela, (), dict(raze=24, distanta=1))]


def schela():
    """Schela din fața unei părți în lucru: 3 m lățime, 3 m înălțime."""
    m = Model(""); [m.cil((x, 1.5, z), .06, 3.0, "#FFB02E", n=5) for x in (-1.4, 0, 1.4) for z in (0, .7)]
    for y in (1.0, 2.1): m.cutie((0, y, .35), (3.0, .08, .8), "#C98B4F", r=0); m.cutie((0, y + .5, 0), (2.9, .06, .06), "#FFB02E", r=0)
    for a, b in ((-1.4, 0), (0, 1.4)): m.cutie(((a + b) / 2, .5, 0), (1.72, .05, .05), "#FFB02E", rot=(0, 0, 35 if a < 0 else -35), r=0)
    m.cutie((-.6, 1.22, .4), (.5, .34, .4), "#D8464A", r=.03); m.cil((.7, 1.2, .3), .17, .32, "#5CB8FF", n=8); m.cutie((.4, 2.24, .35), (.8, .2, .4), "#C96A4A", r=0); return m
