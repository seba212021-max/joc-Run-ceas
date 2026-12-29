"""Piese de construcție care știu să arate în toate cele șase stadii: 0 = ruină, 1 = peticit, 2 = simplu, 3 = îngrijit, 4 = bogat, 5 = la maximum.

Fața dinspre cameră privește spre -z.
"""
import math, random
from trusa import Model, amesteca, hexa, intuneca
from recuzita import fereastra, piatra, tufa

AUR, LEMN, PIATRA, ALB = "#FFC928", "#B9773F", "#A9A2AE", "#FFF6E6"
VECHI = hexa("#8C8078")


def cul(c, n):
    """Culoarea unei piese la nivelul `n`: cenușie în ruină, tot mai vie apoi."""
    c = hexa(c) if isinstance(c, str) else c
    return amesteca(c, VECHI, [.78, .45, .12, 0, 0, 0][n]) if n < 3 else tuple(min(1, x * [1, 1, 1, 1, 1.03, 1.06][n]) for x in c)


def alege(n, *c): return c[min(n, len(c) - 1)]


def moloz(m, p, r=.9, sam=1, c="#8D8590", k=5, lemn=True):
    z = random.Random(sam)
    for i in range(k):
        a = z.uniform(0, 6.3); q = r * z.uniform(.1, 1); m.adauga(piatra(z.uniform(.16, .36), c, sam + i), (p[0] + q * math.cos(a), p[1], p[2] + q * math.sin(a) * .6))
    if lemn: m.cutie((p[0] + r * .3, p[1] + .22, p[2] - .1), (1.3, .1, .2), "#7A6552", rot=(8, 40 + sam * 20, 14), r=0)


def scanduri(m, p, w, h, n=2, c="#8F7357", sam=1, z=.06):
    """Scânduri bătute strâmb peste o deschizătură."""
    r = random.Random(sam)
    for i in range(n): m.cutie((p[0], p[1] - h / 2 + h * (i + .5) / n, p[2] - z), (w * 1.12, .19, .07), c, rot=(0, 0, r.uniform(-14, 14)), r=0)


def corp(m, p, d, n, c, trim=ALB, sam=1, zimti=False, inclin=1.0):
    """Corp de clădire. `p` = mijlocul bazei, `d` = (lățime, înălțime, adâncime)."""
    (x, y, z), (w, h, a) = p, d; r = random.Random(sam); q = cul(c, n)
    m.cutie((x, y + .12, z), (w + .3, .24, a + .3), "#8D8590" if n < 3 else "#C9C0CC", r=.04 if n > 2 else 0)
    if n == 0:
        for i, (px, pz, l, g, o) in enumerate([(-w / 2 + .12, 0, .24, a, .85), (w / 2 - .12, .1 * a, .24, a * .8, .55), (0, a / 2 - .12, w, .24, .7)]):
            k = 3
            for j in range(k):
                hh = h * o * r.uniform(.45, 1); f = (j + .5) / k - .5
                m.cutie((x + px + (f * l if l > 1 else 0), y + hh / 2, z + pz + (f * g if g > 1 else 0)), (l / (k if l > 1 else 1), hh, g / (k if g > 1 else 1)), intuneca(q, r.uniform(.85, 1.05)), r=0, conic=.96)
        for s in (-1, 1): hh = h * r.uniform(.2, .5); m.cutie((x + s * w * .36, y + hh / 2, z - a / 2 + .12), (w * .28, hh, .24), q, r=0)
        moloz(m, (x, y + .2, z - a * .1), w * .32, sam); return
    m.cutie((x, y + h / 2, z), (w, h, a), q, r=.05, conic=inclin, grad=intuneca(q, .8), sub=(1, 2, 1))
    f = z - a / 2 - .03
    if n == 1:
        for i in range(3): m.cutie((x + r.uniform(-.36, .36) * w, y + h * (.25 + .27 * i), f), (w * .3, .24, .08), "#8F7357", rot=(0, 0, r.uniform(-9, 9)), r=0)
    if n >= 3:
        for sx in (-1, 1):
            m.cutie((x + sx * (w / 2 - .02) * (1 + inclin) / 2, y + h / 2, z - a / 2 + .02), (.26, h, .26), trim, r=.03)
    if n >= 4: m.cutie((x, y + h - .1, z), (w * inclin + .3, .26, a * inclin + .3), trim, r=.04)
    if n >= 5: m.cutie((x, y + h - .34, z), (w * inclin + .12, .14, a * inclin + .12), AUR, r=0, luciu=1)
    if zimti and n >= 2:
        k = max(3, int(w / .8))
        for i in range(k):
            m.cutie((x - w / 2 + w * (i + .5) / k, y + h + .18, z - a / 2 + .15), (w / k * .55, .38, .3), trim if n > 2 else q, r=0)


