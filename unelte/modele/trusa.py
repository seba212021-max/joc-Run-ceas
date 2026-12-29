"""Trusa de modelat: forme rotunjite, colorate pe vârfuri, cu umbră coaptă, exportate în formatul .zm al jocului (triunghiuri + un os pe vârf).

Axele sunt ale jocului: x = dreapta, y = sus, z = înainte (jucătorul aleargă spre +z). Unitatea este metrul.
"""
import math, pathlib, random, struct
import bpy  # trebuie încărcat primul
import bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree


DET = [1.0]     # 1 = aproape de cameră; sub 1 = varianta simplă, pentru depărtare


def aproape():
    """`True` când se construiește varianta detaliată."""
    return DET[0] >= 0.7


def _n(n):
    return n if DET[0] >= 0.99 else max(4, int(round(n * DET[0])))


def hexa(h):
    """Culoare sRGB „#rrggbb” -> tuplu 0..1."""
    if not isinstance(h, str): return h
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def amesteca(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def intuneca(c, k):
    return tuple(min(1, max(0, x * k)) for x in c)


class Model:
    """Adună piese; fiecare vârf ține de un singur os. `luciu`: 0 mat … 1 lucios; `lumina`: culoare care strălucește singură."""

    def __init__(self, nume, oase=((0, 0, 0),)):
        self.nume, self.oase = nume, [tuple(o) for o in oase]
        self.v, self.n, self.c, self.m, self.os, self.t = [], [], [], [], [], []
        self.fara_umbra = set()     # triunghiuri care nu țin umbră

    # --- adăugare -------------------------------------------------------
    def bm(self, bm, culoare, os=0, luciu=0.25, lumina=0.0, neted=True, unghi=42, grad=None, umbra=True, fete=None, os_fete=None):
        """`grad` = (culoare_jos,) sau funcție(pozitie, normala) -> culoare."""
        if isinstance(culoare, str): culoare = hexa(culoare)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bm.verts.index_update()
        bm.normal_update()
        cos = math.cos(math.radians(unghi))
        ys = [v.co.y for v in bm.verts]
        y0, y1 = min(ys), max(ys)
        if isinstance(grad, str): grad = hexa(grad)
        if fete: fete = [hexa(q) if isinstance(q, str) else q for q in fete]
        cache = {}
        for f in bm.faces:
            os_f = os_fete[f.material_index] if os_fete else os
            tri = []
            for v in f.verts:
                if neted:
                    n = Vector()
                    for g in v.link_faces:
                        if g.normal.dot(f.normal) >= cos: n += g.normal * g.calc_area()
                    n = n.normalized() if n.length > 1e-9 else f.normal
                else: n = f.normal
                if fete: col = fete[f.material_index]
                elif callable(grad): col = grad(v.co, n)
                elif grad: col = amesteca(grad, culoare, (v.co.y - y0) / max(1e-6, y1 - y0))
                else: col = culoare
                k = (v.index, round(n.x, 2), round(n.y, 2), round(n.z, 2), f.material_index)
                if k not in cache:
                    cache[k] = len(self.v)
                    self.v.append(tuple(v.co)); self.n.append(tuple(n)); self.c.append(col); self.m.append((luciu, lumina)); self.os.append(os_f)
                tri.append(cache[k])
            if not umbra: self.fara_umbra.add(len(self.t))
            self.t.append(tri)
        bm.free()
        return self

    def _pune(self, bm, poz, rot, scara):
        m = Matrix.Translation(poz)
        for ax, u in zip("YXZ", (rot[1], rot[0], rot[2])): m = m @ Matrix.Rotation(math.radians(u), 4, ax)
        if scara != (1, 1, 1): m = m @ Matrix.Diagonal((*scara, 1))
        bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
        if scara[0] * scara[1] * scara[2] < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces[:])

    def cutie(self, poz, dim, culoare, rot=(0, 0, 0), r=0.06, seg=1, sub=(1, 1, 1), conic=1.0, **k):
        """Cutie centrată în `poz`; `r` = rotunjirea muchiilor; `conic` = cât se îngustează sus."""
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            s = conic if v.co.y > 0 else 1
            v.co = Vector((v.co.x * dim[0] * s, v.co.y * dim[1], v.co.z * dim[2] * s))
        for ax, n in enumerate(sub):
            for i in range(1, n):
                no = Vector((0, 0, 0)); no[ax] = 1
                co = Vector((0, 0, 0)); co[ax] = dim[ax] * (i / n - 0.5)
                bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no)
        r = min(r, min(dim) * 0.45)
        k.setdefault("unghi", 50)
        if r > 0.004 and aproape():
            bm.normal_update()
            e = [e for e in bm.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.dot(e.link_faces[1].normal) < 0.7]
            bmesh.ops.bevel(bm, geom=e, offset=r, segments=seg, profile=0.5, affect="EDGES")
        self._pune(bm, poz, rot, (1, 1, 1))
        return self.bm(bm, culoare, **k)

    def panou(self, poz, l, h, culoare, spre="x", **k):
        """Dreptunghi lipit de un perete, cu o singură față: spre „x”, „-z” sau „y”."""
        x, y, z = poz; a, b = l / 2, h / 2
        q = {"x": [(x, y - b, z - a), (x, y + b, z - a), (x, y + b, z + a), (x, y - b, z + a)], "-z": [(x - a, y - b, z), (x - a, y + b, z), (x + a, y + b, z), (x + a, y - b, z)],
             "y": [(x - a, y, z - b), (x - a, y, z + b), (x + a, y, z + b), (x + a, y, z - b)]}[spre]
        bm = bmesh.new(); bm.faces.new([bm.verts.new(p) for p in q])
        return self.bm(bm, culoare, neted=False, **k)

    def cil(self, poz, r, h, culoare, r2=None, n=12, rot=(0, 0, 0), bizou=0.0, sub=1, scara=(1, 1, 1), **k):
        """Cilindru sau con cu axa pe y, centrat în `poz`."""
        r2 = r if r2 is None else r2
        prof = [(r, -h / 2), *[(r + (r2 - r) * i / sub, -h / 2 + h * i / sub) for i in range(1, sub)], (r2, h / 2)]
        if bizou:
            b = min(bizou, h * 0.45, max(r, r2) * 0.9)
            prof = [(max(0.001, r - b), -h / 2), (r, -h / 2 + b), *prof[1:-1], (r2, h / 2 - b), (max(0.001, r2 - b), h / 2)]
        return self.strung(poz, prof, culoare, n=n, rot=rot, scara=scara, **k)

    def strung(self, poz, profil, culoare, n=12, rot=(0, 0, 0), scara=(1, 1, 1), capace=True, **k):
        """Corp de rotație: `profil` = [(rază, y), …] de jos în sus."""
        bm = bmesh.new(); inele = []; n = _n(n)
        for r, y in profil:
            if r < 0.002: inele.append([bm.verts.new((0, y, 0))])
            else: inele.append([bm.verts.new((r * math.cos(2 * math.pi * i / n), y, r * math.sin(2 * math.pi * i / n))) for i in range(n)])
        for a, b in zip(inele, inele[1:]):
            for i in range(n):
                j = (i + 1) % n
                q = [a[i % len(a)], b[i % len(b)], b[j % len(b)], a[j % len(a)]]
                q = list(dict.fromkeys(q))
                if len(q) > 2: bm.faces.new(q)
        if capace:
            if len(inele[0]) > 1: bm.faces.new(inele[0])
            if len(inele[-1]) > 1: bm.faces.new(inele[-1][::-1])
        self._pune(bm, poz, rot, scara)
        return self.bm(bm, culoare, **k)

    def sfera(self, poz, r, culoare, n=12, m=None, scara=(1, 1, 1), rot=(0, 0, 0), taie=None, **k):
        """`r` număr sau (rx, ry, rz); `taie` = păstrează doar partea de deasupra lui y=taie (în raze)."""
        if not isinstance(r, (int, float)): scara, r = tuple(r), 1
        m = max(3, _n(m or max(5, n // 2 + 1)))
        a0 = -math.pi / 2 if taie is None else math.asin(taie)
        prof = [(math.cos(a0 + (math.pi / 2 - a0) * i / m) * r, math.sin(a0 + (math.pi / 2 - a0) * i / m) * r) for i in range(m + 1)]
        return self.strung(poz, prof, culoare, n=n, rot=rot, scara=scara, unghi=k.pop("unghi", 80), **k)

    def tor(self, poz, r, g, culoare, n=14, m=6, rot=(0, 0, 0), arc=360, scara=(1, 1, 1), **k):
        """Inel în planul xz."""
        n, m = _n(n), max(3, _n(m))
        bm = bmesh.new(); inele = []; plin = arc >= 360
        for i in range(n if plin else n + 1):
            a = math.radians(arc) * i / n
            inele.append([bm.verts.new(((r + g * math.cos(b)) * math.cos(a), g * math.sin(b), (r + g * math.cos(b)) * math.sin(a))) for b in (2 * math.pi * j / m for j in range(m))])
        for i in range(n):
            a, b = inele[i], inele[(i + 1) % len(inele)]
            for j in range(m): bm.faces.new((a[j], a[(j + 1) % m], b[(j + 1) % m], b[j]))
        if not plin: bm.faces.new(inele[0][::-1]); bm.faces.new(inele[-1])
        self._pune(bm, poz, rot, scara)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        return self.bm(bm, culoare, unghi=k.pop("unghi", 80), **k)

    def placa(self, poz, contur, gros, culoare, rot=(0, 0, 0), r=0.0, scara=(1, 1, 1), **k):
        """Poligon din planul xy, extrudat pe z cu `gros`, centrat."""
        bm = bmesh.new()
        f = bm.faces.new([bm.verts.new((x, y, -gros / 2)) for x, y in contur])
        e = bmesh.ops.extrude_face_region(bm, geom=[f])
        bmesh.ops.translate(bm, vec=(0, 0, gros), verts=[v for v in e["geom"] if isinstance(v, bmesh.types.BMVert)])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        if r: bmesh.ops.bevel(bm, geom=[e for e in bm.edges if e.calc_face_angle(0) > 0.8], offset=r, segments=1, profile=0.5, affect="EDGES", clamp_overlap=True)
        self._pune(bm, poz, rot, scara)
        return self.bm(bm, culoare, **k)

    def tub(self, puncte, raze, culoare, n=8, **k):
        """Tub neted prin puncte; `raze` număr sau listă. `fete` / `os_fete`: culoarea și osul fiecărei porțiuni."""
        p = [Vector(q) for q in puncte]
        if isinstance(raze, (int, float)): raze = [raze] * len(p)
        bm = bmesh.new(); inele = []; u = None; n = max(3, _n(n))
        for i, q in enumerate(p):
            d = (p[min(i + 1, len(p) - 1)] - p[max(i - 1, 0)]).normalized()
            if u is None: u = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
            u = (u - d * u.dot(d)).normalized(); w = d.cross(u)
            inele.append([bm.verts.new(q + (u * math.cos(a) + w * math.sin(a)) * raze[i]) for a in (2 * math.pi * j / n for j in range(n))])
        for q, (a, b) in enumerate(zip(inele, inele[1:])):
            for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j])).material_index = q
        bm.faces.new(inele[0][::-1]); bm.faces.new(inele[-1]).material_index = len(inele) - 2
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        return self.bm(bm, culoare, unghi=k.pop("unghi", 70), **k)

    def capsula(self, a, b, ra, rb, culoare, n=10, **k):
        """Membru rotunjit între două puncte."""
        A, B = Vector(a), Vector(b); d = (B - A).normalized()
        p, r = [], []
        if DET[0] < .6:     # varianta simplă: patru inele
            return self.tub([A - d * ra * .9, A, B, B + d * rb * .9], [ra * .35, ra, rb, rb * .35], culoare, n=n, **k)
        for f, q in ((-1, 0.12), (-0.8, 0.6), (-0.35, 0.94)): p.append(A + d * ra * f); r.append(ra * q)
        for f in (0.0, 0.5, 1.0): p.append(A.lerp(B, f)); r.append(ra + (rb - ra) * f)
        for f, q in ((0.35, 0.94), (0.8, 0.6), (1, 0.12)): p.append(B + d * rb * f); r.append(rb * q)
        return self.tub(p, r, culoare, n=n, **k)

    def grila(self, x0, x1, z0, z1, nx, nz, culoare, y=0.0, inalt=None, **k):
        """Teren: `inalt(x, z)` dă înălțimea; `culoare` poate fi funcție(pozitie, normala)."""
        bm = bmesh.new()
        g = [[bm.verts.new((x0 + (x1 - x0) * i / nx, y + (inalt(x0 + (x1 - x0) * i / nx, z0 + (z1 - z0) * j / nz) if inalt else 0), z0 + (z1 - z0) * j / nz)) for i in range(nx + 1)] for j in range(nz + 1)]
        for j in range(nz):
            for i in range(nx): bm.faces.new((g[j][i], g[j + 1][i], g[j + 1][i + 1], g[j][i + 1]))
        if callable(culoare): k["grad"] = culoare; culoare = (1, 1, 1)
        return self.bm(bm, culoare, **k)

    def banda(self, xs, zs, y, culoare, **k):
        """Fâșii plate: `xs` = marginile coloanelor, `zs` = ale rândurilor; `culoare(i, j)` dă culoarea fiecărei celule sau None."""
        bm = bmesh.new(); cul = []
        v = [[bm.verts.new((x, y(x) if callable(y) else y, z)) for x in xs] for z in zs]
        for j in range(len(zs) - 1):
            for i in range(len(xs) - 1):
                c = culoare(i, j)
                if c is None: continue
                c = hexa(c) if isinstance(c, str) else c
                if c not in cul: cul.append(c)
                bm.faces.new((v[j][i], v[j + 1][i], v[j + 1][i + 1], v[j][i + 1])).material_index = cul.index(c)
        k.setdefault("luciu", 0.05)
        return self.bm(bm, cul[0], fete=cul, **k)

    # --- transformări ----------------------------------------------------
    def adauga(self, alt, poz=(0, 0, 0), rot=(0, 0, 0), scara=1.0, os=None):
        m = Matrix.Translation(poz)
        for ax, u in zip("YXZ", (rot[1], rot[0], rot[2])): m = m @ Matrix.Rotation(math.radians(u), 4, ax)
        r = m.to_3x3(); s = scara if isinstance(scara, tuple) else (scara,) * 3
        b = len(self.v)
        for v, n in zip(alt.v, alt.n):
            self.v.append(tuple(r @ Vector((v[0] * s[0], v[1] * s[1], v[2] * s[2])) + m.translation))
            self.n.append(tuple((r @ Vector((n[0] / s[0], n[1] / s[1], n[2] / s[2]))).normalized()))
        self.c += alt.c; self.m += alt.m; self.os += [os if os is not None else o for o in alt.os]
        self.fara_umbra |= {len(self.t) + i for i in alt.fara_umbra}
        neg = s[0] * s[1] * s[2] < 0
        self.t += [[i + b for i in (t[::-1] if neg else t)] for t in alt.t]
        return self

    # --- umbră coaptă și export -------------------------------------------
    def coace(self, raze=48, distanta=1.6, tarie=0.75, sol=True, pe_oase=True):
        """Ocluzie ambientală pe vârfuri, cu raze. `pe_oase`: piesele mobile nu se umbresc între ele prea tare."""
        P = [Vector(v) for v in self.v]
        tris = [t for i, t in enumerate(self.t) if i not in self.fara_umbra]
        if not tris: return self
        lim = max(max(abs(q) for q in v) for v in self.v) + 5
        pts = P + ([Vector((-lim, -0.001, -lim)), Vector((lim, -0.001, -lim)), Vector((lim, -0.001, lim)), Vector((-lim, -0.001, lim))] if sol else [])
        n = len(P)
        bvh = BVHTree.FromPolygons(pts, tris + ([[n, n + 2, n + 1], [n, n + 3, n + 2]] if sol else []))
        dirs = []
        for i in range(raze):   # emisferă ponderată cu cosinusul
            u, a = (i + 0.5) / raze, i * 2.399963
            dirs.append((math.sqrt(u) * math.cos(a), math.sqrt(1 - u), math.sqrt(u) * math.sin(a)))
        cache = {}
        for i, (p, nn) in enumerate(zip(P, self.n)):
            if self.m[i][1] > 0.5: continue
            k = tuple(round(q, 3) for q in (*p, *nn))
            if k not in cache:
                N = Vector(nn); T = N.orthogonal().normalized(); B = N.cross(T); o = p + N * 0.02; s = 0.0
                for x, y, z in dirs:
                    h = bvh.ray_cast(o, T * x + N * y + B * z, distanta)
                    if h[0] is not None and h[1].dot(T * x + N * y + B * z) < 0: s += 1 - (h[3] / distanta) ** 0.7
                cache[k] = 1 - tarie * s / raze * 1.25
            a = max(0.18, cache[k]); c = self.c[i]
            # umbra trage ușor spre albastru-violet, ca în desenele animate
            self.c[i] = (c[0] * (a ** 1.12), c[1] * (a ** 1.05), c[2] * (a ** 0.9))
        return self

    def doar_din_spate(self, xs=(-2.6, 0, 2.6), ys=(1.2, 3.5, 9.5), dz=(1.5, 12, 110)):
        """Scoate triunghiurile pe care camera (mereu în urmă, deasupra drumului) nu le poate vedea niciodată."""
        P = np.array(self.v, np.float64); T = np.array(self.t); a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
        n = np.cross(b - a, c - a); m = (a + b + c) / 3; vede = np.zeros(len(T), bool)
        for x in xs:
            for y in ys:
                for d in dz: vede |= (n[:, 0] * (x - m[:, 0]) + n[:, 1] * (y - m[:, 1]) - n[:, 2] * d) > 0
        T = T[vede]; fol = np.unique(T); nou = np.zeros(len(P), int); nou[fol] = np.arange(len(fol))
        for k in ("v", "n", "c", "m", "os"): l = getattr(self, k); setattr(self, k, [l[i] for i in fol])
        self.t = nou[T].tolist(); self.fara_umbra = set()
        return self

    @property
    def triunghiuri(self): return len(self.t)

    def salveaza(self, folder):
        """ZM03: antet, oase, vârfuri (poziție 3×f32, normală 3×i8+0, culoare rgb u8 + material u8), indici u16, os u8.

        La export z își schimbă semnul: în joc „înainte” este -z, ca în SceneKit.
        """
        assert 0 < len(self.v) < 65536, (self.nume, len(self.v))
        folder = pathlib.Path(folder); folder.mkdir(parents=True, exist_ok=True)
        n = len(self.v); f = np.array([1, 1, -1], np.float32)
        pv = np.array(self.v, np.float32) * f; nr = np.array(self.n, np.float32) * f; ose = np.array(self.oase, np.float32) * f
        ni = np.zeros((n, 4), np.int8); ni[:, :3] = np.clip(np.round(nr * 127), -127, 127)
        # material: 0…127 luciu; 128…255 lumină proprie
        a = [128 + round(127 * min(1, e)) if e > 0 else round(127 * min(1, max(0, l))) for l, e in self.m]
        col = np.zeros((n, 4), np.uint8); col[:, :3] = np.clip(np.round(np.array(self.c) * 255), 0, 255); col[:, 3] = a
        idx = np.array(self.t, np.uint16)[:, ::-1].reshape(-1)
        lo, hi = pv.min(0), pv.max(0)
        v = np.zeros(n, np.dtype([("p", np.float32, 3), ("n", np.int8, 4), ("c", np.uint8, 4)])); v["p"], v["n"], v["c"] = pv, ni, col
        with open(folder / f"{self.nume}.zm", "wb") as g:
            g.write(struct.pack("<4sIII6f", b"ZM03", n, len(idx), len(ose), *lo, *hi))
            g.write(ose.tobytes()); g.write(v.tobytes()); g.write(idx.tobytes()); g.write(np.array(self.os, np.uint8).tobytes())
        return self
