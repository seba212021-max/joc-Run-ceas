"""Modele folosite în toate lumile: aur, puteri, umbre, particule, Ciordilă, avion, obiecte aruncate, zona bonus."""
import math, random
import bpy, bmesh
from trusa import Model, amesteca, aproape, hexa, intuneca
from personaje import O, schelet, simetric

GALBEN, ALBASTRU, ROSU = "#FFD21F", "#2FA8FF", "#FF3B3B"      # sari, aluneci, schimbi banda
AUR, AUR2 = "#FFC61A", "#FF4FD0"


def _moneda(m, i, c, det):
    a, b = hexa(c), intuneca(hexa(c), .74)
    if not det: m.strung((0, 0, 0), [(.35, -.05), (.35, .05)], a, n=7, rot=(90, 0, 0), os=i, luciu=1, unghi=40); return
    m.strung((0, 0, 0), [(.2, -.03), (.23, -.055), (.35, -.045), (.35, .045), (.23, .055), (.2, .03)], a, n=9, rot=(90, 0, 0), os=i, luciu=1, unghi=60, grad=lambda p, q: b if math.hypot(p.x, p.y) < .215 else a)


def aur(culoare):
    """40 de monede într-un singur desen; primele 10 (cele apropiate) sunt mai detaliate."""
    m = Model("", [(0, 0, 0)] * 40)
    for i in range(40): _moneda(m, i, culoare, i < 10)
    return m


def umbre():
    m = Model("", [(0, 0, 0)] * 24); n = 8
    for i in range(24):
        m.strung((0, 0, 0), [(1, 0), (.62, .0001), (0, .0002)], (0, 0, 0), n=n, os=i, capace=False, unghi=80)
    # transparența stă în canalul de material: plin în mijloc, zero la margine
    m.m = [(0.0 if math.hypot(v[0], v[2]) > .9 else .86, 0.0) for v in m.v]
    return m


def particule(care=range(48)):
    """0–15 praf, 16–31 scântei, 32–41 foc, 42–47 fum. `care` = oasele care au și formă."""
    m = Model("", [(0, 0, 0)] * 48)
    for i in care:
        c, l, n = (("#FFFFFF", .55, 5) if i < 16 else (["#FFE45A", "#FFF6C0"][i % 2], 1, 4) if i < 32 else (["#FF7A1A", "#FFC928", "#FF3B2E"][i % 3], 1, 6) if i < 42 else ("#5B5566", .3, 6))
        m.sfera((0, 0, 0), 1, c, n=n, m=3 if n == 6 else 2, os=i, lumina=l)
    return m


PRAF = ["#F4EEDF", "#A99CFF", "#FFF0C8", "#E6CDA2", "#F2BE8A", "#FFFFFF", "#E08E74", "#F0E4B0", "#FFF2FA", "#CDD5FF"]      # culoarea drumului din fiecare lume, mai deschisă


def praf(lume):
    """Discuri moi, cu fața la cameră: 0–9 praf, 10–13 fum, 14–15 clipiri în patru colțuri. Transparența scade spre margine."""
    m = Model("", [(0, 0, 0)] * 16)
    for i in range(14):
        c, a = (PRAF[lume], .62) if i < 10 else ("#4B4658", .72); b = len(m.v)
        m.strung((0, 0, 0), [(1, 0), (.45, .0001), (0, .0002)], c, n=6, rot=(-90, 0, 0), os=i, capace=False, unghi=80)
        m.m[b:] = [(0.0, 0.0) if (r := math.hypot(v[0], v[1])) > .9 else (a * 1.0 if r > .3 else a * 1.55, 0.0) for v in m.v[b:]]
    for i in range(14, 16):
        b = len(m.v); p = [((1 if k % 2 == 0 else .16) * math.cos(k * math.pi / 4), (1 if k % 2 == 0 else .16) * math.sin(k * math.pi / 4)) for k in range(8)]
        bm = bmesh.new(); c = bm.verts.new((0, 0, 0)); q = [bm.verts.new((x, y, 0)) for x, y in p]
        for k in range(8): bm.faces.new((c, q[(k + 1) % 8], q[k]))
        m.bm(bm, "#FFF7D6", os=i, neted=False)
        m.m[b:] = [(0.0, 1.0) if math.hypot(v[0], v[1]) < .05 else (.35, 0.0) if math.hypot(v[0], v[1]) < .5 else (0.0, 0.0) for v in m.v[b:]]
    return m


