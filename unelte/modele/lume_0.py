"""Lumea 1 – Cartierul: case colorate și grădini, apoi strada cu magazine."""
import math, random
from trusa import Model, amesteca, aproape, hexa, intuneca
from personaje import simetric
import comune
from comune import GALBEN, ALBASTRU, ROSU, dungi_sus, semn_jos, semn_x, stalpi, _glif
from recuzita import *

IARBA, DRUM, TROTUAR = "#6FCF45", "#7C7A92", "#F2DFC4"


def sosea(m, drum=DRUM, linie="#FFFFFF", bordura="#FFF6E6", trotuar=TROTUAR, lat=4.9, rand=2):
    """Drum pe 3 benzi (20 m), borduri și trotuare."""
    d0, d1 = hexa(drum), intuneca(hexa(drum), .955); z = [i * rand for i in range(20 // rand + 1)]
    m.banda([-3.2, -1.07, -.93, .93, 1.07, 3.2], z, 0, lambda i, j: linie if i in (1, 3) and j % 2 else d0 if j % 2 else d1)
    n = 5 if aproape() else 2; zt = [20 * i / n for i in range(n + 1)]; t0, t1 = hexa(trotuar), intuneca(hexa(trotuar), .93)
    for s in (-1, 1):
        x = [s * 3.2, s * 3.21, s * 3.5, s * lat] if s > 0 else [-lat, -3.5, -3.21, -3.2]
        m.banda(x, zt, lambda x: 0 if abs(x) < 3.205 else .16, lambda i, j: (bordura if (i == 1 or (i == 0 if s > 0 else i == 2)) else t0 if j % 2 else t1))


def pajiste(m, cul=IARBA, lat=4.9, departe=17, inalt=None, y=.12):
    c, c2 = hexa(cul), intuneca(hexa(cul), .86); nx, nz = (5, 6) if aproape() else (2, 3)
    h = inalt or (lambda x, z: .25 * max(0, abs(x) - 9) / 8 * (1 + .6 * math.sin(z * .628 + x)))
    for a, b in ((-departe, -lat), (lat, departe)): m.grila(a, b, 0, 20, nx, nz, lambda p, n: amesteca(c2, c, .5 + .5 * math.sin(p.z * .628) * math.cos(p.x * .7)), y=y, inalt=h, luciu=.02)


def drum(v):
    m = Model(""); r = random.Random(40 + v); sosea(m); pajiste(m)
    pereti = ["#FFE08A", "#FF9E8A", "#9ADBE8", "#FFC2D8", "#C9E88A", "#D9C2FF"]; acop = ["#E4502A", "#3D6FD1", "#A8403A", "#2FA58A", "#8A4FC7", "#E8842A"]
    if v < 3:       # case cu grădini
        for s in (-1, 1):
            i = v * 2 + (s > 0)
            c = casa(pereti[i % 6], acop[(i * 5 + 1) % 6], ["#2F7DD1", "#E63950", "#2FA58A"][i % 3], w=5.2, d=6.4, h=3.3, etaj=(i % 3 == 0), flori=["#FF5C8A", "#FFD21F", "#B45CFF"][i % 3])
            z0 = [6.5, 5.5, 8][v] if s < 0 else [13, 7.5, 12.5][v]
            m.adauga(c, (s * 10.2, .15, z0), scara=(-s, 1, 1))
            zg = z0; g = gard(5.6, c=["#FFFFFF", "#FFF0D0"][i % 2])
            for q in (-1, 1): m.adauga(g, (s * 5.6, .12, zg + q * 4.0), scara=(-s, 1, 1))
            m.banda(sorted([s * 5.0, s * 7.4]), [zg - .8, zg + .8], .19, lambda i, j: "#E9C9A0")
            altz = (zg + 10) % 20; altz = min(17.5, max(2.5, altz))
            m.adauga(copac(["#57C83F", "#3FB04A", "#8BD13A"][i % 3], h=r.uniform(3.8, 5), sam=i), (s * 8.2, .1, altz))
            m.adauga(copac("#3FA84A", h=5.6, r=1.7, sam=i + 7), (s * 14.5, .2, (zg + 7) % 18 + 1))
            for k in range(3): m.adauga(tufa(["#3FA83A", "#58B83E"][k % 2], .5, ["#FF5C8A", "#FFF0F6", "#FFD21F"][(k + i) % 3], k + i), (s * r.uniform(6.2, 7.2), .1, zg + (-2.6, 2.2, 3.4)[k]))
            m.adauga(cutie_postala(["#E63950", "#2F7DD1"][i % 2]), (s * 5.25, .15, zg - 1.3))
            m.adauga(felinar(), (s * 4.55, .15, (zg + 9.2) % 19 + .4))
    else:           # strada cu magazine
        for s in (-1, 1):
            for k in range(2):
                i = v * 4 + k * 2 + (s > 0)
                m.adauga(bloc(pereti[(i * 5 + 2) % 6], w=5, d=8.6, h=[7.4, 9.4, 5.6][i % 3], etaje=[1, 2, 0][i % 3], copertina=["#E63950", "#2F8CD8", "#2FA85A", "#F08A24"][i % 4], firma=["#FFE45A", "#FFFFFF", "#FFB3D0"][i % 3]), (s * 9.0, .1, 5 + 10 * k), scara=(-s, 1, 1))
            m.adauga(felinar("#2F5D50"), (s * 4.5, .15, 10)); m.adauga(banca(), (s * 5.6, .16, 14.5 if s > 0 else 4), scara=(-s, 1, 1))
            m.adauga(copac("#57C83F", h=3.6, r=.95, sam=v), (s * 5.4, .15, 9.0 if s < 0 else 1.5)); m.cil((s * 5.4, .3, 9.0 if s < 0 else 1.5), .5, .45, "#C96A3E", r2=.6, n=8)
            if v == 4: m.adauga(lada(.8), (s * 6.1, .15, 16.8)); m.adauga(lada(.6, "#D9A05A"), (s * 5.8, .15, 17.7))
    return m


# --- obstacole: partea dinspre jucător este la z = 0 -------------------------------------
def gard_jos():
    """Barieră de șantier: sari."""
    m = Model("")
    simetric(lambda s, q: (m.cutie((s * .72, .32, .35), (.12, .64, .12), "#FFFFFF", r=.02), m.cutie((s * .72, .05, .35), (.18, .1, .75), "#4A4F63", r=.03), m.sfera((s * .72, .74, .35), .11, "#FFB01F", n=7, m=4, lumina=1)))
    dungi_sus(m, .52, .27, 1.72, .22); dungi_sus(m, .22, .27, 1.72, .16); return m


def bara_inalta():
    """Rufe întinse pe sfoară, cu tăbliță albastră: aluneci."""
    m = Model(""); stalpi(m, "#F0F2FA", 2.75)
    m.cutie((0, 1.72, .4), (1.76, .95, .12), ALBASTRU, r=.05, luciu=.6, lumina=.15); semn_jos(m, 1.72, .32)
    m.cutie((0, 2.45, .4), (1.9, .34, .2), "#FFFFFF", r=.05); m.cutie((0, 1.2, .4), (1.76, .1, .16), "#FFFFFF", r=.03); return m


def tomberon():
    m = Model(""); m.cutie((0, .82, .8), (1.62, 1.3, 1.4), "#D83A3A", r=.09, luciu=.6, grad="#8E1F2E")
    m.cutie((0, 1.56, .8), (1.72, .22, 1.5), "#FF5A4A", r=.08, luciu=.7); semn_x(m, .85, .06, .4)
    simetric(lambda s, q: (m.cil((s * .6, .13, .25), .13, .16, "#2B2A38", n=7, rot=(0, 0, 90)), m.cutie((s * .87, 1.0, .8), (.12, .12, .8), "#F2F4FA", r=.02))); return m


def zid_lazi():
    m = Model("")
    for x, y, z, l in ((-.42, 0, .5, .82), (.42, 0, .5, .82), (0, .82, .5, .82), (-.42, 0, 1.25, .7), (.42, 0, 1.25, .7)): m.adauga(lada(l), (x, y, z))
    m.sfera((0, 1.72, .5), (.3, .22, .3), "#FF3B3B", n=9, m=5); semn_x(m, .82, .04, .38); return m


def masina_vine():
    m = Model(""); a = masina("#FF3B3B", 1); m.adauga(a, (0, 0, 4.2), (0, 180, 0)); m.cutie((0, 1.78, 2.4), (.7, .2, .3), "#FFFFFF", r=.05, lumina=.8); return m


def rampa():
    """Rampa din fața platformei: 4 m, urcă la 1,7 m. Originea este la baza ei."""
    m = Model("")
    m.bm(_pana(4, 1.7, .95), "#FFB02E", neted=False, luciu=.4, grad=lambda p, n: hexa("#FFC94A") if n.y > .5 else hexa("#C26A1E"))
    for i in range(3):
        z = .7 + i * 1.05; y = z / 4 * 1.7
        for s in (-1, 1): m.cutie((s * .32, y + .03, z + .1), (.75, .03, .2), "#FFFFFF", rot=(-23, -s * 30, 0), r=0, lumina=.7)
    return m


def _pana(l, h, w):
    import bmesh
    bm = bmesh.new(); v = [bm.verts.new(p) for p in ((-w, 0, 0), (w, 0, 0), (-w, 0, l), (w, 0, l), (-w, h, l), (w, h, l))]
    for f in ((0, 4, 5, 1), (0, 2, 4), (1, 5, 3), (2, 3, 5, 4), (0, 1, 3, 2)): bm.faces.new([v[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); return bm


def platforma():
    """Modul de 8 m: remorcă pe care se aleargă, la 1,7 m."""
    m = Model("")
    m.cutie((0, 1.02, 4), (1.86, 1.36, 7.9), "#35B5E5", r=.07, luciu=.7, grad="#1F6FA8", sub=(1, 1, 3))
    m.cutie((0, 1.66, 4), (1.94, .1, 7.98), "#B4C8DA", r=.03, sub=(1, 1, 3))
    for i in range(4): m.cutie((0, 1.72, 1 + 2 * i), (1.3, .02, .5), "#FFC94A", r=0)
    for z in (1.4, 6.6): simetric(lambda s, q: m.cil((s * .78, .34, z), .34, .3, "#2B2A38", n=9, rot=(0, 0, 90)))
    simetric(lambda s, q: m.cutie((s * .95, 1.0, 4), (.04, .5, 5.2), "#FFFFFF", r=0)); return m


def sef():
    """Dirijabilul lui Ciordilă, văzut din spate. Oase: 0 corp, 1 elicea, 2 cârma, 3 trapa, 4 pilotul."""
    m = Model("", [(0, 2.2, 0), (0, 3.9, -3.55), (0, 3.9, -2.6), (0, .9, -.6), (0, 1.75, -1.1)])
    P, D = "#7A3FC7", "#FFC928"
    m.strung((0, 3.9, 0), [(.25, -3.3), (.95, -2.7), (1.65, -1.4), (1.9, 0), (1.75, 1.4), (1.1, 2.7), (.2, 3.4)], P, n=16, rot=(90, 0, 0), luciu=.9, grad=lambda p, n: hexa("#9A5CE8") if p.y > 4.2 else hexa("#5B2A9E"))
    for z in (-1.7, 0, 1.6): m.tor((0, 3.9, z), 1.62 if z else 1.92, .07, D, n=18, m=4, rot=(90, 0, 0), luciu=1)
    for a in range(4):
        c, s = math.cos(a * math.pi / 2), math.sin(a * math.pi / 2)
        m.cutie((c * 1.25, 3.9 + s * 1.25, -2.75), (1.4 if a % 2 == 0 else .12, .12 if a % 2 == 0 else 1.4, 1.0), ROSU, r=.05, luciu=.7, os=2 if a % 2 else 0)
    m.cil((0, 3.9, -3.35), .16, .5, D, n=8, rot=(90, 0, 0), os=1, luciu=1)
    for a in (0, 90): m.cutie((0, 3.9, -3.55), (2.1, .26, .06), "#F2F4FA", rot=(0, 0, a), r=.03, os=1)
    m.cutie((0, 1.45, .2), (1.5, 1.0, 3.0), "#8A4B2A", r=.16, seg=2, luciu=.4, grad="#5A2C18"); m.cutie((0, 1.98, .2), (1.66, .14, 3.2), D, r=.05, luciu=1)
    simetric(lambda s, q: (m.cil((s * .6, 2.35, 1.1), .035, .9, "#D7DAE6", n=4), m.cil((s * .6, 2.35, -.9), .035, .9, "#D7DAE6", n=4), m.strung((s * .8, 1.5, .3), [(.2, -.05), (.2, .05)], "#FFF2B8", n=9, rot=(0, 0, 90), lumina=1)))
    m.cutie((0, .92, -.4), (1.0, .14, 1.0), "#2B2433", r=.03, os=3); m.sfera((0, .75, -.4), .32, "#E0243C", n=9, os=3, luciu=1)
    pilot(m, 4, (0, 2.0, -1.05)); return m


def pilot(m, os, p, k=.62):
    """Capul și aripile lui Ciordilă, la bordul vehiculului; se întoarce spre jucător."""
    N, M = "#23233F", "#E8A93A"; x, y, z = p
    m.sfera((x, y + .1 * k, z), (.5 * k, .55 * k, .45 * k), N, n=10, os=os, luciu=.8); m.sfera((x, y + .75 * k, z), .42 * k, N, n=11, os=os, luciu=.8)
    m.strung((x, y + .68 * k, z - .52 * k), [(.15 * k, -.2 * k), (.09 * k, .05 * k), (.01, .4 * k)], M, n=7, rot=(-98, 0, 0), os=os, luciu=.9)
    for s in (-1, 1):
        m.cil((x + s * .19 * k, y + .84 * k, z - .3 * k), .16 * k, .16 * k, M, n=10, rot=(90, 0, 0), os=os, luciu=1); m.sfera((x + s * .19 * k, y + .84 * k, z - .37 * k), (.12 * k, .12 * k, .05 * k), "#FFFFFF", n=8, os=os, lumina=.7)
        m.sfera((x + s * .17 * k, y + .83 * k, z - .41 * k), (.055 * k, .07 * k, .03 * k), "#D61F3A", n=6, os=os, lumina=.7); m.capsula((x + s * .45 * k, y + .3 * k, z), (x + s * .95 * k, y + .75 * k, z - .1 * k), .12 * k, .07 * k, "#2C6BD8", n=6, os=os)


def cer():
    def siluete(m):
        r = random.Random(2)
        for i in range(17):
            a = math.radians(-60 + i * 7.5); d = 172
            m.sfera((d * math.sin(a), -9, d * math.cos(a)), (r.uniform(16, 24), r.uniform(17, 28), 9), ["#8FD0A0", "#A6DCB4"][i % 2], n=9, m=5, taie=.3)
    return comune.cer("#2F8BFF", "#7CCBFF", "#D3F1FF", siluete=siluete, nori=[(-24, 27, 8), (15, 33, 10), (36, 23, 7), (-46, 38, 9)], soare=("#FFF6C4", 21, 45, 11))


OBIECTE = [("jos_0", gard_jos), ("inalt_0", bara_inalta), ("plin_0", tomberon), ("plin_2", zid_lazi), ("plin_1", masina_vine), ("rampa", rampa), ("platforma", platforma)]
