"""Tabelul comparației: mediana [minim–maxim] pe rulări. Utilizare: masoara.py <folder cu nume__runda.json> <lista>"""
import glob, json, re, statistics as st, sys
C = [("fps", lambda r: r["total"]["fps"]), ("p95 ms", lambda r: r["total"]["p95ms"]), ("p99 ms", lambda r: r["total"]["p99ms"]), ("pierdute", lambda r: r["total"]["pierdute"]), ("peste 50 ms", lambda r: r["total"]["peste50ms"]),
     ("joc ms", lambda r: r["msProcesorPeCadru"]), ("procesor ms", lambda r: r["msProcesorToatePeCadru"]), ("memorie MB", lambda r: r["memorieMaximaMB"]), ("mem. început", lambda r: r.get("memorieInceputMB") or 0), ("mem. sfârșit", lambda r: r.get("memorieSfarsitMB") or 0), ("triunghiuri", lambda r: r["triunghiuriMaxim"]), ("desene", lambda r: r["deseneMaxim"])]
print("TABEL varianta | rulări | " + " | ".join(c for c, _ in C))
for l in open(sys.argv[2]):
    n = l.split("|")[0]; R = [json.load(open(f)) for f in sorted(glob.glob(f"{glob.escape(sys.argv[1])}/{glob.escape(n)}__*.json"), key=lambda f: int(re.search(r"__(\d+)", f)[1]))]
    if not R: print("TABEL", n, "| 0"); continue
    v = [[f(r) for r in R] for _, f in C]
    print(f"TABEL {n} | {len(R)} | " + " | ".join(f"{st.median(x):g} [{min(x):g}–{max(x):g}]" for x in v))
    for c, k in (("pierdute", 3), ("fps", 0), ("procesor ms", 6), ("cel mai lung ms", None)):
        print(f"TABEL   {n} pe runde, {c}:", *(f"{x:g}" for x in (v[k] if k is not None else [r["total"]["celMaiLungMs"] for r in R])))
    if any(r.get("intarzieri") for r in R): print(f"TABEL   {n} cadre întârziate pe runde (secunda:ms):", " | ".join(" ".join(f"{a:g}:{b:g}" for a, b in r.get("intarzieri") or []) or "-" for r in R))
    for r in R:
        if len(r.get("memorieInTimp") or []) > 2: print(f"TABEL   {n} memorie în timp:", *r["memorieInTimp"])