def confeti():
    m = Model("", [(0, 0, 0)] * 40)
    for i in range(40): m.cutie((0, 0, 0), (1, .08, .6), ["#FF3B5C", "#FFD21F", "#2FA8FF", "#3DDC6B", "#B45CFF"][i % 5], r=0, os=i, lumina=.7)
    return m


def linii():
    """Urme de viteză: 12 linii subțiri, albe, transparente."""
    m = Model("", [(0, 0, 0)] * 12)
    for i in range(12): m.cil((0, 0, 0), .5, 1, "#FFFFFF", n=4, rot=(90, 0, 0), os=i)
    m.m = [(.55, 0.0)] * len(m.v)
    return m


def inel_putere(m, c):
    m.tor((0, 0, 0), .62, .05, c, n=18, m=4, rot=(90, 0, 0), lumina=.8)


def magnet():
    m = Model("")
    m.tor((0, .02, 0), .26, .105, "#F0263C", n=10, m=8, rot=(90, 0, 180), arc=180, luciu=.7)
    simetric(lambda s, q: (m.cil((s * .26, .13, 0), .105, .22, "#F0263C", n=8, luciu=.7), m.cil((s * .26, .31, 0), .107, .15, "#F2F4FA", n=8, luciu=.9)))
    inel_putere(m, "#FF6B7A"); return m


def casca(purtata=False):
    m = Model("")
    if purtata:
        m.sfera((0, 0, 0), 1, "#2F9BFF", n=14, m=5, taie=-.05, luciu=1, scara=(1, .95, 1))
        m.tor((0, -.02, 0), .985, .075, "#FFFFFF", n=12, m=3, luciu=.8)
        m.sfera((0, .28, 0), 1, "#FFFFFF", n=12, m=4, scara=(.2, .72, 1.03), taie=0, luciu=.8)
        return m
    m.sfera((0, -.12, 0), .36, "#2F9BFF", n=14, m=6, taie=-.05, luciu=1)
    m.tor((0, -.13, 0), .36, .04, "#FFFFFF", n=12, m=3, luciu=.8)
    m.sfera((0, .0, 0), .36, "#FFFFFF", n=10, m=4, scara=(.22, .75, 1.04), taie=0, luciu=.8)
    inel_putere(m, "#8FD0FF"); return m


def _glif(m, linii, g, c, z, **k):
    """Semn desenat din bare plate, văzut din spatele jucătorului."""
    for (a, b) in linii:
        l = math.hypot(b[0] - a[0], b[1] - a[1])
        m.cutie(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, z), (l + g * 1.6, g * 2, g), c, rot=(0, 0, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))), r=0, **k)


def aur_dublu():
    m = Model("")
    m.strung((0, 0, 0), [(.34, -.07), (.42, -.05), (.44, 0), (.42, .05), (.34, .07)], AUR2, n=16, rot=(90, 0, 0), luciu=1)
    for z in (-.09,): _glif(m, [((-.24, -.13), (-.06, .06)), ((-.24, .06), (-.06, -.13)), ((.04, .10), (.13, .15)), ((.13, .15), (.2, .07)), ((.2, .07), (.04, -.14)), ((.04, -.14), (.22, -.14))], .03, "#FFFFFF", z, lumina=.8)
    inel_putere(m, "#FFA6EA"); return m


def avion_putere():
    m = Model(""); m.adauga(avion(), (0, 0, 0), (12, 25, 0), .33); inel_putere(m, "#FFB45C"); return m


def scor_dublu():
    m = Model("")
    p = [((.44 if i % 2 == 0 else .19) * math.sin(i * math.pi / 5), (.44 if i % 2 == 0 else .19) * math.cos(i * math.pi / 5)) for i in range(10)]
    m.placa((0, 0, 0), p, .16, "#33D66B", r=.03, luciu=.9)
    for z in (-.1,): _glif(m, [((-.13, -.10), (-.02, .03)), ((-.13, .03), (-.02, -.10)), ((.03, .05), (.12, .05)), ((.12, .05), (.03, -.11)), ((.03, -.11), (.13, -.11))], .022, "#FFFFFF", z, lumina=.8)
    inel_putere(m, "#9CF5B8"); return m


