#!/bin/bash
# Pornește proba pe un Apple Watch Series 10 de 46 mm din simulator, face capturi și citește contorul de cadre.
# Utilizare: simulator.sh <ProbaCeas.app> <folder>
set -euo pipefail
APP=$1; OUT=$2; mkdir -p "$OUT"; ID=ro.zori.alergare.watchkitapp
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
TIP=$(xcrun simctl list devicetypes | sed -nE 's/^Apple Watch Series 10 \(46mm\) \((.*)\)$/\1/p' | head -1)
[ -n "$TIP" ] || { echo "Lipsește tipul Series 10 (46mm)"; xcrun simctl list devicetypes; exit 1; }
RT=$(xcrun simctl list runtimes watchOS -j | python3 -c "import json,sys; r=[x for x in json.load(sys.stdin)['runtimes'] if x['isAvailable']]; r.sort(key=lambda x:[int(p) for p in x['version'].split('.')]); print(r[-1]['identifier'])")
D=$(xcrun simctl create "Proba S10 46" "$TIP" "$RT"); echo "Simulator: $TIP, $RT"
xcrun simctl boot "$D"; lim 420 xcrun simctl bootstatus "$D" -b >/dev/null || echo "bootstatus a expirat"
lim 180 xcrun simctl install "$D" "$APP"
for k in 1 2 3; do lim 200 xcrun simctl launch "$D" "$ID" && break; echo "lansarea a expirat ($k)"; [ "$k" -lt 3 ] || exit 1; done
sleep 25
for i in 1 2; do lim 60 xcrun simctl io "$D" screenshot "$OUT/ceas-$i.png"; sleep 1.3; done
sips -g pixelWidth -g pixelHeight "$OUT/ceas-1.png"
F="$(xcrun simctl get_app_container "$D" "$ID" data)/Documents/proba.json"
cp "$F" "$OUT/proba.json"; cat "$OUT/proba.json"
# erori de shader, dacă există
lim 60 xcrun simctl spawn "$D" log show --last 3m --predicate 'process == "ProbaCeas"' 2>/dev/null | grep -iE 'shader|scenekit|metal' | grep -iE 'error|fail' | head -20 | tee "$OUT/erori-shader.txt" || true
[ -s "$OUT/erori-shader.txt" ] && { echo "Erori de shader"; exit 1; } || rm -f "$OUT/erori-shader.txt"
cmp -s "$OUT/ceas-1.png" "$OUT/ceas-2.png" && { echo "Imaginea stă pe loc"; exit 1; }
python3 - "$OUT/proba.json" <<'P'
import json, sys
p = json.load(open(sys.argv[1]))
assert p["cadre"] > 60 and p["ecran"] == "416x496 px", p
P
xcrun simctl delete "$D"
