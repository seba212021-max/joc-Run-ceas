"""Obiecte de decor refolosite în mai multe lumi. Toate se construiesc în jurul originii și se pun cu `adauga`."""
import math, random
from trusa import Model, amesteca, aproape, hexa, intuneca
from personaje import simetric


def copac(cul="#4FBF3A", trunchi="#8A5A33", h=4.2, r=1.35, forme=3, sam=1):
    m = Model(""); z = random.Random(sam)
    m.cil((0, h * .27, 0), .2, h * .55, trunchi, r2=.13, n=7)
    if not aproape(): forme = 1; r *= 1.2
    for i in range(forme):
        a = i * 2.2 + sam
        m.sfera((.55 * r * math.cos(a) * (forme > 1), h * .72 + (i % 2) * .5, .55 * r * math.sin(a) * (forme > 1)), r * z.uniform(.85, 1.1), cul, n=8, m=5, grad=intuneca(hexa(cul), .55), luciu=.15)
    return m


def tufa(cul="#3FA83A", r=.55, flori=None, sam=1):
    m = Model("")
    for i in range(2 if aproape() else 1): m.sfera((i * r * .9, r * .45, (i % 2) * .2), r * (1 - .15 * i), cul, n=8, m=5, taie=-.4, grad=intuneca(hexa(cul), .55), luciu=.1)
    if flori and aproape():
        z = random.Random(sam)
        for i in range(4): a, e = z.uniform(0, 6.3), z.uniform(.5, 1.2); m.sfera((r * math.cos(a) * math.cos(e), r * .45 + r * math.sin(e), r * math.sin(a) * math.cos(e)),   .1, flori, n=4, m=2, lumina=.3)
    return m


def fereastra(m, p, w, h, spre="x", rama="#FFFFFF", sticla="#9FE0FF", lumina=.35, glaf=None):
    """Fereastră pe un perete: `spre` = axa spre care privește („x” sau „-z”)."""
    x = spre == "x"; q = lambda d, y=0: (p[0] + d, p[1] + y, p[2]) if x else (p[0], p[1] + y, p[2] - d)
    if aproape(): m.panou(q(.03), w + .24, h + .24, rama, spre)
    m.panou(q(.07), w, h, sticla, spre, lumina=lumina, grad=amesteca(hexa(sticla), (1, 1, 1), .5))
    if aproape():
        m.panou(q(.1), .08, h, rama, spre)
        if glaf: m.cutie(q(.16, -h / 2 - .1), (.28, .2, w + .3) if x else (w + .3, .2, .28), glaf, r=0)


def casa(perete="#FFD9A0", acop="#E4572E", usa="#2F7DD1", w=5.5, d=6.5, h=3.6, etaj=False, flori="#FF5C8A"):
    """Casă cu acoperiș în două ape; fațada privește spre +x."""
    m = Model(""); H = h * (1.65 if etaj else 1)
    m.cutie((0, .2, 0), (w + .3, .4, d + .3), "#B9A999", r=0)
    m.cutie((0, H / 2 + .2, 0), (w, H, d), perete, r=.06, grad=intuneca(hexa(perete), .82), sub=(1, 2, 2))
    # acoperișul: prismă cu coama pe z
    s = .55; ap = 2.1
    for q in (-1, 1): m.cutie((q * (w / 4 + s / 4), H + .2 + ap / 2 - .1, 0), (math.hypot(w / 2 + s, ap), .26, d + 1.1), acop, rot=(0, 0, -q * math.degrees(math.atan2(ap, w / 2 + s * .6))), r=.05, luciu=.4)
    m.placa((0, H + .2, 0), [(-w / 2, 0), (w / 2, 0), (0, ap * .93)], d - .02, perete)
    if aproape(): m.cutie((0, H + ap + .16, 0), (.36, .2, d + 1.1), intuneca(hexa(acop), .75), r=0)
    m.cutie((-w * .2, H + ap + .1, d * .22), (.7, 1.5, .7), "#B5523B", r=0)
    if aproape(): m.cutie((-w * .2, H + ap + .85, d * .22), (.85, .2, .85), "#F1E4D2", r=0)
    x = w / 2 + .03
    m.panou((x + .02, 1.35, 0), 1.2, 2.15, "#FFFFFF"); m.panou((x + .07, 1.3, 0), .95, 2.0, usa, luciu=.6)
    if aproape():
        m.sfera((x + .14, 1.3, .32), .06, "#FFD54A", n=5, m=3, luciu=1); m.cutie((x + .55, .2, 0), (1.0, .36, 1.6), "#CDBFB0", r=0)
        m.cutie((x + .5, 2.62, 0), (1.2, .14, 1.7), acop, rot=(0, 0, -12), r=0)
    for q in (-1, 1):
        fereastra(m, (x, 1.75, q * d * .32), 1.1, 1.15, glaf=flori)
        if etaj: fereastra(m, (x, 4.6, q * d * .27), 1.1, 1.2, glaf=flori)
    fereastra(m, (0, 1.85, -d / 2 - .03), 1.5, 1.25, spre="-z", glaf=flori)
    if etaj: fereastra(m, (0, 4.7, -d / 2 - .03), 1.5, 1.3, spre="-z")
    return m