def cheie():
    m = Model("")
    m.tor((0, .20, 0), .155, .06, "#7CE7FF", n=12, m=6, rot=(90, 0, 0), luciu=1)
    m.cil((0, -.12, 0), .055, .46, "#7CE7FF", n=8, luciu=1)
    m.cutie((.10, -.28, 0), (.17, .07, .08), "#7CE7FF", r=.015, luciu=1); m.cutie((.08, -.15, 0), (.12, .07, .08), "#7CE7FF", r=.015, luciu=1)
    inel_putere(m, "#D4F7FF"); return m


def diamant():
    m = Model("")
    m.strung((0, 0, 0), [(0, -.42), (.36, .08), (.23, .27), (0, .27)], "#5CF0E0", n=8, neted=False, luciu=1, grad="#1FA8E8")
    inel_putere(m, "#BFFFF6"); return m


def portal():
    """Inelul curcubeu care duce în zona bonus."""
    m = Model("", [(0, 0, 0), (0, 1.55, 0)])
    for i, c in enumerate(["#FF4F7B", "#FFB02E", "#FFF05A", "#4FE38A", "#49A8FF", "#A86BFF"]): m.tor((0, 1.55, 0), 1.42 - i * .115, .078, c, n=18, m=3, rot=(90, 0, 0), lumina=.75, os=0)
    for i in range(8):
        a = i * math.pi / 4; m.sfera((1.5 * math.cos(a), 1.55 + 1.5 * math.sin(a), 0), .13, "#FFFFFF", n=5, m=3, lumina=1, os=1)
    m.cutie((0, .1, 0), (1.5, .2, .8), "#F7F1FF", r=.08); return m


def bomba(c, albastra=False):
    m = Model("")
    m.sfera((0, .0, 0), .52, c, n=12, m=6, luciu=1)
    m.cil((0, .52, 0), .17, .16, "#D7DAE6", n=10, luciu=.8)
    m.tub([(0, .58, 0), (.03, .72, 0), (.12, .82, 0)], .035, "#C9A36B", n=5)
    m.sfera((.14, .86, 0), .1, "#FFE45A", n=5, m=3, lumina=1)
    if albastra:      # săgeata „lovește-mă”
        for z in (-.5,): _glif(m, [((0, -.18), (0, .2)), ((-.16, .05), (0, .2)), ((.16, .05), (0, .2))], .05, "#FFFFFF", z, lumina=1)
    else:
        m.tor((0, 0, 0), .5, .06, "#2B2433", n=12, m=3, rot=(90, 0, 0)); m.sfera((0, 0, -.47), .14, "#FFFFFF", n=7, m=4, lumina=1)
    return m


def sef_jos():
    """Unda joasă a șefului: sari."""
    m = Model("")
    m.capsula((-.95, .28, .3), (.95, .28, .3), .26, .26, GALBEN, n=8, lumina=.55); m.capsula((-.95, .28, .3), (.95, .28, .3), .14, .14, "#FFFFFF", n=6, lumina=1)
    for i in range(5): m.strung((-.76 + i * .38, .5, .3), [(.13, 0), (.0, .26)], "#FF9F1C", n=6, lumina=.6)
    return m


def sef_inalt():
    """Unda înaltă a șefului: aluneci."""
    m = Model(""); m.capsula((-.95, 1.75, .3), (.95, 1.75, .3), .46, .46, ALBASTRU, n=8, lumina=.45); semn_jos(m, 1.75, -.2)
    for i in range(5): m.strung((-.76 + i * .38, 1.36, .3), [(.0, -.3), (.13, 0)], "#BFE8FF", n=6, lumina=.6)
    return m


