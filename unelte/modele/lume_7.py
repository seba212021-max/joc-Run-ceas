"""Lumea 8 – Templul din junglă: ruine printre liane, apoi galeria cu torțe. Țepi cu ritm și uși care cad."""
from drumuri import *
from cladiri_2 import jaguar

PIA, PIA2, JAD, AUR = "#E2CE96", "#C9B27A", "#2FBF9A", "#FFC928"


def coloana(h=5, rupta=False, c=PIA):
    m = M(""); m.cutie((0, .25, 0), (1.3, .5, 1.3), PIA2, r=.03); k = 4 if aproape() else 2
    for i in range(k): m.cil((0, .5 + h * (i + .5) / k, 0), .46, h / k - .03, c if i % 2 else intuneca(hexa(c), .93), n=8, grad="#A8925E")
    if not rupta: m.cutie((0, h + .7, 0), (1.35, .4, 1.35), PIA2, r=.03); m.cutie((0, h + .3, -.5), (.6, .5, .3), JAD, r=0)
    else: m.sfera((0, h + .5, 0), (.5, .22, .5), "#5CA84A", n=7, m=4)
    return m


def cap_piatra():
    """Cap uriaș de piatră, prietenos, cu fața spre jucător (-z)."""
    m = M(""); m.cutie((0, 1.6, 0), (2.2, 3.0, 2.0), "#B8AC8E", r=.2, seg=1, grad="#7A7458"); m.cutie((0, 3.2, 0), (2.5, .5, 2.2), "#A89C7C", r=.08); m.cutie((0, 1.7, -1.1), (.5, .9, .4), "#C6BA9C", r=.08); m.cutie((0, .85, -1.02), (1.2, .22, .2), "#6A6248", r=.03)
    for s in (-1, 1): m.cutie((s * .55, 2.2, -1.02), (.5, .32, .12), "#5A5440", r=.03); m.sfera((s * .55, 2.2, -1.06), .13, JAD, n=6, m=4, lumina=.9); m.cutie((s * 1.2, 1.7, 0), (.3, 1.2, .7), "#A89C7C", r=.05)
    m.sfera((.3, 3.45, .1), (1.2, .35, 1.0), "#5CA84A", n=8, m=4); return m


def liana(m, x, y, z, l, sam=0):
    m.tub([(x, y, z), (x + .15, y - l * .5, z), (x, y - l, z)], .05, "#3F8A3A", n=3)
    if aproape(): [m.placa((x + (.16 if k % 2 else -.1), y - l * (k + 1) / 4, z), [(-.18, 0), (0, .12), (.18, 0), (0, -.12)], .03, "#5CBF4A", rot=(0, 0, 40 * (1 if k % 2 else -1))) for k in range(3)]


def torta(m, x, z, y=2.3, s=1): m.cutie((x, y, z), (.24, .5, .24), "#8A5A33", r=0, conic=1.5); m.strung((x, y + .25, z), [(.12, 0), (.2, .16), (.1, .4), (.01, .7)], "#FF9A2E", n=6, lumina=1); aproape() and m.strung((x, y + .25, z - .06), [(.07, 0), (.11, .14), (.01, .4)], "#FFF0A0", n=5, lumina=1)