def acoperis(m, p, w, d, h, n, c, sam=1, horn=False):
    """Două ape cu coama pe x; panta din față se vede toată. `p` = mijlocul streșinii."""
    x, y, z = p; q = cul(c, n); L = math.hypot(d / 2, h); u = math.degrees(math.atan2(h, d / 2)); r = random.Random(sam)
    lemn = cul("#A8713F", max(1, n))
    if n <= 1:
        k = 5
        for i in range(k):
            xx = x - w / 2 + w * (i + .5) / k
            if n == 0 and i in (1, 4): continue
            for s in (-1, 1): m.cutie((xx, y + h / 2, z + s * d / 4), (.16, .16, L), lemn, rot=(s * u, 0, 0), r=0)
        if n == 0:
            m.cutie((x - w * .15, y + h * .98, z), (w * .55, .16, .16), lemn, rot=(0, 0, -5), r=0)
            for sx in (-1, 1):      # stâlpi ascunși în pereți, ca grinzile să nu plutească deasupra ruinei
                for sz in (-1, 1): m.cutie((x + sx * (w / 2 - .3), y / 2, z + sz * (d / 2 - .75)), (.18, y, .18), lemn, r=0)
            return
        for i in range(6):
            if i in (1, 4): continue
            xx = x - w / 2 + w * (i + .5) / 6; m.cutie((xx, y + h / 2 + .1, z - d / 4 - .05), (w / 6 * .94, .08, L * r.uniform(.72, 1)), intuneca(q, r.uniform(.85, 1.1)), rot=(-u, 0, r.uniform(-3, 3)), r=0)
        m.cutie((x, y + h / 2 + .06, z + d / 4), (w, .08, L), q, rot=(u, 0, 0), r=0); return
    for s in (-1, 1): m.cutie((x, y + h / 2 + .04, z + s * d / 4), (w + .5, .2, L + .3), q, rot=(s * u, 0, 0), r=.04, luciu=.4)
    for s in (-1, 1): m.placa((x + s * (w / 2 - .1), y, z), [(-d / 2, 0), (d / 2, 0), (0, h)], .1, ALB if n > 2 else q, rot=(0, 90, 0))
    if n >= 3:      # rânduri de țigle
        for i in range(4):
            f = (i + .5) / 4; m.cutie((x, y + h * f + .17, z - d / 2 * (1 - f) - .02), (w + .52, .1, L / 4 * .96), amesteca(q, (1, 1, 1), .13 * (i % 2)), rot=(-u - 4, 0, 0), r=0, luciu=.5)
    if n >= 4:
        for s in (-1, 1): m.cutie((x + s * (w / 2 + .24), y + h / 2 + .1, z - d / 4), (.14, .3, L + .4), ALB, rot=(-u, 0, 0), r=0)
    m.cutie((x, y + h + .16, z), (w + .6, .2, .34), AUR if n >= 5 else intuneca(q, .72), r=.05, luciu=1 if n >= 5 else .2)
    if horn:
        m.cutie((x + w * .27, y + h * .95, z + d * .08), (.62, 1.5, .62), "#B5523B" if n > 2 else "#8D7A70", r=0); m.cutie((x + w * .27, y + h * .95 + .75, z + d * .08), (.8, .18, .8), ALB if n > 2 else "#9A8E88", r=0)
    if n >= 5:
        for s in (-1, 1): stea(m, (x + s * (w / 2 + .2), y + h + .6, z), .3)