def sef_plin():
    """Racheta trimisă din față: ocolești."""
    m = Model(""); m.strung((0, .95, 1.1), [(.02, -1.1), (.3, -.75), (.52, -.2), (.52, .7), (.36, 1.0)], ROSU, n=12, rot=(90, 0, 0), luciu=.9)
    m.tor((0, .95, .85), .52, .06, "#FFFFFF", n=12, m=4, rot=(90, 0, 0))
    for a in range(4): m.cutie((.55 * math.cos(a * math.pi / 2 + .785), .95 + .55 * math.sin(a * math.pi / 2 + .785), 1.8), (.5, .1, .6), "#2B2433", rot=(0, 0, a * 90 + 45), r=.02)
    m.strung((0, .95, 2.3), [(.3, -.3), (.18, .2), (0, .6)], "#FFB01F", n=8, rot=(90, 0, 0), lumina=1); semn_x(m, .95, .3, .3)
    return m


def tinta():
    """Marcajul de pe bandă dinaintea unei bombe."""
    m = Model("")
    for r in (.45, .82): m.strung((0, .02, 0), [(r + .14, 0), (r, .002)], ROSU, n=16, capace=False, lumina=1)
    for a in range(4): m.cutie((.95 * math.cos(a * math.pi / 2), .025, .95 * math.sin(a * math.pi / 2)), (.12 if a % 2 else .42, .02, .42 if a % 2 else .12), ROSU, r=0, lumina=1)
    m.cil((0, .02, 0), .14, .01, ROSU, n=10, lumina=1); return m


def avion():
    """Avionul pe care stă personajul; elicea pe osul 1."""
    m = Model("", [(0, 0, 0), (0, .05, 1.12)])
    m.strung((0, .05, 0), [(.05, -1.0), (.16, -.8), (.30, -.2), (.36, .35), (.33, .8), (.24, 1.0)], "#FF8A1F", n=12, rot=(90, 0, 0), luciu=.8)
    m.tor((0, .05, .72), .335, .035, "#FFFFFF", n=14, m=5, rot=(90, 0, 0))
    m.cutie((0, .02, .3), (3.1, .09, .62), "#FFFFFF", r=.04, luciu=.6); simetric(lambda s, q: m.cutie((s * 1.3, .025, .3), (.5, .1, .64), "#FF3B3B", r=.04, luciu=.6))
    m.cutie((0, .1, -.85), (1.05, .07, .36), "#FFFFFF", r=.03); m.cutie((0, .36, -.88), (.07, .52, .36), "#FF3B3B", r=.03, conic=.7)
    m.sfera((0, .28, .12), (.24, .12, .36), "#4A3226", n=10)
    m.sfera((0, .05, 1.08), .11, "#FFD21F", n=8, luciu=1, os=1); m.cutie((0, .05, 1.12), (1.15, .13, .03), "#7A4B2A", r=.02, os=1)
    return m


def parasuta():
    m = Model(""); c = ["#FF4F4F", "#FFFFFF"]
    n = 12
    for i in range(n):
        a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
        import bmesh
        bm = bmesh.new(); ran = []
        for k in range(5):
            f = k / 4 * math.pi / 2; r, y = 1.55 * math.cos(f), 2.4 + 1.0 * math.sin(f)
            ran.append([bm.verts.new((r * math.cos(a), y, r * math.sin(a))) for a in ((a0, a1) if k < 4 else (a0,))])
        for p, q in zip(ran, ran[1:]):
            bm.faces.new(list(dict.fromkeys([p[0], q[0], q[-1], p[1]])))
        g = bmesh.ops.duplicate(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:])["geom"]
        bmesh.ops.reverse_faces(bm, faces=[f for f in g if isinstance(f, bmesh.types.BMFace)])
        m.bm(bm, c[i % 2], unghi=60, lumina=0, luciu=.3)
    for i in range(6):
        a = 2 * math.pi * i / 6; m.tub([(1.5 * math.cos(a), 2.42, 1.5 * math.sin(a)), (.14 * math.cos(a), 1.0, .1 * math.sin(a))], .012, "#F4F4F8", n=3)
    return m


def scut():
    """Bula care arată invincibilitatea; transparentă."""
    m = Model(""); m.sfera((0, 0, 0), 1, "#BFE8FF", n=14, m=8)
    m.m = [(.10 + .75 * (1 - abs(n[2])) ** 2, 0.0) for n in m.n]; return m