def bloc(perete="#FF9F6B", w=5, d=8, h=8, copertina="#E63950", firma="#FFFFFF", etaje=2, sticla="#9FE0FF", lumina=.35):
    """Clădire de stradă cu magazin la parter; fațada privește spre +x."""
    m = Model(""); m.cutie((0, h / 2, 0), (w, h, d), perete, r=.08, grad=intuneca(hexa(perete), .8), sub=(1, 3, 2)); x = w / 2 + .03
    m.cutie((0, h + .15, 0), (w + .5, .4, d + .5), "#FFF3DF", r=.08)
    m.panou((x + .02, 1.5, 0), d * .86, 2.5, "#FFF3DF"); fereastra(m, (x + .06, 1.5, -d * .18), d * .42, 1.9, sticla=sticla, lumina=lumina); m.panou((x + .08, 1.25, d * .27), 1.2, 2.2, copertina, luciu=.6)
    n = 6 if aproape() else 1
    for i in range(n): m.cutie((x + .65, 3.05, -d * .43 + d * .86 * (i + .5) / n), (1.5, .16, d * .86 / n), copertina if i % 2 == 0 else "#FFFFFF", rot=(0, 0, -20), r=0)
    m.cutie((x + .1, 3.75, 0), (.2, .7, d * .6), firma, r=.05, lumina=.4)
    for e in range(etaje):
        for q in (-1, 0, 1): fereastra(m, (x, 5.0 + e * 2.3, q * d * .29), 1.15, 1.4, sticla=sticla, lumina=lumina)
        fereastra(m, (0, 5.0 + e * 2.3, -d / 2 - .03), 1.4, 1.4, spre="-z", sticla=sticla, lumina=lumina)
    return m


def felinar(c="#3C4663", h=4.2, lumina="#FFF2B8"):
    m = Model(""); m.cil((0, .2, 0), .17, .4, c, n=7); m.cil((0, h / 2, 0), .07, h, c, n=6)
    m.cil((0, h + .08, 0), .24, .12, c, r2=.12, n=7); m.sfera((0, h - .12, 0), .2, lumina, n=7, m=4, lumina=1); return m


def gard(l=6, h=.85, c="#FFFFFF", n=None):
    """Gard de lemn de-a lungul lui z."""
    m = Model(""); n = n or (int(l / .56) if aproape() else 0)
    for y in (.32, .66): m.cutie((0, y * h / .85, 0), (.07, .1, l), c, r=0)
    for i in range(n): m.cutie((.05, h / 2, -l / 2 + l * (i + .5) / n), (.06, h, .2), c, r=0, conic=.8)
    return m


def banca(c="#C97B3E"):
    m = Model("")
    m.cutie((0, .48, 0), (.6, .1, 1.7), c, r=.03); m.cutie((-.3, .85, 0), (.09, .45, 1.7), c, rot=(0, 0, 10), r=.03)
    for q in (-.6, .6): m.cutie((0, .24, q), (.5, .48, .1), "#4A4F63", r=0)
    return m


def masina(c="#FF4F4F", tip=0):
    """Mașină de 4,2 m; spatele este la z = 0, fața la z = 4,2."""
    m = Model("")
    m.cutie((0, .62, 2.1), (1.72, .62, 4.2), c, r=.16, seg=2, luciu=.9, grad=intuneca(hexa(c), .7))
    m.cutie((0, 1.2, 1.9 if tip == 0 else 1.7), (1.5, .72, 2.1 if tip == 0 else 2.9), "#BDEBFF", r=.18, conic=.82, luciu=1, grad="#4B7EA8")
    m.cutie((0, 1.56, 1.9 if tip == 0 else 1.7), (1.26, .12, 1.7 if tip == 0 else 2.4), c, r=.05, luciu=.9)
    for z in (.85, 3.35):
        for s in (-1, 1):
            m.cil((s * .76, .36, z), .36, .26, "#2B2A38", n=10, rot=(0, 0, 90))
            if aproape(): m.cil((s * .87, .36, z), .19, .1, "#E8EBF5", n=8, rot=(0, 0, 90), luciu=1)
    for s in (-1, 1):
        m.cutie((s * .6, .72, .0), (.34, .2, .08), "#FF2B2B", r=0, lumina=.7); m.cutie((s * .6, .7, 4.2), (.36, .24, .08), "#FFF8D0", r=0, lumina=1)
    m.cutie((0, .42, .0), (1.6, .18, .14), "#E8EBF5", r=.03); m.cutie((0, .42, 4.2), (1.6, .18, .14), "#E8EBF5", r=.03)
    return m