def con(m, p, r, h, n, c, k=10):
    """Acoperiș țuguiat. `p` = mijlocul streșinii."""
    x, y, z = p; q = cul(c, n)
    if n == 0:
        for i in range(6):
            if i in (2, 5): continue
            a = i * math.pi / 3; m.tub([(x + r * math.cos(a), y, z + r * math.sin(a)), (x, y + h * .85, z)], .07, "#7F6650", n=4)
        return
    if n == 1:
        m.strung((x, y, z), [(r, 0), (.05, h)], q, n=k, neted=False, grad=intuneca(q, .7)); m.cutie((x - r * .35, y + h * .3, z - r * .62), (.5, .1, .7), "#8F7357", rot=(-50, 10, 12), r=0); return
    m.strung((x, y, z), [(r * .9, -.06), (r * 1.12, 0), (r * .62, h * .42), (r * .28, h * .74), (.03, h)], q, n=k + 2, grad=intuneca(q, .7), luciu=.45)
    if n >= 3:
        for f, rr in ((.0, 1.13), (.42, .64)): m.tor((x, y + h * f + .02, z), r * rr, .07, ALB if n < 5 else AUR, n=k + 2, m=4, luciu=.8)
    if n >= 4: m.sfera((x, y + h, z), .14, AUR, n=7, m=4, luciu=1)
    if n >= 5: steag(m, (x, y + h, z), 1.1)


def turn(m, p, r, h, n, c, r2=None, benzi=None, k=12, trim=ALB, sam=1):
    """Turn rotund. `benzi` = a doua culoare, în dungi."""
    x, y, z = p; q = cul(c, n); r2 = r2 or r * .86; g = random.Random(sam)
    m.cil((x, y + .15, z), r * 1.15, .3, "#8D8590" if n < 3 else "#C9C0CC", n=k)
    if n == 0:
        m.cil((x, y + h * .19, z), r, h * .38, q, r2=r * .95, n=k, grad=intuneca(q, .7))
        for i in range(7):
            a = i * 2 * math.pi / 7; hh = h * g.uniform(.06, .3); m.cutie((x + r * .82 * math.cos(a), y + h * .38 + hh / 2, z + r * .82 * math.sin(a)), (.26, hh, r * .75), intuneca(q, .92), rot=(0, -math.degrees(a), 0), r=0)
        moloz(m, (x + r, y, z - r * .8), .8, sam); return
    s = 6
    if benzi and n >= 2:
        b = cul(benzi, n)
        for i in range(s): a0, a1 = i / s, (i + 1) / s; m.cil((x, y + h * (a0 + a1) / 2, z), r + (r2 - r) * a0, h / s, q if i % 2 else b, r2=r + (r2 - r) * a1, n=k)
    else: m.cil((x, y + h / 2, z), r, h, q, r2=r2, n=k, grad=intuneca(q, .74), sub=2)
    if n == 1:
        for i in range(3): m.cutie((x + (-.3, .35, 0)[i] * r, y + h * (.25 + .25 * i), z - r * .96), (r * .8, .2, .1), "#8F7357", rot=(0, 0, (8, -10, 4)[i]), r=0)
    if n >= 3: m.tor((x, y + .34, z), r * 1.02, .1, trim, n=k, m=4)
    if n >= 4: m.cil((x, y + h - .12, z), r2 * 1.18, .24, trim, n=k)
    if n >= 5: m.tor((x, y + h - .32, z), r2 * 1.06, .07, AUR, n=k, m=4, luciu=1)