def ciordila():
    """Hoțul: coțofană mecanică uriașă, cu sac de aur și cheie de întors."""
    N, A, V, M = "#23233F", "#F4F6FF", "#2C6BD8", "#E8A93A"
    m = Model("", schelet(corp=(0, .95, 0), cap=(0, 1.72, .08), urecheS=(-.2, 2.35, 0), urecheD=(.2, 2.35, 0), bratS=(-.46, 1.55, 0), manaS=(-.75, 1.2, 0), bratD=(.46, 1.55, 0), manaD=(.75, 1.2, 0),
              coapsaS=(-.2, .9, 0), piciorS=(-.22, .48, -.05), coapsaD=(.2, .9, 0), piciorD=(.22, .48, -.05), coada1=(0, 1.0, -.42), coada2=(0, 1.0, -.85), coada3=(0, 1.0, -1.25), spate=(0, 1.4, -.4), pleoape=(0, 2.1, .3), gura=(0, 1.95, .5)))
    m.strung((0, 1.28, 0), [(.12, -.52), (.36, -.42), (.50, -.15), (.50, .12), (.38, .38), (.2, .55)], N, n=14, scara=(1, 1, .92), os=0, luciu=.8)
    m.sfera((0, 1.2, .2), (.39, .46, .36), A, n=14, os=0, luciu=.6)
    m.tor((0, .92, 0), .43, .05, M, n=14, m=5, scara=(1, 1, .92), os=0, luciu=1)
    m.sfera((0, 2.06, .06), (.40, .38, .38), N, n=14, os=1, luciu=.8)
    m.strung((0, 1.98, .62), [(.17, -.32), (.13, .0), (.07, .25), (.01, .4)], M, n=8, rot=(98, 0, 0), os=1, luciu=.9)
    m.strung((0, 1.88, .52), [(.13, -.2), (.09, .05), (.01, .25)], intuneca(hexa(M), .75), n=8, rot=(112, 0, 0), os=17, luciu=.9)
    simetric(lambda s, q: (m.cil((s * .18, 2.14, .34), .155, .16, M, n=12, rot=(90, s * 14, 0), os=1, luciu=1),
                           m.sfera((s * .2, 2.14, .41), (.12, .12, .05), "#FFFFFF", n=10, os=1, lumina=.6), m.sfera((s * .185, 2.13, .45), (.055, .07, .03), "#D61F3A", n=8, os=1, lumina=.7),
                           m.sfera((s * .2, 2.14, .42), (.17, .16, .1), N, n=9, os=16),
                           m.sfera((s * .2, 2.42, -.06), (.06, .2, .1), V, n=7, rot=(-25, 0, -s * 22), os=O["ureche" + q], luciu=.8)))
    m.tor((0, 2.15, .04), .39, .035, "#5A3420", n=16, m=4, rot=(8, 0, 0), os=1)
    def aripa(s, q):
        m.sfera((s * .5, 1.52, 0), .15, M, n=9, os=O["brat" + q], luciu=1)
        m.capsula((s * .5, 1.5, 0), (s * .76, 1.2, 0), .12, .1, N, n=8, os=O["brat" + q], luciu=.8)
        for i in range(4): m.capsula((s * (.76 + .03 * i), 1.22 - .02 * i, -.09 * i), (s * (1.0 - .07 * i), .78 + .02 * i, -.12 - .14 * i), .085, .055, [N, V, N, A][i], n=6, os=O["mana" + q], luciu=.8)
        m.capsula((s * .2, .92, 0), (s * .22, .5, -.05), .1, .055, N, n=7, os=O["coapsa" + q]); m.capsula((s * .22, .5, -.05), (s * .22, .1, .0), .05, .045, M, n=6, os=O["picior" + q], luciu=.9)
        for d in (-24, 0, 24): m.capsula((s * .22, .055, 0), (s * .22 + .27 * math.sin(math.radians(d)), .05, .27 * math.cos(math.radians(d))), .05, .03, M, n=5, os=O["picior" + q], luciu=.9)
        m.capsula((s * .22, .055, 0), (s * .22, .05, -.16), .045, .03, M, n=5, os=O["picior" + q], luciu=.9)
    simetric(aripa)
    for i, (x, c) in enumerate([(-.14, N), (.14, N), (0, V)]):
        m.capsula((x, 1.0 + .02 * i, -.4), (x * 1.2, 1.02, -.85), .10, .13, c, n=6, os=12, luciu=.8); m.capsula((x * 1.2, 1.02, -.85), (x * 1.6, 1.08, -1.3), .13, .09, c, n=6, os=13, luciu=.8)
        m.sfera((x * 1.6, 1.09, -1.35), (.1, .07, .14), A, n=6, os=14)
    # sacul cu aur și cheia de întors
    m.strung((.1, 1.3, -.62), [(.1, -.42), (.36, -.32), (.42, -.05), (.30, .22), (.12, .34), (.19, .44)], "#B98046", n=12, os=15, grad="#7E5127")
    m.tor((.1, 1.63, -.62), .13, .035, "#F4E3C2", n=10, m=5, os=15)
    m.strung((.1, 1.27, -1.0), [(.13, -.02), (.16, 0), (.13, .02)], AUR, n=12, rot=(90, 0, 0), os=15, lumina=.5)
    for i in range(5): m.strung((.1 + .1 * math.cos(i * 1.3), 1.74, -.62 + .1 * math.sin(i * 1.3)), [(.10, -.02), (.11, 0), (.10, .02)], AUR, n=8, rot=(60, i * 70, 0), os=15, luciu=1)
    return m


