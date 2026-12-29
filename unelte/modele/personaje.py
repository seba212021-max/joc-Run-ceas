"""Cele 10 personaje. Același schelet de 18 oase, dar siluete, proporții și mișcări diferite."""
import math
from trusa import Model, amesteca, hexa, intuneca

OASE = ["corp", "cap", "urecheS", "urecheD", "bratS", "manaS", "bratD", "manaD", "coapsaS", "piciorS", "coapsaD", "piciorD", "coada1", "coada2", "coada3", "spate", "pleoape", "gura"]
O = {n: i for i, n in enumerate(OASE)}


def schelet(**k):
    return [k[n] for n in OASE]


def simetric(f):
    """Cheamă f(semn, sufix) pentru stânga (-1) și dreapta (+1)."""
    f(-1, "S"); f(1, "D")


def ochi(m, x, y, z, r, iris, pleoapa, spre=14, inalt=1.25, alb="#FFFFFF"):
    """Ochi mari, ovali, cu iris, pupilă și strălucire; pleoapele stau pe osul lor (scară 0 = deschis)."""
    def f(s, _):
        px, a = s * x, s * spre
        fata = (math.sin(math.radians(a)), math.cos(math.radians(a)))
        def la(dx, dy, dz): return (px + fata[1] * dx + fata[0] * dz, y + dy, z - fata[0] * dx + fata[1] * dz)
        m.sfera(la(0, 0, 0), (r, r * inalt, r * 0.55), alb, n=12, rot=(0, a, 0), os=O["cap"], luciu=0.6)
        m.sfera(la(-s * r * 0.12, -r * 0.05, r * 0.30), (r * 0.66, r * 0.84, r * 0.36), iris, n=10, rot=(0, a, 0), os=O["cap"], luciu=0.6)
        m.sfera(la(-s * r * 0.14, -r * 0.05, r * 0.44), (r * 0.40, r * 0.55, r * 0.28), "#170B12", n=8, rot=(0, a, 0), os=O["cap"], luciu=0.9)
        m.sfera(la(r * 0.12 - s * r * 0.1, r * 0.35, r * 0.62), (r * 0.2, r * 0.22, r * 0.13), "#FFFFFF", n=6, os=O["cap"], lumina=1)
        m.sfera(la(0, 0, 0), (r * 1.12, r * inalt * 1.1, r * 0.98), pleoapa, n=10, rot=(0, a, 0), os=O["pleoape"])
    simetric(f)


def gura(m, y, z, l, os="gura", limba="#F0566B"):
    """Gura deschisă: se vede doar când osul ei are scară."""
    m.sfera((0, y, z), (l, l * 0.75, l * 0.4), "#5A1524", n=10, os=O[os], luciu=0.1)
    m.sfera((0, y - l * 0.35, z + l * 0.14), (l * 0.6, l * 0.34, l * 0.32), limba, n=8, os=O[os])


def zambet(m, y, z, l, g=0.012, culoare="#3B1D14", sus=0.35):
    """Linia zâmbetului."""
    p = [(l * math.sin(a), y - l * sus * math.cos(a), z - abs(math.sin(a)) * l * 0.28) for a in (math.radians(q) for q in (-80, -45, 0, 45, 80))]
    m.tub(p, [g * 0.6, g, g, g, g * 0.6], culoare, n=5, os=O["cap"], luciu=0)


def mers(m, sold, genunchi, talpa, coapsa, gamba, cul_coapsa, cul_gamba, cul_talpa, laba=(0.12, 0.085, 0.19), n=9):
    """Picioarele: coapsă, gambă, labă rotunjită."""
    def f(s, q):
        h, g, t = [(s * p[0], p[1], p[2]) for p in (sold, genunchi, talpa)]
        m.capsula(h, g, coapsa, (coapsa + gamba) / 2, cul_coapsa, n=n, os=O["coapsa" + q])
        m.capsula(g, (t[0], t[1] + laba[1], t[2]), gamba, gamba * 0.9, cul_gamba, n=n, os=O["picior" + q])
        m.sfera((t[0], t[1], t[2] + laba[2] * 0.35), (laba[0], laba[1] * 1.7, laba[2]), cul_talpa, n=10, taie=0.0, os=O["picior" + q], luciu=0.35)
        m.cil((t[0], t[1] + 0.006, t[2] + laba[2] * 0.35), 1, 0.02, intuneca(hexa(cul_talpa), 0.55), n=10, scara=(laba[0] * 1.02, 1, laba[2] * 1.02), os=O["picior" + q])
    simetric(f)