def usa(m, p, w, h, n, c="#2F7DD1", rama=ALB):
    """Ușă pe un perete care privește spre -z. `p` = mijlocul pragului."""
    x, y, z = p
    if n == 0: m.panou((x, y + h / 2, z - .02), w, h, "#2E2735", "-z"); scanduri(m, (x, y + h / 2, z), w, h, 3, sam=3); return
    q = cul(c, n); m.cutie((x, y + h / 2, z - .02), (w + .26, h + .2, .12), cul(rama, max(2, n)) if n > 1 else "#8F7357", r=0)
    m.cutie((x, y + h / 2 - .03, z - .1), (w, h - .06, .1), q, r=.03, luciu=.5)
    m.sfera((x + w * .32, y + h * .47, z - .19), .07, AUR if n > 1 else "#6B6470", n=6, m=3, luciu=1)
    if n >= 2: m.cutie((x, y + .1, z - .45), (w + .6, .2, .8), "#CFC3B4", r=.03)
    if n >= 3: m.panou((x, y + h * .72, z - .16), w * .55, h * .26, "#FFE9A0", "-z", lumina=.7)
    if n >= 4:
        m.cutie((x, y + h + .22, z - .42), (w + .8, .14, .95), c, rot=(-14, 0, 0), r=.03)
        for s in (-1, 1): m.sfera((x + s * (w / 2 + .34), y + h * .8, z - .2), .13, "#FFE27A", n=7, m=4, lumina=1)
    if n >= 5: stea(m, (x, y + h + .62, z - .2), .28)


def geam(m, p, w, h, n, c="#FF7A3D", flori="#FF5C8A"):
    x, y, z = p
    if n == 0: scanduri(m, (x, y, z), w, h, 2, sam=int(x * 7) + 5); m.cutie((x, y, z - .02), (.12, h * 1.2, .06), "#7F6650", rot=(0, 0, 50), r=0); return
    if n == 1: m.panou((x, y, z - .02), w + .2, h + .2, "#8F7357", "-z"); m.panou((x, y, z - .05), w, h, "#6F8794", "-z"); m.cutie((x, y, z - .07), (.08, h, .05), "#8F7357", r=0); return
    fereastra(m, (x, y, z), w, h, "-z", lumina=[0, 0, .2, .35, .5, .75][n], sticla="#9FE0FF" if n < 5 else "#FFE58A", glaf=flori if n >= 4 else None)
    if n >= 3:
        for s in (-1, 1): m.cutie((x + s * (w / 2 + .24), y, z - .07), (.3, h + .1, .08), c, r=0)


def stea(m, p, r, c=AUR, rot=0):
    m.placa(p, [(r * (1 if i % 2 == 0 else .46) * math.sin(math.pi * i / 5 + rot), r * (1 if i % 2 == 0 else .46) * math.cos(math.pi * i / 5 + rot)) for i in range(10)], r * .35, c, luciu=1, lumina=.35)


def steag(m, p, h=1.3, c="#FF4F5E"):
    x, y, z = p; m.cil((x, y + h / 2, z), .04, h, "#FFF6E6", n=5)
    m.placa((x + .36, y + h - .24, z), [(-.34, .22), (.36, .04), (-.34, -.2)], .04, c, luciu=.3)


def podea(m, x0, x1, z0, z1, y, n, c=LEMN, piloni=True, sam=1):
    """Pardoseală din scânduri pe z, cu piloni."""
    r = random.Random(sam); q = cul(c, n); k = max(3, int((x1 - x0) / (.55 if n < 3 else .8)))
    for i in range(k):
        if n == 0 and r.random() < .4: continue
        m.cutie((x0 + (x1 - x0) * (i + .5) / k, y - .07, (z0 + z1) / 2), ((x1 - x0) / k * .93, .14, (z1 - z0) * (r.uniform(.7, 1) if n < 2 else 1)), intuneca(q, .9 + .13 * (i % 2)), rot=(0, r.uniform(-4, 4) if n < 2 else 0, 0), r=0)
    if piloni and y > .4:
        for x in (x0 + .2, x1 - .2):
            for z in (z0 + .2, z1 - .2): m.cil((x, y / 2 - .05, z), .11, y, intuneca(q, .75), n=6)
    if n >= 3: m.cutie(((x0 + x1) / 2, y - .1, z0 - .04), (x1 - x0 + .1, .24, .1), ALB if n < 5 else AUR, r=0, luciu=.6)