def drum(v):
    m = M(""); r = random.Random(190 + v)
    cale(m, "#D9C48C", 10 if aproape() else 5, margine="#B8A06A", trotuar="#A8C060" if v < 3 else "#C2AC74", c2="#CAB47C"); aproape() and [m.banda([-3.2, 3.2], [z, z + .06], .012, lambda i, j: "#A08A58") for z in range(0, 20, 2)]; [m.banda([s - .05, s + .05], [0, 20], .014, lambda i, j: "#A08A58") for s in (-1, 1)]
    if v < 3:
        teren(m, "#57A83E", "#3F8A34", inalt=lambda x, z: .6 * max(0, abs(x) - 7) / 5 * (1 + .5 * math.sin(z * .628 + x)))
        for s in (-1, 1):
            m.adauga(palmier(6.5 + r.random(), "#2FA85A", "#8A6A42", v + s), (s * 7.2, .1, [4, 13, 8.5][v] + 2 * s)); m.adauga(copac("#2F9A50", "#6A4A2C", 8, 2.9, 2, v), (s * 11.5, .5, [12, 5, 16][v] + s)); (aproape() or s > 0) and m.adauga(copac("#3FAE4A", "#6A4A2C", 6.6, 2.4, 2, v + 3), (s * 10.6, .4, [2, 15.5, 6.5][v] - s))
            m.adauga(coloana([4.4, 3, 5][v], (v + (s > 0)) % 2 == 0), (s * 5.7, .1, [9, 17, 2.5][v] + s)); m.adauga(tufa("#3FA83A", .8, "#FF5C8A" if s > 0 else "#FFB02E", v), (s * 5.7, .1, [14, 8, 12][v])); m.adauga(tufa("#58B83E", .55, "#B45CFF", v + 1), (s * 6.6, .1, [18, 2, 16][v]))
        m.adauga(cap_piatra(), ([-8.0, 7.8, -7.8][v], .2, [15.5, 11, 13][v]), (0, [-25, 25, -25][v], 0))
        if v == 1: [m.cutie((s * 4.5, 2.7, 5), (.9, 5.4, .9), PIA2, r=.03, grad="#8A7A50") for s in (-1, 1)]; m.cutie((0, 5.7, 5), (10.4, .9, 1.2), PIA, r=.04); m.cutie((0, 6.35, 5), (6, .5, 1.0), PIA2, r=.03); m.cil((0, 5.75, 4.36), .5, .12, AUR, n=10, rot=(90, 0, 0), luciu=1); [liana(m, x, 5.3, 4.5, 1.4 + .5 * abs(x) % 1) for x in (-3.4, 3.1)]
    else:           # galeria: ziduri cu torțe, statui și acoperiș deschis
        for s in (-1, 1):
            m.cutie((s * 6.6, 2.6, 10), (1.4, 5.2, 20), PIA2, r=0, sub=(1, 2, 4), grad="#8A7A50"); m.cutie((s * 6.4, 5.4, 10), (2.0, .5, 20), PIA, r=0); m.cutie((s * 5.86, 1.0, 10), (.14, .36, 20), JAD, r=0); aproape() and [m.panou((s * 5.84, 4.3, 1.25 + 2.5 * k), 1.2, .7, (AUR, "#D8503A")[k % 2], "x") for k in range(8)]
            for k in range(2): z = [2.5, 5, 3.5][v - 3] + 10 * k; m.adauga(coloana(4.6), (s * 5.3, .1, z)); torta(m, s * 5.7, z + 5, 2.4)
            m.adauga(copac("#2F9A50", "#6A4A2C", 9, 3, 2, v), (s * 11, 0, 5 + 5 * (v - 3) + s)); m.adauga(palmier(8, "#3FB05A", "#8A6A42", v + s), (s * 9.4, 0, 13 - 3 * (v - 3)))
        z = [2.5, 15, 13.5][v - 3]; m.cutie((0, 6.0, z), (12.2, .8, 1.2), PIA, r=.04); m.cutie((0, 6.6, z), (7, .45, 1.0), PIA2, r=.03); m.placa((0, 6.0, z - .64), [(-.7, -.3), (.7, -.3), (.5, .3), (0, .5), (-.5, .3)], .1, JAD, luciu=.8); [m.sfera((s * .28, 6.05, z - .72), .1, AUR, n=6, m=4, lumina=.6) for s in (-1, 1)]; [liana(m, x, 5.6, z - .3, 1.3) for x in (-2.8, 3.6)]
        if v == 4: [m.adauga(jaguar(5), (s * 5.2, .16, 10), (0, 0, 0), .55) for s in (-1, 1)] if aproape() else None
    return m


def jos0():
    m = M(""); m.cutie((0, .16, .4), (1.8, .32, .5), PIA2, r=.03); simetric(lambda s, q: (m.cutie((s * .8, .5, .4), (.24, .75, .4), PIA, r=.03), m.cutie((s * .8, .92, .4), (.32, .12, .46), JAD, r=0))); dungi_sus(m, .56, .28, 1.36, .24); return m
