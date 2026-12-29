"""Toate sunetele și muzica jocului, sintetizate din cod: python sunete.py <folder> [filtru]. Are nevoie de numpy și ffmpeg.

Efectele și melodiile sunt originale. Ieșire: CAF cu IMA4, care se repetă fără pauză între bucle.
"""
import fnmatch, math, multiprocessing, os, pathlib, random, shutil, subprocess, sys
import numpy as np

HZ = 32000


def ffmpeg():
    if p := shutil.which("ffmpeg"): return p
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


# --- unelte ----------------------------------------------------------------------------
def t(d): return np.arange(int(d * HZ)) / HZ
def nota(n): return 440 * 2 ** ((n - 69) / 12)
def zgomot(d, s=0): return np.random.default_rng(s).uniform(-1, 1, int(d * HZ))


def faza(f, d):
    """Faza unei frecvențe fixe sau care alunecă (listă de puncte)."""
    x = t(d); f = np.interp(x, np.linspace(0, d, len(f)), f) if isinstance(f, (list, tuple)) else np.full(len(x), float(f))
    return 2 * np.pi * np.cumsum(f) / HZ


def unda(fel, f, d):
    p = faza(f, d)
    if fel == "sin": return np.sin(p)
    if fel == "tri": return 2 / np.pi * np.arcsin(np.sin(p))
    if fel == "pat": return np.tanh(3 * np.sin(p))                         # pătrată moale
    if fel == "fer": return sum(np.sin(k * p) / k for k in range(1, 9)) * .6   # fierăstrău moale
    raise ValueError(fel)


def plic(y, a=.004, d=8.0, r=.02):
    """Atac scurt, cădere exponențială, final fără pocnitură."""
    n = len(y); x = np.arange(n) / HZ; e = np.minimum(1, x / max(a, 1e-4)) * np.exp(-d * x)
    k = min(n, int(r * HZ)); e[-k:] *= np.linspace(1, 0, k); return (y * e).view(S)


def filtru(y, jos=None, sus=None):
    """Trece-bandă prin FFT."""
    F = np.fft.rfft(y); f = np.fft.rfftfreq(len(y), 1 / HZ)
    if sus: F *= 1 / (1 + (f / sus) ** 4)
    if jos: F *= 1 / (1 + (jos / np.maximum(f, 1e-3)) ** 4)
    return np.fft.irfft(F, len(y))


class S(np.ndarray):
    """Sunet care se poate aduna cu altul de altă lungime."""
    def __add__(a, b):
        if not isinstance(b, np.ndarray) or len(a) == len(b): return np.ndarray.__add__(a, b)
        if len(a) < len(b): a, b = b, a
        r = a.copy(); r[:len(b)] += np.asarray(b); return r
    __radd__ = __add__


def dupa(y, sec): return np.concatenate([np.zeros(int(sec * HZ)), y]).view(S)


def pune(b, y, la, g=1.0, cerc=False):
    i = int(la * HZ)
    if cerc:
        idx = (i + np.arange(len(y))) % len(b); np.add.at(b, idx, y * g); return
    if i + len(y) > len(b): y = y[:max(0, len(b) - i)]
    b[i:i + len(y)] += y * g


def ecou(b, timp, g=.3, n=3, cerc=True):
    r = b.copy()
    for k in range(1, n + 1): r += np.roll(b, int(timp * k * HZ)) * g ** k if cerc else np.concatenate([np.zeros(int(timp * k * HZ)), b])[:len(b)] * g ** k
    return r


def clopot(n, d=.6, c=6, luciu=.35):
    f = nota(n); return plic(unda("sin", f, d) + luciu * unda("sin", f * 2.76, d) * np.exp(-14 * t(d)) + .25 * unda("sin", f * 2, d), .002, c)


def fanfara(note, pas=.11, fel="fer", d=.35):
    b = np.zeros(int((pas * len(note) + d + .3) * HZ))
    for i, a in enumerate(note):
        for n in (a if isinstance(a, tuple) else (a,)): pune(b, plic(filtru(unda(fel, nota(n), d if i < len(note) - 1 else d + .3), sus=3800), .008, 5), i * pas, .4)
    return b