def hot_jos():
    """Lada aruncată de Ciordilă: sari peste ea."""
    m = Model(""); m.cutie((0, .3, .35), (1.5, .58, .62), "#C98B4A", r=.05, luciu=.2)
    for z in (.02, .68): m.cutie((0, .3, z), (1.56, .16, .06), GALBEN, r=.02, lumina=.35)
    simetric(lambda s, q: m.cutie((s * .7, .3, .35), (.16, .64, .7), "#8A5628", r=.03)); return m


def hot_plin():
    m = Model(""); m.cutie((0, .8, .55), (1.6, 1.6, 1.1), "#8C3A4E", r=.08, luciu=.5, grad="#5E2236")
    simetric(lambda s, q: (m.cutie((s * .72, .8, .55), (.2, 1.68, 1.18), "#D7DAE6", r=.03, luciu=.8), m.cutie((0, .8 + s * .72, .55), (1.68, .2, 1.18), "#D7DAE6", r=.03, luciu=.8)))
    for a in (45, -45): m.cutie((0, .8, -.02), (1.1, .2, .08), ROSU, rot=(0, 0, a), r=.03, lumina=.45)
    return m


def hot_inalt():
    """Plasă suspendată între doi stâlpi: aluneci pe dedesubt."""
    m = Model(""); stalpi(m, "#5B6377"); m.cutie((0, 1.72, .4), (1.8, 1.1, .16), "#3D7FD8", r=.05, luciu=.5); semn_jos(m, 1.7, .3); return m


def stalpi(m, c, h=2.5, x=.92):
    simetric(lambda s, q: (m.cil((s * x, h / 2, .4), .07, h, c, n=7), m.cutie((s * x, .06, .4), (.26, .12, .5), intuneca(hexa(c), .7), r=.03)))


def semn_jos(m, y, z, l=.95):
    """Săgeata albă în jos pe albastru: „alunecă”."""
    for dx in (-.42, .42) if l > .9 else (0,):
        _glif(m, [((dx - .2, y + .12), (dx, y - .12)), ((dx, y - .12), (dx + .2, y + .12))], .055, "#FFFFFF", z, lumina=1)


def dungi_sus(m, y, z, l=1.7, h=.2, g=.08):
    """Bara galben cu negru: „sari”."""
    n = 6
    for i in range(n): m.cutie((-l / 2 + l * (i + .5) / n, y, z), (l / n, h, g), GALBEN if i % 2 == 0 else "#2B2433", r=0, lumina=.45 if i % 2 == 0 else 0)


def semn_x(m, y, z, r=.34):
    """X alb pe disc roșu: „ocolește”."""
    m.strung((0, y, z), [(r, .03), (r, -.03)], ROSU, n=14, rot=(90, 0, 0), lumina=.45)
    for a in (45, -45): m.cutie((0, y, z - .05), (r * 1.35, r * .3, .04), "#FFFFFF", rot=(0, 0, a), r=0, lumina=1)


