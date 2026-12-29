#!/bin/bash
# Calea oficială Apple: compilează, semnează și instalează Zori pe iPhone și pe ceas, din Xcode. Tot el reînnoiește după 7 zile.
# Dublu-click din Finder. Nu cere și nu salvează Apple ID sau parolă: contul se adaugă doar în Xcode.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
gata() { printf '\n  %s\n\n' "$1"; [ -n "${JOC_TEST:-}" ] || read -r -p "  Apasă Enter ca să închizi. "; exit "${2:-1}"; }
printf '\n  ZORI: instalare sau reînnoire de pe Mac\n\n'
xcodebuild -version >/dev/null 2>&1 || gata "Instalează Xcode din App Store, deschide-l o dată, apoi încearcă din nou."
[ -d Joc/Resurse/Modele ] || gata "Lipsesc modelele din Joc/Resurse. Descarcă Proiect.zip din ultimul Release, nu codul simplu."

# Echipa vine din contul adăugat în Xcode și rămâne pe acest Mac.
ECHIPA=${JOC_ECHIPA:-$(defaults read com.apple.dt.Xcode IDEProvisioningTeamByIdentifier 2>/dev/null | sed -nE 's/^ *teamID = "?([A-Z0-9]{10})"?;$/\1/p' | head -1)}
[ -n "$ECHIPA" ] || { [ -n "${JOC_TEST:-}" ] || open -a Xcode; gata "În Xcode: Settings > Accounts, adaugă Apple ID-ul tău. Apoi pornește din nou fișierul acesta."; }
[ -z "${JOC_TEST:-}" ] || gata "Verificările au trecut." 0

lista=$(mktemp); xcrun devicectl list devices --json-output "$lista" >/dev/null 2>&1
citeste() { python3 - "$lista" "$1" <<'P'
import json, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    h = d.get("hardwareProperties", {})
    if h.get("platform") == sys.argv[2] and h.get("reality") != "simulated": print(d["identifier"]); break
P
}
TEL=$(citeste iOS); CEAS=$(citeste watchOS); rm -f "$lista"
[ -n "$TEL" ] || gata "Nu văd iPhone-ul. Leagă-l prin cablu, deblochează-l, apasă „Ai încredere” și pornește Developer Mode."

echo "  Compilez și semnez (câteva minute)..."
construieste() { xcodebuild -project Joc/Joc.xcodeproj -scheme "$1" -configuration Release -destination "generic/platform=$2" -derivedDataPath build/mac -allowProvisioningUpdates -allowProvisioningDeviceRegistration DEVELOPMENT_TEAM="$ECHIPA" CODE_SIGN_STYLE=Automatic build > build-mac.log 2>&1; }
construieste JocTelefon iOS || { grep -E 'error:' build-mac.log | head -5; gata "Nu a mers. Detaliile sunt în build-mac.log."; }
APP=build/mac/Build/Products/Release-iphoneos/JocTelefon.app
echo "  Instalez pe iPhone..."; xcrun devicectl device install app --device "$TEL" "$APP" >/dev/null || gata "Instalarea pe iPhone nu a mers. Verifică Developer Mode și cablul."
if [ -n "$CEAS" ]; then
  echo "  Instalez pe ceas (poate dura câteva minute)..."
  xcrun devicectl device install app --device "$CEAS" "$APP/Watch/JocCeas.app" >/dev/null || gata "Pe iPhone e gata, pe ceas nu. Deschide aplicația Watch pe iPhone și apasă Install lângă Zori."
else gata "Pe iPhone e gata. Pentru ceas: aplicația Watch de pe iPhone, apoi Install lângă Zori." 0; fi
gata "Gata. Progresul a rămas, iar semnătura ține 7 zile. Rulează din nou fișierul acesta ca s-o reînnoiești." 0