# --- efecte ----------------------------------------------------------------------------
def suier(d, f0, f1, s=1, g=1):
    y = zgomot(d, s); n = 12; r = np.zeros(len(y)); k = len(y) // n
    for i in range(n):
        f = f0 + (f1 - f0) * i / n; a = np.zeros(len(y)); m = max(0, i * k - k // 2); a[m:(i + 1) * k + k // 2] = 1
        a = np.convolve(a, np.ones(k // 2) / (k // 2), "same"); r += filtru(y, f * .7, f * 1.4) * a
    return plic(r, d * .25, 3 / d * .7) * 2 * g


def impact():
    b = plic(unda("sin", [190, 45], .45), .002, 9) * 1.1; pune(b, plic(filtru(zgomot(.3, 2), 200, 3200), .001, 16), 0, 1.2); pune(b, plic(unda("tri", [900, 300], .2), .002, 14), .03, .4); return b


def explozie(d=.9):
    b = plic(filtru(zgomot(d, 5), 40, 900), .003, 5) * 2.4; pune(b, plic(unda("sin", [120, 32], d), .002, 6), 0, 1); return b


def ras():
    b = np.zeros(int(1.1 * HZ))
    for i, (f, d) in enumerate([(780, .12), (700, .11), (640, .11), (590, .11), (520, .2)]): pune(b, plic(filtru(unda("pat", [f, f * 1.25, f * .8], d), 400, 2600), .01, 6), i * .165, .5)
    return b


EFECTE = {
    "banda": lambda: suier(.13, 900, 2200, 1, .5), "sari": lambda: plic(unda("tri", [300, 720], .2), .006, 7) * .8 + suier(.2, 600, 1800, 2, .3), "aluneca": lambda: suier(.38, 1500, 500, 3, .8),
    "ateriz": lambda: plic(unda("sin", [150, 70], .12), .002, 22) + plic(filtru(zgomot(.12, 4), 200, 1800), .002, 30) * .5,
    **{f"aur{i}": (lambda n=n: plic(unda("sin", nota(n), .22) + .4 * unda("sin", nota(n) * 2.01, .22), .001, 15) * .8) for i, n in enumerate((88, 90, 92, 95, 97))},
    "putere": lambda: fanfara([72, 76, 79, 84], .06, "tri", .22), "avert": lambda: plic(unda("pat", 880, .09), .003, 10) * .45, "gata": lambda: plic(unda("tri", [700, 330], .25), .004, 7) * .7,
    "atinge": lambda: plic(unda("sin", [240, 110], .2), .002, 14) + plic(filtru(zgomot(.15, 6), 400, 2600), .001, 24) * .8, "impact": impact, "casca": lambda: plic(filtru(zgomot(.35, 7), 1800, 7000), .001, 12) + clopot(83, .35, 9) * .5,
    "cheie": lambda: clopot(91, .35, 9) + dupa(clopot(96, .25, 9), .1), "diamant": lambda: fanfara([88, 92, 95, 100], .05, "sin", .3) * 1.3,
    "punct": lambda: fanfara([(67, 71), (74, 79)], .13, "fer", .3), "hot": lambda: fanfara([55, 56, 55, 61], .12, "pat", .2) * .8, "ras": ras, "prins": lambda: fanfara([(60, 64), (64, 67), (67, 72), (72, 76, 79)], .1),
    "sef": lambda: fanfara([(36, 43), (36, 43), (39, 46)], .24, "fer", .5) * 1.5 + explozie(.5) * .4, "bomba": lambda: plic(unda("sin", [1500, 380], .4), .01, 3) * .5,
    "lovit": explozie, "sut": lambda: plic(unda("sin", [220, 640], .22), .002, 10) + plic(filtru(zgomot(.1, 8), 500, 3000), .001, 30), "invins": lambda: fanfara([(60, 64, 67), (60, 64, 67), (65, 69, 72), (67, 71, 74), (72, 76, 79, 84)], .15),
    "portal": lambda: suier(.8, 400, 3500, 9, .7) + sum((dupa(clopot(76 + 3 * i, .4), .08 * i) for i in range(4)), dupa(t(0), .01)) * .3,
    "avion": lambda: plic(filtru(unda("fer", [70, 130, 150], .9), 60, 1200), .08, 1.5) + suier(.9, 300, 1400, 10, .5), "salt": lambda: plic(unda("sin", [180, 760, 520], .35), .004, 6),
    "buton": lambda: plic(unda("sin", [620, 880], .07), .002, 16) * .7, "nu": lambda: plic(unda("pat", [220, 180], .16), .004, 8) * .45, "numara": lambda: plic(unda("tri", 660, .14), .003, 10) * .8, "start": lambda: plic(unda("tri", 1320, .4), .003, 6) * .9,
    "ciocan": lambda: sum((dupa(plic(filtru(zgomot(.06, i), 700, 4200), .001, 45) + plic(unda("sin", 420 - 30 * i, .06), .001, 40), .11 * i) for i in range(3)), dupa(t(0), .01)),
    "construit": lambda: fanfara([(67, 72), (71, 76), (74, 79), (79, 84)], .09, "tri", .35), "lume": lambda: fanfara([(60, 67), (64, 72), (67, 76), (72, 79), (76, 84), (79, 84, 88)], .14, "fer", .4), "cufar": lambda: fanfara([72, 74, 76, 79, 84, 88], .06, "sin", .35) * 1.2,
    "sfarsit": lambda: fanfara([(67, 72), (64, 69), (60, 65), (55, 60)], .16, "tri", .35), "record": lambda: fanfara([(72, 76), (72, 76), (76, 79), (79, 84, 88)], .12),
}

# --- muzică ----------------------------------------------------------------------------
MAJ, MIN, PEN, DOR, LID, FRI, MIX = (0, 2, 4, 5, 7, 9, 11), (0, 2, 3, 5, 7, 8, 10), (0, 2, 4, 7, 9, 12, 14), (0, 2, 3, 5, 7, 9, 10), (0, 2, 4, 6, 7, 9, 11), (0, 1, 4, 5, 7, 8, 10), (0, 2, 4, 5, 7, 9, 10)
#      nume      bpm  ton gamă  acorduri (trepte)              voce      bas    tobe  legănat sămânță
PIESE = {
    "meniu":   (100, 60, MAJ, (0, 5, 3, 4, 0, 5, 1, 4), "marimba", "rotund", "usor", .12, 4),
    "lume0":   (132, 62, MAJ, (0, 4, 5, 3, 0, 4, 3, 4), "fluier", "salt", "pop", 0, 11),
    "lume1":   (126, 57, MIN, (0, 5, 2, 6, 0, 5, 3, 4), "neon", "optimi", "dans", 0, 23),
    "lume2":   (118, 65, MAJ, (0, 3, 4, 3, 0, 5, 3, 4), "marimba", "salt", "insula", .1, 31),
    "lume3":   (124, 67, MIX, (0, 6, 3, 0, 0, 6, 3, 4), "lauta", "salt", "folk", .16, 47),
    "lume4":   (138, 64, DOR, (0, 0, 3, 6, 0, 0, 6, 4), "banjo", "mers", "tren", 0, 53),
    "lume5":   (112, 70, MAJ, (0, 2, 3, 4, 5, 2, 3, 4), "clopotei", "rotund", "zapada", 0, 61),
    "lume6":   (134, 52, FRI, (0, 1, 0, 6, 0, 1, 5, 4), "alama", "optimi", "greu", 0, 71),
    "lume7":   (116, 57, PEN, (0, 0, 4, 0, 3, 3, 4, 0), "ocarina", "mers", "jungla", 0, 83),
    "lume8":   (128, 69, LID, (0, 1, 5, 4, 0, 1, 2, 4), "harpa", "rotund", "pop", 0, 97),
    "lume9":   (120, 54, DOR, (0, 5, 6, 3, 0, 5, 2, 4), "spatial", "optimi", "dans", 0, 101),
    "sef":     (152, 52, MIN, (0, 0, 5, 6, 0, 0, 3, 4), "alama", "optimi", "greu", 0, 113),
}


def voce(fel, n, d):
    f = nota(n)
    if fel == "marimba": return plic(unda("sin", f, .5) + .35 * unda("sin", f * 3.9, .5) * np.exp(-30 * t(.5)), .002, 7)
    if fel == "fluier":
        x = t(d + .08); return plic(np.sin(2 * np.pi * f * x + .012 * f * np.sin(2 * np.pi * 5.5 * x) / 5.5 * np.minimum(1, x * 4)) + .25 * np.sin(4 * np.pi * f * x) + .1 * unda("tri", f * 3, d + .08), .025, 1.6, .06)
    if fel == "neon": return plic(filtru(unda("fer", f, d + .1) + unda("fer", f * 1.006, d + .1), sus=2600), .006, 3.2, .05) * .7
    if fel in ("lauta", "banjo", "harpa"):      # coardă ciupită (Karplus-Strong)
        l = {"lauta": .9, "banjo": .45, "harpa": 1.2}[fel]; N = max(2, int(HZ / f)); r = np.random.default_rng(int(n)).uniform(-1, 1, N)
        if fel == "harpa": r = np.convolve(r, np.ones(6) / 6, "same") * 1.6
        k = int(l * HZ) // N + 1; o = np.empty(k * N); g = {"lauta": .994, "banjo": .985, "harpa": .996}[fel]
        for i in range(k): o[i * N:(i + 1) * N] = r; r = g * .5 * (r + np.roll(r, 1))
        return plic(o[:int(l * HZ)], .002, 1.5) * 1.3
    if fel == "clopotei": return clopot(n + 12, .7, 5, .3) * .7
    if fel == "alama": return plic(filtru(unda("fer", [f * .97, f, f, f], d + .06), sus=2200), .02, 2.0, .05)
    if fel == "ocarina": return plic(unda("sin", f, d + .1) + .15 * unda("sin", 2 * f, d + .1) + .04 * zgomot(d + .1, 3), .03, 1.2, .07)
    if fel == "spatial": return plic(unda("sin", f, .7) + .5 * np.sin(faza(f * 2, .7) + 2 * np.exp(-5 * t(.7)) * np.sin(faza(f * 3, .7))), .01, 3.5)
    raise ValueError(fel)


def tobe(fel):
    """16 pași: (toba mare, toba mică, cinel, percuție)."""
    return {"usor": ("x.......x.......", "....x.......x...", "..x...x...x...x.", "................"), "pop": ("x.....x.x.......", "....x.......x..x", "x.x.x.x.x.x.x.x.", "................"),
            "dans": ("x...x...x...x...", "....x.......x...", "..x...x...x...xx", "............x.x."), "insula": ("x.....x...x.....", "......x.....x...", "x.xxx.xxx.xxx.xx", "x..x..x...x.x..."),
            "folk": ("x.......x.......", "....x..x....x...", "x...x...x...x...", "..x...x...x...x."), "tren": ("x...x...x...x...", "..xx..xx..xx..xx", "................", "x...x...x...x..."),
            "zapada": ("x.........x.....", "........x.......", "x.x.x.x.x.x.x.x.", "................"), "greu": ("x..x..x.x..x....", "....x.......x.xx", "x...x...x...x...", "x.....x.....x..."),
            "jungla": ("x..x....x..x....", "......x.......x.", "..x...x...x...x.", "x.xx.x.xx.x.xx.x")}[fel]


def piesa(nume):
    bpm, ton, gama, ac, v, bas, tb, leg, sam = PIESE[nume]; r = random.Random(sam); q = 60 / bpm / 4; bara = 16 * q
    ordine = "ABAC"; n = 8 * len(ordine); b = np.zeros(int(round(n * bara * HZ)))
    mel, arm, jos, per = (np.zeros_like(b) for _ in range(4))
    tr = lambda g: gama[g % 7] + 12 * (g // 7) if gama is not PEN else gama[g % 5] + 12 * (g // 5)
    def ritm():
        p, s = [], 0
        while s < 16: d = r.choice((2, 2, 2, 4, 4, 3, 1) if bpm > 115 else (2, 4, 4, 2, 6)); d = min(d, 16 - s); p.append((s, d)); s += d
        return p
    # motive: fiecare secțiune are două, repetate și variate, ca să se țină minte
    teme = {}
    for S in "ABC":
        rit = [ritm(), ritm()]; g = r.randrange(2, 6); m = []
        for k in range(2):
            l = []
            for _ in rit[k]: g += r.choice((-2, -1, -1, 0, 1, 1, 2)); g = max(-1, min(9, g)); l.append(g)
            m.append(list(zip(rit[k], l)))
        teme[S] = m
    T = {"x": lambda k: k == "x"}; mare, mica, cin, pr = tobe(tb)
    sunet_mare = plic(unda("sin", [140, 46], .28), .001, 11); sunet_mica = plic(filtru(zgomot(.16, 1), 900, 6500), .001, 20) * .8 + plic(unda("tri", [260, 170], .12), .001, 26) * .5
    sunet_cin = plic(filtru(zgomot(.05, 2), 5500, 14000), .001, 70); sunet_per = plic(unda("sin", {"jungla": [420, 300], "insula": [900, 860]}.get(tb, [1300, 1200]), .08), .001, 35)
    for i, S in enumerate(ordine):
        for k in range(8):
            la = (i * 8 + k) * bara; c = ac[k]; ac3 = [c, c + 2, c + 4]
            loc = lambda s: la + s * q + (leg * q if s % 4 == 2 else 0)
            # melodia: motivul 1, motivul 2, motivul 1 transpus pe acord, răspuns
            m = teme[S][k % 2] if k < 6 else teme[S][(k + 1) % 2]
            if not (S == "C" and k % 4 == 3):
                for (s, d), g in m:
                    if s % 4 == 0: g = min((x + 7 * o for x in ac3 for o in (-1, 0, 1)), key=lambda x: (abs(x - g), x))
                    if k == 7 and s >= 12: continue
                    pune(mel, voce(v, ton + 12 + tr(g), d * q), loc(s), .5, True)
            # acompaniament
            for s in ((0, 6, 10) if bpm > 115 else (0, 4, 8, 12)):
                for x in ac3: pune(arm, plic(filtru(unda("tri", nota(ton + tr(x)), .3), sus=2400), .005, 6), loc(s), .13, True)
            if S in "BC":
                for s in range(0, 16, 2): pune(arm, plic(unda("sin", nota(ton + 12 + tr(ac3[(s // 2) % 3])), .2), .003, 12), loc(s), .10, True)
            r0 = ton - 24 + tr(c); r0 += 12 if r0 < 34 else 0
            for s, dn in {"rotund": ((0, 0), (8, 7), (12, 0)), "salt": ((0, 0), (3, 0), (6, 7), (8, 0), (11, 7), (14, 12)), "optimi": tuple((s, 12 if s % 8 == 6 else 0) for s in range(0, 16, 2)), "mers": ((0, 0), (4, 7), (8, 0), (12, 7))}[bas]:
                f = nota(r0 + dn); pune(jos, plic(filtru(unda("fer", f, .26) * .7 + unda("sin", f, .26), sus=900), .004, 6), loc(s), .5, True)
            for s in range(16):
                if mare[s] == "x": pune(per, sunet_mare, loc(s), .85, True)
                if mica[s] == "x" and not (i == 0 and k < 2): pune(per, sunet_mica, loc(s), .42, True)
                if cin[s] == "x": pune(per, sunet_cin, loc(s), .22 if s % 4 else .3, True)
                if pr[s] == "x": pune(per, sunet_per, loc(s), .26, True)
            if k == 7:
                for s in (12, 13, 14, 15): pune(per, sunet_mica, loc(s), .2 + .06 * (s - 12), True)
    return ecou(mel, 3 * q, .28, 3) * 1.0 + arm + jos * .9 + per


def una(a):
    nume, folder = a; muz = nume in PIESE
    y = np.asarray(piesa(nume) if muz else EFECTE[nume]()); y = np.tanh(y / max(1e-6, np.abs(y).max()) * (1.5 if muz else 1.15)) / math.tanh(1.5 if muz else 1.15) * (.8 if muz else .92)
    if muz: y = y[:len(y) // 64 * 64]       # pachetele IMA4 au 64 de eșantioane: bucla se închide exact
    d = (y * 32767).astype("<i2").tobytes(); f = pathlib.Path(folder) / f"{'m_' if muz else 's_'}{nume}.caf"
    subprocess.run([ffmpeg(), "-v", "error", "-y", "-f", "s16le", "-ar", str(HZ), "-ac", "1", "-i", "-", "-c:a", "adpcm_ima_qt", str(f)], input=d, check=True)
    return f.name, len(y) / HZ, f.stat().st_size


if __name__ == "__main__":
    folder = sys.argv[1]; pathlib.Path(folder).mkdir(parents=True, exist_ok=True); fl = sys.argv[2:] or ["*"]
    l = [n for n in [*PIESE, *EFECTE] if any(fnmatch.fnmatch(n, q) for q in fl)]
    with multiprocessing.Pool(os.cpu_count()) as p: rez = p.map(una, [(n, folder) for n in l], chunksize=1)
    print(f"{len(rez)} sunete, {sum(r[1] for r in rez if r[0].startswith('m_')):.0f} s de muzică, {sum(r[2] for r in rez) / 1e6:.1f} MB")