def arc_punct():
    """Poarta de la fiecare 500 m."""
    m = Model("")
    simetric(lambda s, q: (m.cil((s * 3.9, 2.4, 0), .2, 4.8, "#FFFFFF", n=9, luciu=.6), m.cil((s * 3.9, .25, 0), .42, .5, "#FF7A1A", n=8), m.sfera((s * 3.9, 4.95, 0), .32, "#FFD21F", n=9, luciu=1)))
    m.cutie((0, 4.35, 0), (7.6, .95, .22), "#FF7A1A", r=.08, luciu=.5)
    for i in range(14): m.panou((-3.36 + i * .517, 4.35 + (.2 if i % 2 else -.2), -.13), .517, .4, "#FFFFFF"); m.panou((-3.36 + i * .517, 4.35 - (.2 if i % 2 else -.2), -.13), .517, .4, "#2B2433")
    return m


def drum_bonus(v):
    """Drumul de aur din zona bonus, peste nori."""
    m = Model(""); z = [i * 2.5 for i in range(9)]
    m.banda([-3.3, -3.0, -1.05, -.95, .95, 1.05, 3.0, 3.3], z, 0, lambda i, j: "#FFE98A" if i in (0, 6) else "#FFFFFF" if i in (2, 4) and j % 2 else ["#FFB82E", "#FFC64A"][j % 2], luciu=.6)
    simetric(lambda s, q: (m.cutie((s * 3.3, -.15, 10), (.3, .5, 20), "#FF8FD2", r=0, luciu=.6), m.cutie((s * 1.6, -.6, 10), (3.4, .8, 20), "#E88A1A", r=0)))
    r = random.Random(v)
    for i in range(7 if aproape() else 5):
        s = -1 if i % 2 else 1; x, zz, h = s * r.uniform(5.5, 13), i * 2.9 + 1, r.uniform(-1.6, .2)
        for _ in range(3): m.sfera((x + r.uniform(-1.4, 1.4), h + r.uniform(-.3, .4), zz + r.uniform(-1, 1)), (r.uniform(1.2, 2.1), r.uniform(.8, 1.2), r.uniform(1.1, 1.8)), "#FFFFFF", n=8, luciu=.1, grad="#FFC9EA")
    c = ["#FF5FA8", "#7C6BFF", "#33C8FF"][v % 3]
    simetric(lambda s, q: (m.cil((s * 4.6, 1.3, 5 + 5 * s), .12, 3.2, "#FFFFFF", n=6), m.sfera((s * 4.6, 3.2, 5 + 5 * s), .55, c, n=9, luciu=1), m.strung((s * 6.4, 1.5, 14), [(.05, -1.4), (.6, -.8), (.9, 0), (.55, .8), (0, 1.3)], AUR, n=6, neted=False, luciu=1)))
    return m


