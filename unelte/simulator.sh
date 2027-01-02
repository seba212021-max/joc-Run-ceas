#!/bin/bash
# Pornește jocul pe un Apple Watch Series 10 de 46 mm din simulator și face capturile din unelte/capturi.txt.
# Utilizare: simulator.sh <JocCeas.app> <folder> [fișier cu capturi]
set -euo pipefail
APP=$1; OUT=$2; LISTA=${3:-$(dirname "$0")/capturi.txt}; mkdir -p "$OUT"; ID=ro.zori.alergare.watchkitapp
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
TIP=$(xcrun simctl list devicetypes | sed -nE 's/^Apple Watch Series 10 \(46mm\) \((.*)\)$/\1/p' | head -1)
[ -n "$TIP" ] || { echo "Lipsește tipul Series 10 (46mm)"; exit 1; }
RT=$(xcrun simctl list runtimes watchOS -j | python3 -c "import json,sys; r=[x for x in json.load(sys.stdin)['runtimes'] if x['isAvailable']]; r.sort(key=lambda x:[int(p) for p in x['version'].split('.')]); print(r[-1]['identifier'])")
D=$(xcrun simctl create "Zori S10 46" "$TIP" "$RT"); echo "Simulator: $TIP, $RT"
# În CI, capturile au ora 10–12: ceasul cu patru cifre este cel mai lat și nu are voie să atingă nimic.
if [ -n "${CI:-}" ]; then
  O=$((10 - 10#$(date -u +%H))); [ $O -ge -12 ] || O=$((O + 24)); Z="Etc/GMT$([ $O -gt 0 ] && echo "-$O" || echo "+$((-O))")"
  sudo ln -sf "/var/db/timezone/zoneinfo/$Z" /etc/localtime; echo "Fus orar: $Z, $(date +%H:%M)"
fi
xcrun simctl boot "$D"; lim 420 xcrun simctl bootstatus "$D" -b >/dev/null || echo "bootstatus a expirat"
lim 180 xcrun simctl install "$D" "$APP"
DATE="$(xcrun simctl get_app_container "$D" "$ID" data)/Documents"
lanseaza() { for k in 1 2 3; do lim 200 xcrun simctl launch --terminate-running-process "$D" "$ID" "$@" >/dev/null && return 0; echo "lansarea a expirat ($k)"; done; return 1; }
lanseaza -captura 1; sleep 15      # prima pornire încălzește simulatorul
# Prima deschidere adevărată, fără nimic salvat: alege grafica singur, apoi intră în tutorial
lanseaza; sleep 6; lim 60 xcrun simctl io "$D" screenshot "$OUT/prima-pornire-1.png" >/dev/null 2>&1; sleep 14; lim 60 xcrun simctl io "$D" screenshot "$OUT/prima-pornire-2.png" >/dev/null 2>&1
grep -vE '^\s*(#|$)' "$LISTA" > "$OUT/.lista"
while IFS='|' read -r nume secunde arg <&3; do
  rm -f "$DATE/raport.json" "$DATE/ecrane.txt"; # shellcheck disable=SC2086
  lanseaza -captura 1 $arg; sleep "$secunde"
  lim 60 xcrun simctl io "$D" screenshot "$OUT/$nume.png" >/dev/null 2>&1 || { echo "captura $nume a eșuat"; exit 1; }
  if [ -f "$DATE/raport.json" ]; then cp "$DATE/raport.json" "$OUT/$nume.json"; echo "$nume: $(cat "$OUT/$nume.json")"; else echo "$nume"; fi
  # pe un ecran cerut cu „-ecran X”, captura trebuie să arate X
  C=$(sed -nE 's/.*-ecran ([a-z]+).*/\1/p' <<< "$arg"); A=$(tail -1 "$DATE/ecrane.txt" 2>/dev/null || true)
  case "$arg" in *perf*|*tutorial*|*rebirth*) C="" ;; esac
  [ -z "$C" ] || [ "$A" = "$C" ] || { echo "captura $nume arată ecranul „$A”, nu „$C”"; exit 1; }
done 3< "$OUT/.lista"
rm -f "$OUT/.lista"
# Actualizarea: un progres avansat, salvat de joc, trebuie să rămână întreg după o instalare peste
lanseaza -captura 1 -lume 4; sleep 6
radacina() { xcrun simctl get_app_container "$D" "$ID" data; }
Z="$(radacina)/Library/Application Support/Zori"; rm -rf "$Z"; mkdir -p "$Z"; xcrun simctl terminate "$D" "$ID"; cp "$(radacina)/tmp/captura/"* "$Z/"
S1=$(cd "$Z" && cat -- * | shasum); lim 180 xcrun simctl install "$D" "$APP"
S2=$(cd "$(radacina)/Library/Application Support/Zori" && cat -- * | shasum)
[ "$S1" = "$S2" ] && echo "Instalarea peste: progresul este neschimbat" || { echo "Instalarea peste a schimbat progresul"; exit 1; }
lanseaza; sleep 12; lim 60 xcrun simctl io "$D" screenshot "$OUT/dupa-actualizare.png" >/dev/null 2>&1
lim 90 xcrun simctl spawn "$D" log show --last 15m --predicate 'process == "JocCeas"' 2>/dev/null | grep -iE 'shader|scenekit|metal|fatal' | grep -iE 'error|fail|fatal' | sort -u -k4 | head -20 > "$OUT/erori.txt" || true
if [ -s "$OUT/erori.txt" ]; then cat "$OUT/erori.txt"; else rm -f "$OUT/erori.txt"; fi
xcrun simctl delete "$D"
C=$(find ~/Library/Logs/DiagnosticReports -name 'JocCeas*' -newer "$OUT/prima-pornire-1.png" 2>/dev/null || true)
[ -z "$C" ] && echo "Nicio oprire neașteptată a jocului" || { echo "Jocul s-a oprit: $C"; head -c 3000 "$(head -1 <<< "$C")"; exit 1; }
[ ! -f "$OUT/erori.txt" ]