def brate(m, umar, cot, mana, r1, r2, cul1, cul2, cul_mana, rm=0.085, n=8, deget=True):
    def f(s, q):
        u, c, p = [(s * v[0], v[1], v[2]) for v in (umar, cot, mana)]
        m.capsula(u, c, r1, (r1 + r2) / 2, cul1, n=n, os=O["brat" + q])
        m.capsula(c, p, (r1 + r2) / 2, r2, cul2, n=n, os=O["mana" + q])
        m.sfera(p, rm, cul_mana, n=9, os=O["mana" + q], luciu=0.3)
        if deget: m.sfera((p[0] - s * rm * 0.75, p[1] + rm * 0.35, p[2] + rm * 0.45), rm * 0.45, cul_mana, n=6, os=O["mana" + q])
    simetric(f)


# ---------------------------------------------------------------- 1. Zori
def zori(c):
    p = [dict(blana="#EE5A1E", inchis="#43201A", crem="#FFF0DA", haina="#0FA6A8", dunga="#FFFFFF", rucsac="#2F6FE4", clapa="#FFC928", ochi="#7A3B12"),
         dict(blana="#EE5A1E", inchis="#43201A", crem="#FFF0DA", haina="#C8283C", dunga="#FFFFFF", rucsac="#8A5A36", clapa="#F4E3C2", ochi="#7A3B12"),
         dict(blana="#D94E22", inchis="#1E1A33", crem="#F3E6FF", haina="#2A2358", dunga="#35F0D0", rucsac="#15112E", clapa="#35F0D0", ochi="#19B7A0"),
         dict(blana="#FFC42E", inchis="#8A4B10", crem="#FFF6CF", haina="#B3121F", dunga="#FFE27A", rucsac="#F5A300", clapa="#FFFFFF", ochi="#B3121F")][c]
    b, k, a = p["blana"], p["inchis"], p["crem"]; L = 0.95 if c == 3 else 0.25
    m = Model(f"p0_{c}", schelet(corp=(0, .50, 0), cap=(0, .93, .02), urecheS=(-.27, 1.40, -.02), urecheD=(.27, 1.40, -.02), bratS=(-.23, .86, 0), manaS=(-.35, .69, 0), bratD=(.23, .86, 0), manaD=(.35, .69, 0),
              coapsaS=(-.12, .50, 0), piciorS=(-.135, .28, .01), coapsaD=(.12, .50, 0), piciorD=(.135, .28, .01), coada1=(0, .52, -.19), coada2=(0, .62, -.48), coada3=(0, .84, -.70), spate=(0, .82, -.2), pleoape=(0, 1.2, .3), gura=(0, 1.02, .37)))
    # trunchi cu vestă
    m.strung((0, .47, 0), [(.10, -.06), (.205, -.02), (.245, .08), (.25, .18), (.225, .32), (.175, .42), (.10, .48)], p["haina"], n=14, scara=(1, 1, .84), os=0, grad=intuneca(hexa(p["haina"]), .82), luciu=L)
    m.sfera((0, .67, .135), (.15, .19, .12), a, n=14, os=0)                                   # burta
    m.tor((0, .475, 0), .222, .03, p["dunga"], n=16, m=5, scara=(1, 1, .85), os=0)
    m.tor((0, .885, .0), .15, .045, p["dunga"], n=14, m=6, scara=(1, 1, .9), os=0)               # guler
    # cap
    m.sfera((0, 1.18, .01), (.375, .325, .335), b, n=18, m=10, os=1, luciu=L)
    simetric(lambda s, q: (m.sfera((s * .27, 1.09, .09), (.15, .15, .17), a, n=10, os=1, rot=(0, s * 25, 0)),      # obraji
                           m.sfera((s * .155, 1.375, .225), (.075, .04, .05), a, n=8, os=1, rot=(-30, 0, -s * 14)),     # sprâncene
                           m.tub([(s * .20, 1.13, .285), (s * .235, 1.05, .275), (s * .24, .99, .235)], [.03, .036, .012], amesteca(hexa(b), hexa(k), .55), n=6, os=1)))
    m.sfera((0, 1.075, .27), (.155, .115, .135), a, n=12, os=1)                                     # bot
    m.sfera((0, 1.125, .395), (.052, .038, .035), k, n=9, os=1, luciu=.9)
    zambet(m, 1.055, .392, .07, culoare=k)
    ochi(m, .135, 1.215, .275, .088, p["ochi"], b)
    gura(m, 1.03, .365, .06)
    simetric(lambda s, q: (m.sfera((s * .28, 1.46, -.02), (.125, .135, .062), b, n=11, rot=(0, s * 12, -s * 24), os=O["ureche" + q], luciu=L),
                           m.sfera((s * .283, 1.462, .022), (.085, .095, .045), a, n=9, rot=(0, s * 12, -s * 24), os=O["ureche" + q]),
                           m.sfera((s * .283, 1.455, .045), (.045, .055, .035), k, n=7, rot=(0, s * 12, -s * 24), os=O["ureche" + q])))
    # coada stufoasă, cu inele
    pct = [(0, .52, -.14), (0, .535, -.24), (0, .56, -.34), (0, .61, -.44), (0, .68, -.54), (0, .77, -.63), (0, .88, -.70), (0, .99, -.74), (0, 1.10, -.755), (0, 1.20, -.74), (0, 1.27, -.71)]
    r1, r2 = amesteca(hexa(b), hexa(k), .62), amesteca(hexa(b), hexa(a), .35)
    m.tub(pct, [.04, .085, .125, .15, .163, .166, .16, .145, .118, .075, .015], b, n=13, fete=[b, r1, r1, r2, r1, r1, r2, k, k, k], os_fete=[12, 12, 12, 12, 13, 13, 13, 14, 14, 14], luciu=L)
    # brațe și picioare
    brate(m, (.225, .84, 0), (.34, .69, 0), (.37, .53, .03), .075, .062, p["haina"], k, k, rm=.082)
    mers(m, (.12, .50, 0), (.135, .28, .01), (.135, .02, 0), .105, .08, k, k, p["dunga"] if c != 0 else "#F4F4F8", laba=(.105, .08, .175))
    simetric(lambda s, q: m.tor((s * .135, .125, .0), .075, .024, p["clapa"], n=10, m=5, os=O["picior" + q]))
    # ghiozdanul de curier
    m.cutie((0, .72, -.285), (.36, .36, .20), p["rucsac"], r=.055, seg=2, os=15, luciu=.45)
    m.cutie((0, .845, -.292), (.375, .15, .225), p["clapa"], r=.045, seg=2, os=15, luciu=.45)
    m.cutie((0, .765, -.408), (.07, .06, .03), "#F4F4F8", r=.015, os=15, luciu=.8)
    m.cutie((0, .635, -.392), (.24, .13, .03), intuneca(hexa(p["rucsac"]), .78), r=.02, os=15)
    m.capsula((-.13, .925, -.29), (.13, .925, -.29), .05, .05, "#F6EBD2", n=8, os=15)           # sul de hârtie
    m.tor((.0, .925, -.29), .051, .012, "#D8343F", n=10, m=4, rot=(0, 0, 90), os=15)
    simetric(lambda s, q: m.tub([(s * .13, .91, -.17), (s * .155, .925, -.04), (s * .165, .86, .13), (s * .17, .70, .19), (s * .16, .58, .1)], .026, p["clapa"], n=6, os=0))
    if c == 0:                                                                                   # șapcă de curier, pe spate
        m.sfera((0, 1.31, -.045), (.30, .225, .285), p["haina"], n=14, taie=.05, rot=(-12, 0, 0), os=1, luciu=.35)
        m.sfera((0, 1.40, .235), (.19, .028, .13), p["clapa"], n=12, rot=(-16, 0, 0), os=1, luciu=.4)
        m.sfera((0, 1.545, -.07), .032, p["clapa"], n=7, os=1)
    if c == 1:
        m.strung((0, 1.33, -.05), [(.30, 0), (.27, .1), (.2, .2), (.08, .27), (.01, .28)], p["haina"], n=14, rot=(-12, 0, 0), os=1)
        m.tor((0, 1.335, -.045), .285, .055, "#FFFFFF", n=16, m=7, rot=(-12, 0, 0), os=1, luciu=0)
        m.sfera((0, 1.62, -.12), .075, "#FFFFFF", n=9, os=1, luciu=0)
        m.tor((0, .90, .01), .16, .07, "#FFFFFF", n=14, m=7, scara=(1, 1, .95), os=0, luciu=0)
        m.capsula((.12, .87, .16), (.17, .62, .2), .055, .05, "#FFFFFF", n=7, os=0, luciu=0)
    if c == 2:
        m.sfera((0, 1.29, -.055), (.33, .27, .305), p["haina"], n=14, taie=-.05, rot=(-14, 0, 0), os=1)
        m.tor((0, 1.29, -.05), .325, .02, p["dunga"], n=18, m=4, rot=(-14, 0, 0), os=1, lumina=.9)
        simetric(lambda s, q: m.capsula((s * .1, .56, -.40), (s * .1, .80, -.41), .014, .014, p["dunga"], n=5, os=15, lumina=.9))
    if c == 3:
        m.cil((0, 1.52, -.02), .13, .10, "#FFD84A", r2=.16, n=14, os=1, luciu=1)
        for i in range(6): m.sfera((.155 * math.sin(i * math.pi / 3), 1.60, -.02 + .155 * math.cos(i * math.pi / 3)), .034, ["#E8263B", "#FFFFFF"][i % 2], n=7, os=1, luciu=1)
    return m


from personaje_2 import ALTELE   # noqa: E402  (are nevoie de funcțiile de mai sus)
TOATE = [zori, *ALTELE]