def cer(sus, mijloc, orizont, jos=None, siluete=None, nori=None, soare=None, stele=0, extra=None):
    """Bolta: raza 200, cu dunga orizontului în culoarea ceții și siluete depărtate."""
    m = Model(""); s, k, o = hexa(sus), hexa(mijloc), hexa(orizont)
    def cul(p, n):
        h = p.y / 200
        return o if h < .02 else amesteca(o, k, (h - .02) / .2) if h < .22 else amesteca(k, s, min(1, (h - .22) / .4))
    import bmesh
    m.strung((0, 0, 0), [(200 * math.cos(a), 200 * math.sin(a)) for a in (math.radians(q) for q in (-20, -2, 1.2, 4, 8, 13, 20, 30, 45, 65, 89.9))][::-1], s, n=20, grad=cul, lumina=1, capace=False, unghi=180)
    r = random.Random(3)
    for i in range(stele):
        a, h = r.uniform(-55, 55), r.uniform(6, 48); d = 190
        p = (d * math.sin(math.radians(a)) * math.cos(math.radians(h)), d * math.sin(math.radians(h)), d * math.cos(math.radians(a)) * math.cos(math.radians(h)))
        m.sfera(p, r.uniform(.35, .8), "#FFFFFF", n=4, m=2, lumina=1)
    if soare:
        c, a, h, raza = soare; p = lambda d: (d * math.sin(math.radians(a)), d * math.sin(math.radians(h)), d * math.cos(math.radians(a)))
        m.sfera(p(192), raza * 1.35, amesteca(hexa(c), k, .55), n=18, lumina=1); m.sfera(p(188), raza, c, n=18, lumina=1)
    for (a, h, l) in nori or []:
        for j in range(5):
            x = a + (j - 2) * l * .42; d = 178
            m.sfera((d * math.sin(math.radians(x)), d * math.sin(math.radians(h)) + (2 - abs(j - 2)) * l * .5, d * math.cos(math.radians(x))), (l * 1.5, l * (.75 + .3 * (2 - abs(j - 2)) / 2), l), "#FFFFFF", n=8, m=4, lumina=.9)
    if siluete: siluete(m)
    m.m = [(0, 1.0)] * len(m.v)
    # se păstrează doar partea de cer pe care o vede camera
    def vede(t):
        for i in t:
            x, y, z = m.v[i]; u = math.degrees(math.atan2(abs(x), z)); h = math.degrees(math.atan2(y, math.hypot(x, z)))
            if u < 44 and -12 < h < 50: return True
        return False
    from mathutils import Vector
    def spre_noi(t):      # fețele din spatele norilor și siluetelor nu se văd niciodată
        a, b, c = (Vector(m.v[i]) for i in t); return (b - a).cross(c - a).dot(a + b + c) < 0
    m.t = [t for t in m.t if vede(t) and spre_noi(t)]; m.fara_umbra = set()
    fol = sorted({i for t in m.t for i in t}); nou = {v: i for i, v in enumerate(fol)}
    for k in ("v", "n", "c", "m", "os"): l = getattr(m, k); setattr(m, k, [l[i] for i in fol])
    m.t = [[nou[i] for i in t] for t in m.t]
    return m


def lista():
    j = dict(raze=32, distanta=.8, tarie=.6, sol=False); f = dict(coace=False)
    r = [("aur", aur, (AUR,), f), ("aur2", aur, (AUR2,), f), ("umbre", umbre, (), f), ("particule", particule, (), f), ("scantei", particule, (range(16, 42),), f), ("praf_vechi", particule, ([*range(16), *range(42, 48)],), f), ("confeti", confeti, (), f), ("linii", linii, (), f), ("scut", scut, (), f),
         ("put_magnet", magnet, (), j), ("put_casca", casca, (), j), ("casca", casca, (True,), j), ("put_aurDublu", aur_dublu, (), j), ("put_avion", avion_putere, (), j), ("put_scorDublu", scor_dublu, (), j),
         ("cheie", cheie, (), j), ("diamant", diamant, (), j), ("portal", portal, (), dict(j, det=.7)), ("bomba", bomba, ("#E0243C",), j), ("bomba_albastra", bomba, ("#2F8CFF", True), j), ("tinta", tinta, (), f), ("sef_jos", sef_jos, (), f), ("sef_inalt", sef_inalt, (), f), ("sef_plin", sef_plin, (), j),
         ("avion", avion, (), dict(j, det=.75)), ("parasuta", parasuta, (), dict(coace=False)), ("ciordila", ciordila, (), dict(raze=48, distanta=1.0, tarie=.7, sol=False, det=.5)),
         ("o_jos_8", hot_jos, (), dict(raze=32, fix=True)), ("o_plin_8", hot_plin, (), dict(raze=32, fix=True)), ("o_inalt_8", hot_inalt, (), dict(raze=32, fix=True)), ("punct", arc_punct, (), dict(raze=32, fix=True))]
    r += [(f"praf_{i}", praf, (i,), f) for i in range(10)]
    for v in range(3):
        r += [(f"bonus_{v}", drum_bonus, (v,), dict(raze=32, sol=False, fix=True, det=.75)), (f"bonus_{v}_d", drum_bonus, (v,), dict(raze=24, sol=False, det=.5, fix=True))]
    r.append(("cer_bonus", cer, ("#8A5BFF", "#FF9BE0", "#FFE3B0"), dict(coace=False, det=.6)))
    return r