def balustrada(m, a, b, y, n, h=.7, c=ALB):
    """Între punctele (x, z) `a` și `b`."""
    q = cul(c, n); dx, dz = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dz); u = -math.degrees(math.atan2(dz, dx)); k = max(2, int(l / .8))
    for i in range(k + 1):
        if n == 0 and i % 2: continue
        m.cutie((a[0] + dx * i / k, y + h / 2, a[1] + dz * i / k), (.1, h * (1 if n or i % 3 else .6), .1), q, r=0)
    if n: m.cutie(((a[0] + b[0]) / 2, y + h, (a[1] + b[1]) / 2), (l + .16, .1, .14), q if n < 5 else AUR, rot=(0, u, 0), r=0, luciu=.6)


def scara(m, p, w, k, n, c="#CFC3B4", pas=(.24, .36)):
    """`k` trepte care urcă spre +z, de la `p`."""
    x, y, z = p; q = cul(c, n)
    for i in range(k):
        if n == 0 and i % 3 == 1: moloz(m, (x + w * .2, y + pas[0] * i, z + pas[1] * i), .4, i + 3, k=2, lemn=False); continue
        m.cutie((x, y + pas[0] * (i + 1) / 2, z + pas[1] * (i + .5)), (w * (1 if n else .75), pas[0] * (i + 1), pas[1]), intuneca(q, 1 - .07 * (i % 2)), r=.02 if n > 2 else 0)


def ghirlanda(m, a, b, n=7, cade=.5, cul=("#FF5C5C", "#FFD21F", "#5CD6FF", "#8BE04A")):
    """Beculețe pe un fir între două puncte."""
    P = [tuple(a[j] + (b[j] - a[j]) * i / n - (cade * 4 * (i / n) * (1 - i / n) if j == 1 else 0) for j in range(3)) for i in range(n + 1)]
    m.tub(P, .02, "#4A4458", n=3)
    for i, p in enumerate(P[1:-1]): m.sfera((p[0], p[1] - .1, p[2]), .1, cul[i % len(cul)], n=6, m=3, lumina=.9)


def flori(m, x0, x1, z0, z1, k, sam=1, c=("#FF5C8A", "#FFD21F", "#FFFFFF", "#B45CFF"), r=.13, tulpina="#3FA83A"):
    z = random.Random(sam)
    for i in range(k):
        p = (z.uniform(x0, x1), z.uniform(.28, .46), z.uniform(z0, z1)); m.cil((p[0], p[1] / 2, p[2]), .03, p[1], tulpina, n=3); m.sfera(p, r, c[i % len(c)], n=6, m=3, lumina=.25)


def buruieni(m, p, k=4, sam=1, c="#7E8C4A"):
    z = random.Random(sam)
    for i in range(k): m.strung((p[0] + z.uniform(-.6, .6), p[1], p[2] + z.uniform(-.4, .4)), [(.12, 0), (.02, z.uniform(.35, .7))], c, n=4)


def lampa(m, p, n, h=1.7, c="#4A4F63", lum="#FFE27A"):
    x, y, z = p
    if n == 0: m.cil((x, y + h * .3, z), .07, h * .6, "#7A7480", n=5, rot=(0, 0, 14)); return
    m.cil((x, y + h / 2, z), .06, h, cul(c, n), n=5); m.cutie((x, y + h + .14, z), (.3, .34, .3), lum if n > 1 else "#7D7A70", r=.04, lumina=[0, 0, .6, .8, 1, 1][n], conic=1.2); m.strung((x, y + h + .32, z), [(.26, 0), (.03, .2)], cul(c, n) if n < 5 else AUR, n=5, luciu=.7)
