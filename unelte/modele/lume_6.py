"""Lumea 7 – Vulcanul: câmpuri de lavă, apoi drumul prin forjă. Lava acoperă benzi, pietrele cad din cer."""
from drumuri import *

LAVA, LAVA2, BAZ = "#FF7A1A", "#FFC23A", ["#5A3E54", "#4A3248", "#6A4A5E"]


def coloana(h=3.5, r=.55, i=0):
    """Mănunchi de coloane de bazalt, în șase colțuri."""
    m = M("")
    for k in range(5 if aproape() else 3): a = k * 1.26 + i; q = 0 if k == 0 else 1; hh = h * (1 if k == 0 else .45 + .12 * ((k + i) % 4)); m.cil((q * r * 1.55 * math.cos(a), hh / 2, q * r * 1.55 * math.sin(a)), r, hh, BAZ[(k + i) % 3], n=6, neted=False, luciu=.15, grad="#8A3A34")
    return m


def crateras(h=2.6, i=0):
    m = M(""); m.strung((0, 0, 0), [(h * .95, 0), (h * .55, h * .55), (h * .3, h), (h * .22, h * .9)], BAZ[i % 3], n=8, neted=False, grad="#8A3A34", capace=False); m.cil((0, h * .9, 0), h * .23, .06, LAVA2, n=8, lumina=1); m.tub([(0, h * .97, -h * .28), (.1, h * .55, -h * .6), (-.1, h * .04, -h * 1.0)], [.12, .2, .34], LAVA, n=5, lumina=.95); return m


def conducta(m, s, y, x=5.6, c="#8A5A4A"): m.cil((s * x, y, 10), .22, 20, c, n=6, rot=(90, 0, 0), luciu=.8, capace=False); [m.cil((s * x, y, z), .3, .25, "#FFB02E", n=6, rot=(90, 0, 0), luciu=1) for z in (2, 8, 14)]


