"""Construiește toate modelele: python genereaza.py <folder de ieșire> [filtru]. Rulează pe toate nucleele."""
import fnmatch, multiprocessing, os, pathlib, sys, time
sys.path.insert(0, str(pathlib.Path(__file__).parent))


def lista():
    """(nume, funcție, argumente, coacere). Fiecare intrare dă un singur model."""
    import personaje
    r = []
    for i, f in enumerate(personaje.TOATE):
        for c in range(4): r.append((f"p{i}_{c}", f, (c,), dict(raze=64, distanta=.8, tarie=.7, sol=False, det=.62)))
    try:
        import comune; r += comune.lista()
    except ImportError: pass
    try:
        import lumi; r += lumi.lista()
    except ImportError: pass
    try:
        import cladiri; r += cladiri.lista()
    except ImportError: pass
    try:
        import pictograme; r += pictograme.lista()
    except ImportError: pass
    return r


def una(a):
    i, iesire = a
    nume, f, arg, coacere = lista()[i]
    import trusa
    fix = coacere.pop("fix", False); simplu = coacere.pop("det", None); trusa.DET[0] = simplu or 1.0
    m = f(*arg); m.nume = nume
    if coacere.pop("coace", True): m.coace(**coacere)
    if fix: m.doar_din_spate()
    m.salveaza(iesire)
    return nume, m.triunghiuri, len(m.v), len(m.oase)


if __name__ == "__main__":
    iesire, filtre = sys.argv[1], sys.argv[2:] or ["*"]
    t = time.time(); l = [i for i, x in enumerate(lista()) if any(fnmatch.fnmatch(x[0], q) for q in filtre)]
    with multiprocessing.Pool(os.cpu_count()) as p: rez = p.map(una, [(i, iesire) for i in l], chunksize=2)
    if len(rez) <= 60:
        for n, tr, v, o in rez: print(f"{n:22} {tr:6} triunghiuri {v:6} vârfuri {o:3} oase")
    print(f"{len(rez)} modele, {sum(r[1] for r in rez)} triunghiuri, {time.time() - t:.0f} s")
