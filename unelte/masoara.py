"""Tabelul comparației: mediana [minim–maxim] pe rulări. Utilizare: masoara.py <folder cu nume__runda.json> <lista>"""
import glob, json, statistics as st, sys
C = [("fps", lambda r: r["total"]["fps"]), ("p95 ms", lambda r: r["total"]["p95ms"]), ("p99 ms", lambda r: r["total"]["p99ms"]), ("pierdute", lambda r: r["total"]["pierdute"]), ("peste 50 ms", lambda r: r["total"]["peste50ms"]),
     ("joc ms", lambda r: r["msProcesorPeCadru"]), ("procesor ms", lambda r: r["msProcesorToatePeCadru"]), ("memorie MB", lambda r: r["memorieMaximaMB"]), ("mem. început", lambda r: r.get("memorieInceputMB") or 0), ("mem. sfârșit", lambda r: r.get("memorieSfarsitMB") or 0), ("triunghiuri", lambda r: r["triunghiuriMaxim"]), ("desene", lambda r: r["deseneMaxim"])]
print("TABEL varianta | rulări | " + " | ".join(c for c, _ in C))
for l in open(sys.argv[2]):
    n = l.split("|")[0]; R = [json.load(open(f)) for f in sorted(glob.glob(f"{glob.escape(sys.argv[1])}/{glob.escape(n)}__*.json"))]
    if not R: print("TABEL", n, "| 0"); continue
    v = [[f(r) for r in R] for _, f in C]
    print(f"TABEL {n} | {len(R)} | " + " | ".join(f"{st.median(x):g} [{min(x):g}–{max(x):g}]" for x in v))
