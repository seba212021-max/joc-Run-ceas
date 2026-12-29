"""Drumurile, obstacolele, șefii și cerurile celor 10 lumi. Fiecare lume este un modul `lume_N` cu aceeași structură."""
import importlib

OBSTACOLE = dict(raze=32, distanta=1.4, tarie=.7)
ROTITE = {"plin_3", "jos_1", "plin_4"}      # se rostogolesc, deci se văd din toate părțile


def lista():
    r = []
    for i in range(10):
        try: L = importlib.import_module(f"lume_{i}")
        except ModuleNotFoundError: continue
        for v in range(6):      # 0–2 prima secțiune, 3–5 a doua
            r.append((f"l{i}_drum_{v}", L.drum, (v,), dict(raze=40, distanta=2.6, tarie=.72, sol=False, det=.72, fix=True)))
            r.append((f"l{i}_drum_{v}_d", L.drum, (v,), dict(raze=24, distanta=2.6, tarie=.72, sol=False, det=.55, fix=True)))
        for nume, f, *a in L.OBIECTE:
            r.append((f"l{i}_{nume}", f, tuple(a), dict(OBSTACOLE, fix=nume not in ROTITE)))
            r.append((f"l{i}_{nume}_d", f, tuple(a), dict(OBSTACOLE, raze=20, fix=nume not in ROTITE, det=.5)))
        r.append((f"l{i}_sef", L.sef, (), dict(raze=48, distanta=1.5, tarie=.7, sol=False)))
        r.append((f"l{i}_cer", L.cer, (), dict(coace=False, det=.6)))
    return r