def drum(v):
    m = M(""); r = random.Random(170 + v); forja = v >= 3
    cale(m, "#6E5468" if not forja else "#6A5A66", 7, margine="#8A6A78" if not forja else "#FFB02E", trotuar="#5E4458" if not forja else "#57464F", c2="#644B5E" if not forja else "#5E4E5A")
    if aproape():       # crăpături care ard
        for k in range(7): x, z = r.uniform(-2.8, 2.8), 1.5 + 2.6 * k; m.placa((x, .012, z), [(-.5, .0), (-.1, .07), (.12, -.02), (.55, .05), (.1, -.08), (-.12, -.01)], .012, LAVA, rot=(90, r.uniform(0, 180), 0), lumina=.8)
    if not forja:
        for s in (-1, 1):
            a, b = sorted((s * 4.9, s * 17)); m.grila(a, b, 0, 20, 5 if aproape() else 3, 6 if aproape() else 3, lambda p, n: amesteca(hexa("#4E3A50"), hexa("#6E5064"), .5 + .5 * math.sin(p.z * .628 + p.x)), y=.1, inalt=lambda x, z: -.55 * math.exp(-((abs(x) - 8.6 - .7 * math.sin(z * .628)) / 1.5) ** 2) + .4 * max(0, abs(x) - 11) / 5, luciu=.1)
            k = 8 if aproape() else 4; pts = [(s * (8.6 + .7 * math.sin(20 * i / k * .628)), 20 * i / k) for i in range(k + 1)]
            for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
                import bmesh; bm = bmesh.new(); q = [(x0 - 1.25, -.12, z0), (x1 - 1.25, -.12, z1), (x1 + 1.25, -.12, z1), (x0 + 1.25, -.12, z0)]; bm.faces.new([bm.verts.new(p) for p in q]); m.bm(bm, LAVA, lumina=.95, neted=False)
                if aproape(): bm = bmesh.new(); q = [(x0 - .35, -.1, z0 + .3), (x0 - .1, -.1, z1 - .4), (x0 + .4, -.1, z1 - .4), (x0 + .3, -.1, z0 + .3)]; bm.faces.new([bm.verts.new(p) for p in q]); m.bm(bm, LAVA2, lumina=1, neted=False)
            m.adauga(coloana(3.6, .55, v), (s * 6.2, 0, [5, 15, 10][v] + 2 * s)); m.adauga(coloana(6, .8, v + 2), (s * 12.0, .2, [13, 6, 17][v] + s)); m.adauga(crateras(3.4, v), (s * 13.6, .2, [5, 14, 8][v] + s)); m.adauga(piatra(.6, BAZ[v], v), (s * 5.7, .1, [16, 3, 18][v] - s)); m.adauga(piatra(.4, BAZ[0], v + 3), (s * 6.1, .1, [11, 9, 2.5][v]))
            if aproape(): m.strung((s * 5.5, .1, [1.5, 12, 6][v]), [(.05, 0), (.2, .16), (.14, .36), (.01, .75)], LAVA2, n=6, lumina=1)
        if v == 1: m.tub([(-7.0, -.3, 6), (-6.4, 3.6, 6), (-3.8, 6.4, 6), (0, 7.4, 6), (3.8, 6.4, 6), (6.4, 3.6, 6), (7.0, -.3, 6)], [1.6, 1.2, 1.0, .9, 1.0, 1.2, 1.6], "#5E4258", n=5, neted=False, grad="#8A3A34"); [m.strung((x, 6.9 - .055 * x * x, 6), [(.005, -.9), (.22, 0)], LAVA, n=5, lumina=.9) for x in (-2.4, .3, 2.1)]
    else:
        teren(m, "#54404E", "#463440", departe=17)
        for s in (-1, 1):
            m.cutie((s * 8.6, 3.2, 10), (4.4, 6.4, 20), "#7A5048", r=0, sub=(1, 2, 3), grad="#4A2C34"); m.cutie((s * 8.4, 6.5, 10), (4.9, .4, 20), "#8A6A78", r=0); conducta(m, s, 4.6, 6.1); aproape() and conducta(m, s, 5.3, 6.0, "#6A7088")
            for k in range(2):
                z = [4, 6, 3][v - 3] + 10 * k
                if (k + v + (s > 0)) % 2: m.cil((s * 6.36, 1.5, z), 1.35, .5, "#A8685A", n=10, rot=(0, 0, 90)); m.cil((s * 6.2, 1.45, z), 1.0, .4, LAVA, n=10, rot=(0, 0, 90), lumina=1); m.cil((s * 6.12, 1.2, z), .6, .4, LAVA2, n=8, rot=(0, 0, 90), lumina=1)
                else: m.cutie((s * 6.32, 2.3, z), (.2, 2.6, 2.4), "#4A2C34", r=0); [m.panou((s * 6.18, 1.5 + .8 * q, z), 2.0, .5, LAVA2, "x", lumina=.8) for q in range(3)] if s < 0 else None; m.cutie((s * 6.2, 2.3, z), (.08, 2.2, .14), "#8A6A78", r=0)
                m.cil((s * 9, 8.6, z + 2), .8, 4.4, "#8A5048", r2=.62, n=8); m.cil((s * 9, 10.8, z + 2), .74, .4, "#FFB02E", n=8); aproape() and [m.sfera((s * 9 + .3 * q, 11.6 + .9 * q, z + 2 + .3 * q), .5 + .22 * q, "#8A7480", n=6, m=4, luciu=0) for q in range(2)]
            m.adauga(butoi("#A8483A"), (s * 5.4, .15, [9, 2, 15][v - 3])); m.adauga(lada(.7, "#8A5A4A"), (s * 5.4, .15, [10, 13, 8][v - 3]))
        z = [10, 13, 7][v - 3]; m.cutie((0, 6.0, z), (13, .5, .7), "#FFB02E", r=0); [m.cutie((-5.2 + 1.3 * k, 6.0, z - .37), (.45, .5, .03), "#2B2433", rot=(0, 0, 25), r=0) for k in range(9 if aproape() else 0)]
        x = [-1.6, 1.8, .2][v - 3]; m.cutie((x, 5.6, z), (.9, .5, .9), "#5B6377", r=.05, luciu=.8); m.cil((x, 5.0, z), .04, 1.0, "#8D93A6", n=4); m.strung((x, 4.05, z), [(.28, 0), (.42, .25), (.42, .5)], "#4A4F63", n=9, luciu=.8); m.cil((x, 4.55, z), .36, .04, LAVA2, n=9, lumina=1)
    return m