def inalt0():
    m = M(""); simetric(lambda s, q: (m.cutie((s * .95, 1.3, .4), (.22, 2.6, .4), PIA, r=.03, grad="#A8925E"), m.cutie((s * .95, .14, .4), (.36, .28, .54), PIA2, r=0))); m.cutie((0, 2.72, .4), (2.3, .34, .5), PIA2, r=.03); m.cil((0, 2.72, .13), .14, .06, AUR, n=8, rot=(90, 0, 0), luciu=1); placuta(m, 1.76, .36); [liana(m, x, 2.55, .3, .5) for x in (-.8, .82)]; return m
def bloc_x():
    m = M(""); m.cutie((0, .55, .85), (1.72, 1.1, 1.5), PIA, r=.05, grad="#A8925E"); m.cutie((0, 1.45, .85), (1.4, .7, 1.2), PIA2, r=.05); m.cutie((0, 1.85, .85), (1.5, .16, 1.3), JAD, r=0); [m.cutie((s * .74, .98, .09), (.18, .18, .04), AUR, r=0) for s in (-1, 1)]; semn_x(m, .62, .05, .42); return m
def idol():
    m = M(""); m.adauga(cap_piatra(), (0, 0, .85), (0, 0, 0), (.72, .6, .7)); semn_x(m, .5, .02, .36); return m
def tepi():
    """Placă cu țepi care ies ritmic."""
    m = M(""); m.cutie((0, .03, .5), (1.86, .06, 1.0), "#8A7A50", r=0); [m.cutie((0, .065, z), (1.86, .02, .09), GALBEN, r=0, lumina=.5) for z in (.05, .95)]
    for x in (-.66, -.22, .22, .66):
        for z in (.3, .7): m.strung((x, .05, z), [(.16, 0), (.12, .3), (.005, .85)], "#E8ECF6", n=5, neted=False, luciu=1, grad="#8D93A6"); m.strung((x, .5, z), [(.1, 0), (.005, .36)], GALBEN, n=5, neted=False, lumina=.4) if z < .5 else None
    return m
def usa_x():
    m = M(""); m.cutie((0, 1.5, .5), (1.94, 3.0, .7), PIA2, r=.04, grad="#8A7A50"); m.cutie((0, 2.75, .12), (1.7, .22, .08), JAD, r=0); m.cutie((0, .25, .12), (1.7, .22, .08), JAD, r=0); [m.cutie((s * .78, 1.5, .12), (.16, 2.2, .08), AUR, r=0, luciu=1) for s in (-1, 1)]; semn_x(m, 1.35, .1, .56); return m
def usa_jos():
    """Ușa rămasă întredeschisă: pe aici se alunecă."""
    m = M(""); m.cutie((0, 2.15, .5), (1.94, 1.9, .7), PIA2, r=.04); m.cutie((0, 2.95, .12), (1.7, .2, .08), JAD, r=0); m.cutie((0, 1.95, .1), (1.7, .9, .1), ALBASTRU, r=.03, lumina=.15); semn_jos(m, 1.95, .03); [m.strung((x, 1.2, .5), [(.005, -.12), (.12, 0)], "#E8ECF6", n=4, neted=False, luciu=1) for x in (-.7, -.35, 0, .35, .7)]; return m
def platforma():
    m = M(""); m.cutie((0, .8, 4), (1.86, 1.5, 7.9), PIA2, r=.05, grad="#8A7A50", sub=(1, 1, 4)); m.cutie((0, 1.64, 4), (1.96, .14, 7.98), PIA, r=0); [m.cutie((0, 1.72, 1 + 2 * i), (1.2, .02, .4), JAD, r=0) for i in range(4)]; [m.cutie((s * .94, .95, 1 + 2 * k), (.05, .7, 1.1), (JAD, "#D8503A")[k % 2], r=0) for s in (-1, 1) for k in range(4)]; return m


