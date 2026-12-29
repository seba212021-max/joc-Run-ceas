#!/bin/bash
# Compară variante în simulatorul de Series 10: rulări alternate, apoi mediana și întinderea fiecărei cifre.
# Utilizare: masoara.sh <listă> <runde> [nume=aplicație.app …]
# Lista are pe linie: nume|aplicație|secunde|argumente. Prima linie este varianta de comparat.
set -euo pipefail
LISTA=$1; RUNDE=$2; shift 2; ID=ro.zori.alergare.watchkitapp; OUT=$(mktemp -d)
app() { local n=$1; shift; for x in "$@"; do [ "${x%%=*}" = "$n" ] && echo "${x#*=}"; done; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
TIP=$(xcrun simctl list devicetypes | sed -nE 's/^Apple Watch Series 10 \(46mm\) \((.*)\)$/\1/p' | head -1)
RT=$(xcrun simctl list runtimes watchOS -j | python3 -c "import json,sys; r=[x for x in json.load(sys.stdin)['runtimes'] if x['isAvailable']]; r.sort(key=lambda x:[int(p) for p in x['version'].split('.')]); print(r[-1]['identifier'])")
D=$(xcrun simctl create "Zori masurat" "$TIP" "$RT"); xcrun simctl boot "$D"; lim 420 xcrun simctl bootstatus "$D" -b >/dev/null || true
ACUM=""
# După fiecare instalare urmează o cursă care nu se numără: prima pornire pregătește shaderele și ar strica cifrele variantei de după ea.
pune() {
  [ "$ACUM" = "$1" ] && return 0
  lim 180 xcrun simctl install "$D" "$(app "$1" "${@:2}")"; ACUM=$1
  lim 200 xcrun simctl launch --terminate-running-process "$D" "$ID" -captura 1 -ecran cursa -greu 1 -bot 1 >/dev/null || true; sleep 18
}
grep -vE '^\s*(#|$)' "$LISTA" > "$OUT/lista"
IFS='|' read -r _ a _ _ < "$OUT/lista"; pune "$a" "$@"
for k in 1 2 3; do lim 200 xcrun simctl launch --terminate-running-process "$D" "$ID" -captura 1 >/dev/null && break; done; sleep 25
for i in $(seq "$RUNDE"); do
  # fiecare rundă începe cu altă variantă, iar cele pare merg invers, ca nicio variantă să nu aibă mereu același loc
  N=$(wc -l < "$OUT/lista"); K=$(((i - 1) / 2 * 3 % N)); { tail -n +$((K + 1)) "$OUT/lista"; head -n "$K" "$OUT/lista"; } > "$OUT/runda"
  if [ $((i % 2)) = 0 ]; then tail -r "$OUT/runda" > "$OUT/invers"; mv "$OUT/invers" "$OUT/runda"; fi
  while IFS='|' read -r nume a sec arg <&3; do
    pune "$a" "$@"; F="$(xcrun simctl get_app_container "$D" "$ID" data)/Documents/raport.json"; rm -f "$F"
    # shellcheck disable=SC2086
    lim 200 xcrun simctl launch --terminate-running-process "$D" "$ID" -captura 1 -masoara "$sec" $arg >/dev/null || true
    for _ in $(seq $((sec + 40))); do [ -s "$F" ] && break; sleep 1; done
    if [ -s "$F" ]; then cp "$F" "$OUT/${nume}__$i.json"; else echo "fără raport: $nume, runda $i"; fi
  done 3< "$OUT/runda"
done
xcrun simctl delete "$D"
python3 "$(dirname "$0")/masoara.py" "$OUT" "$OUT/lista"