def jos0():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .8, .3, .4), (.34, .6, .5), "#8D93A6", r=.05, luciu=.8), m.strung((s * .8, .6, .4), [(.06, 0), (.13, .12), (.01, .45)], LAVA2, n=6, lumina=1))); dungi_sus(m, .46, .2, 1.4, .26); m.cutie((0, .2, .4), (1.4, .14, .14), "#5B6377", r=0, luciu=.8); return m
def inalt0():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .95, 1.35, .4), (.2, 2.7, .24), "#6A5A66", r=.03, luciu=.6), m.cutie((s * .95, .15, .4), (.36, .3, .5), "#FFB02E", r=.03))); m.cil((0, 2.62, .4), .16, 2.2, "#A8685A", n=8, rot=(0, 0, 90), luciu=.8); placuta(m, 1.74, .38); [m.tor((s * .55, 2.36, .4), .09, .03, "#B8C0D8", n=7, m=4, rot=(90, 0, 0), luciu=1) for s in (-1, 1)]; return m
def nicovala():
    m = M(""); m.cutie((0, .4, .8), (1.3, .8, 1.0), "#6A4230", r=.06); m.cutie((0, .98, .8), (.9, .4, .7), "#7A8098", r=.04, luciu=1); m.cutie((0, 1.42, .8), (1.7, .5, .95), "#9AA2BC", r=.07, luciu=1); m.strung((.8, 1.45, .8), [(.24, 0), (.02, .5)], "#9AA2BC", n=7, rot=(0, 0, -90), luciu=1); m.cutie((-.1, 1.74, .8), (.9, .14, .24), LAVA2, r=.02, lumina=1); semn_x(m, .72, .24, .42); return m
def bazalt():
    m = M("")
    for x, z, h, i in ((-.62, .5, 1.5, 0), (0, .45, 1.95, 1), (.62, .5, 1.6, 2), (-.3, 1.0, 2.2, 2), (.34, 1.0, 1.8, 0)): m.cil((x, h / 2, z), .37, h, BAZ[i], n=6, neted=False, luciu=.2); m.cil((x, h + .01, z), .28, .04, LAVA, n=6, lumina=.7)
    semn_x(m, .95, .02, .42); return m
def bolid():
    """Piatră arzândă care cade; originea la bază."""
    m = M(""); m.sfera((0, .85, .9), (.9, .88, .9), "#4A3044", n=9, m=6, neted=False, grad="#C93A1E"); [m.sfera((.62 * math.cos(a), .85 + .5 * math.sin(a * 1.7), .9 - .62 * abs(math.sin(a))), (.3, .22, .24), (LAVA, LAVA2)[k % 2], n=6, m=4, lumina=1) for k, a in enumerate((.4, 1.5, 2.5, 3.6, 5.2))]; m.strung((0, 1.5, .95), [(.6, 0), (.35, .5), (.01, 1.1)], LAVA, n=7, lumina=1); semn_x(m, .85, -.1, .42); return m
def platforma():
    """Cărucior de forjă cu lingouri."""
    m = M(""); m.cutie((0, 1.05, 4), (1.86, 1.2, 7.9), "#8A4A40", r=.05, luciu=.5, grad="#4A2430", sub=(1, 1, 3)); m.cutie((0, 1.66, 4), (1.94, .1, 7.98), "#9AA2BC", r=0, luciu=.7); [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), "#FFC23A", r=0, lumina=.4) for i in range(4)]; [m.cutie((s * .95, 1.05, 1 + 2 * k), (.04, .6, 1.1), LAVA, r=0, lumina=.9) for s in (-1, 1) for k in range(4)]; m.cutie((0, .25, 4), (1.5, .3, 7.4), "#2B2433", r=0); return m
def groapa():
    m = M(""); m.panou((0, .01, .5), 2.0, 1.0, LAVA, "y", lumina=.95); m.panou((0, .016, .02), 2.0, .04, "#5A2A34", "y"); m.panou((0, .016, .98), 2.0, .04, "#5A2A34", "y")
    for x, z, l, w in ((-.5, .3, .6, .1), (.45, .5, .7, .12), (-.3, .75, .5, .09)): m.panou((x, .018, z), l, w, LAVA2, "y", lumina=1)
    for x, z in ((-.7, .55), (.2, .22), (.65, .82)): m.panou((x, .019, z), .3, .1, "#5A2A34", "y")
    return m