def con():
    m = Model(""); m.cutie((0, .04, 0), (.5, .08, .5), "#FF6A1A", r=.02); m.strung((0, 0, 0), [(.2, .06), (.13, .32), (.12, .34), (.08, .55), (.04, .72)], "#FF6A1A", n=8); m.cil((0, .36, 0), .135, .16, "#FFFFFF", r2=.098, n=8); return m


def piatra(r=.6, c="#8D93A6", sam=1, turtit=.75):
    m = Model(""); z = random.Random(sam)
    m.sfera((0, r * turtit * .6, 0), (r * z.uniform(.9, 1.2), r * turtit, r * z.uniform(.85, 1.15)), c, n=7, m=5, rot=(z.uniform(-15, 15), z.uniform(0, 90), z.uniform(-15, 15)), neted=False, grad=intuneca(hexa(c), .65), luciu=.1); return m


def brad(c="#2F9A58", h=4.5, r=1.35, zapada=None, trunchi="#7A4E2C"):
    m = Model(""); m.cil((0, h * .1, 0), .17, h * .22, trunchi, n=5, capace=False); k = 3 if aproape() else 2
    for i in range(k):
        f = i / k; rr = r * (1 - f * .62); y = h * (.2 + f * .62); hh = h * .42
        m.strung((0, y, 0), [(rr * .25, 0), (rr, -.05), (rr * .5, hh * .5), (.001, hh)] if aproape() else [(rr, -.05), (.001, hh)], c, n=8, capace=aproape() and i == 0, grad=intuneca(hexa(c), .55), luciu=.1)
        if zapada: m.strung((0, y, 0), [(rr * .74, hh * .24), (rr * .51, hh * .5), (.02, hh * 1.03)], zapada, n=9, capace=False)
    return m


def palmier(h=5, c="#3FB54A", trunchi="#B98549", sam=1):
    m = Model(""); z = random.Random(sam); inc = z.uniform(.5, 1.1)
    p = [(inc * (k / 4) ** 2, h * k / 4, 0) for k in range(5)]; m.tub(p, [.24, .19, .16, .14, .12], trunchi, n=7, grad=intuneca(hexa(trunchi), .7))
    x, y, _ = p[-1]; nf = 7 if aproape() else 5
    for i in range(nf):
        a = 2 * math.pi * i / nf + sam; ca, sa = math.cos(a), math.sin(a); l = 2.0
        pt = [(0, .05), (.5, .35), (1.1, .25), (1.7, -.25), (2.05, -.85)]
        m.tub([(x + ca * q, y + w, sa * q) for q, w in pt], [.1, .3, .34, .22, .03], c, n=3, grad=intuneca(hexa(c), .6))
    if aproape():
        for i in range(3): m.sfera((x + .2 * math.cos(i * 2.1), y - .15, .2 * math.sin(i * 2.1)), .15, "#7A4B2A", n=6, m=4)
    return m


def cutie_postala(c="#E63950"):
    m = Model(""); m.cil((0, .5, 0), .06, 1.0, "#8A5A33", n=5); m.cutie((0, 1.15, 0), (.36, .34, .56), c, r=.08, luciu=.6); return m


def butoi(c="#B9713A"):
    m = Model(""); m.strung((0, 0, 0), [(.3, 0), (.38, .3), (.38, .55), (.3, .85)], c, n=9, grad=intuneca(hexa(c), .7))
    for y in (.18, .67): m.tor((0, y, 0), .345, .03, "#5B6377", n=9, m=4)
    return m


def lada(l=.9, c="#C98B4A"):
    m = Model(""); m.cutie((0, l / 2, 0), (l, l, l), intuneca(hexa(c), .85), r=0)
    for s in (-1, 1):
        for q in (-1, 1): m.cutie((s * l * .46, l / 2, q * l * .46), (l * .14, l * 1.03, l * .14), c, r=0); m.cutie((0, l / 2 + s * l * .46, q * l * .46), (l * 1.03, l * .14, l * .14), c, r=0)
    return m