def sef():
    """Idolul zburător. Oase: 1 discul solar, 2 mâinile, 3 trapa, 4 pilotul."""
    m = M("", oase_sef(2.2, (0, 2.6, -1.75), (0, 2.3, 0), (0, .9, -.3), (0, 4.2, -.2)))
    m.cutie((0, 1.2, 0), (2.4, .7, 2.4), PIA2, r=.08, grad="#8A7A50"); m.cutie((0, 2.5, 0), (2.9, 2.2, 2.6), PIA, r=.14, grad="#B8A06A"); m.cutie((0, 3.75, 0), (3.2, .5, 2.8), JAD, r=.08, luciu=.8); m.cutie((0, 4.1, 0), (2.2, .35, 2.0), AUR, r=.05, luciu=1); [m.placa((x, 4.7 - .35 * abs(x), .9), [(-.2, -.5), (.2, -.5), (.12, .4), (0, .7), (-.12, .4)], .1, c, rot=(0, 0, -x * 22), luciu=.5) for x, c in ((-1.3, "#2F9AE8"), (-.65, "#E8343A"), (0, AUR), (.65, "#E8343A"), (1.3, "#2F9AE8"))]
    m.cil((0, 2.6, -1.5), 1.1, .3, "#8A7A50", n=14, rot=(90, 0, 0)); m.cil((0, 2.6, -1.7), .7, .16, AUR, n=12, rot=(90, 0, 0), os=1, luciu=1); [m.strung((.72 * math.cos(a), 2.6 + .72 * math.sin(a), -1.7), [(.18, 0), (.01, .42)], AUR, n=4, rot=(0, 0, math.degrees(a) - 90), os=1, luciu=1) for a in [math.pi / 4 * k for k in range(8)]]; m.sfera((0, 2.6, -1.8), .3, JAD, n=9, os=1, lumina=.8)
    simetric(lambda s, q: (m.cutie((s * 2.3, 2.1, -.3), (.9, 1.1, 1.0), PIA2, r=.12, os=2), [m.cutie((s * (2.05 + .28 * k), 1.45, -.5), (.22, .5, .5), PIA, r=.05, os=2) for k in range(3)], m.cutie((s * 2.3, 2.75, -.3), (1.1, .2, 1.2), JAD, r=0, os=2), m.strung((s * .8, .95, .6), [(.01, -1.0), (.3, -.35), (.22, 0)], "#5CFFC8", n=7, lumina=1), m.strung((s * .8, .95, -.8), [(.01, -1.0), (.3, -.35), (.22, 0)], "#5CFFC8", n=7, lumina=1)))
    m.cutie((0, .95, -.3), (.95, .16, .95), "#8A7A50", r=.03, os=3); m.sfera((0, .74, -.3), .3, ROSU, n=9, os=3); pilot(m, (0, 4.75, -.45)); return m


def cer():
    def s(m):
        siluete_dealuri(["#7FC08A", "#94CE9A", "#6EB47E"], (18, 32), (15, 22), 15, 12)(m); a = math.radians(13); d = 170
        for k in range(6): w = 78 - 12 * k; m.cutie((d * math.sin(a), 6 + 8 * k, d * math.cos(a)), (w, 8, 4), ["#C9B878", "#B4A266"][k % 2], rot=(0, 13, 0), r=0)
        m.cutie((d * math.sin(a), 54, d * math.cos(a)), (11, 9, 4), "#E0C060", rot=(0, 13, 0), r=0)
    return comune.cer("#3FA8C8", "#9ADCC8", "#BFE6C0", siluete=s, nori=[(-26, 32, 8), (-4, 41, 9)], soare=("#FFF9CC", -14, 33, 10))


OBIECTE = [("jos_0", jos0), ("inalt_0", inalt0), ("plin_0", bloc_x), ("plin_2", idol), ("jos_1", tepi), ("plin_4", usa_x), ("inalt_4", usa_jos), ("rampa", rampa("#A8925E", "#E2CE96", "#2FBF9A")), ("platforma", platforma)]