def sef():
    """Sfredelul-dragon. Oase: 1 sfredelul din spate, 2 aripile, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.3, -2.3), (0, 3.0, .3), (0, .9, -.4), (0, 3.4, -.6))); C, D = "#C93A2A", "#FFB02E"
    m.strung((0, 2.3, 0), [(.7, -2.2), (1.2, -1.4), (1.45, -.2), (1.3, 1.0), (.8, 1.9)], C, n=12, rot=(90, 0, 0), luciu=1, grad="#6A1A24", neted=True); [m.tor((0, 2.3, z), q, .1, "#4A4F63", n=12, m=4, rot=(90, 0, 0), luciu=1) for z, q in ((-1.3, 1.24), (.2, 1.42))]
    m.sfera((0, 2.9, 2.5), (.75, .6, .9), C, n=10, luciu=1); simetric(lambda s, q: (m.strung((s * .4, 3.3, 2.2), [(.16, 0), (.01, .8)], D, n=6, rot=(20, 0, -s * 25)), m.sfera((s * .45, 3.1, 1.75), .15, "#FFFBD0", n=6, m=4, lumina=1), m.placa((s * 1.1, 3.0, .3), [(0, -.5), (s * 1.7, -.9), (s * 2.6, .5), (s * 1.6, .15), (s * .9, .9), (0, .6)], .1, D, rot=(80, 0, 0), os=2, luciu=.7), m.tub([(s * 1.0, 3.0, .7), (s * 2.0, 3.2, 1.0), (s * 3.6, 3.0, -.1)], [.14, .11, .05], C, n=5, os=2)))
    m.strung((0, 2.3, -2.2), [(.85, 0), (.62, .45), (.6, .47), (.38, .9), (.36, .92), (.02, 1.5)], "#9AA2BC", n=9, rot=(-90, 0, 0), os=1, luciu=1, neted=False); [m.cutie((.55 * math.cos(a), 2.3 + .55 * math.sin(a), -2.55), (.5, .14, .3), D, rot=(0, 25, math.degrees(a)), r=0, os=1, luciu=1) for a in (0, 1.57, 3.14, 4.71)]
    [m.strung((0, 3.65 - .1 * abs(k), .1 - .75 * k), [(.2, 0), (.01, .6)], D, n=4, rot=(-20, 0, 0)) for k in (-2, -1)]; simetric(lambda s, q: m.strung((s * 1.15, 1.5, -1.3), [(.22, -.4), (.3, .3)], "#4A4F63", n=8, rot=(90, 0, 0), luciu=1) or m.strung((s * 1.15, 1.5, -1.65), [(.2, 0), (.01, .9)], LAVA2, n=6, rot=(-90, 0, 0), lumina=1))
    m.cutie((0, .95, -.4), (.95, .16, .95), "#4A4F63", r=.03, os=3); m.sfera((0, .74, -.4), .32, ROSU, n=9, os=3); pilot(m, (0, 3.85, -.75)); return m


def cer():
    def s(m):
        siluete_munti(["#7A2A2E", "#6A2430", "#862E2A"], (18, 34), 15, 11)(m); d = 170; m.strung((0, -8, d), [(46, 0), (22, 34), (11, 56), (8, 54)], "#5E2030", n=10, neted=False); m.cil((0, 47, d), 9.5, 1, "#FFB02E", n=10); m.tub([(0, 48, d - 11), (3, 34, d - 18), (-2, 18, d - 28), (4, 2, d - 42)], [1.6, 2, 3, 5], "#FF7A1A", n=5)
        [m.sfera((q * 5, 56 + 8 * q, d), (9 + 3 * q, 6 + 1.6 * q, 5), "#A84A3E", n=8, m=5) for q in range(3)]
    return comune.cer("#3A1430", "#7A2434", "#8E2A24", siluete=s)


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", nicovala), ("plin_2", bazalt), ("plin_3", bolid), ("groapa", groapa), ("rampa", rampa("#6A5A66", "#A89AAA", "#FFC23A")), ("platforma", platforma)]
