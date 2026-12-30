#!/bin/bash
# Compilează gazda iPhone pentru simulator, o pornește și face o captură. Utilizare: simulator-telefon.sh <folder>
set -euo pipefail
mkdir -p "$1"; lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
xcodebuild -project Joc/Joc.xcodeproj -scheme JocTelefon -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath build/tel ARCHS=arm64 CODE_SIGNING_ALLOWED=NO build 2>&1 | tee "$1/tel.log" | grep -E 'error:|\*\*' || { tail -40 "$1/tel.log"; exit 1; }
rm -f "$1/tel.log"
D=$(xcrun simctl list devices available -j | python3 -c "import json,sys; print([d['udid'] for r,l in sorted(json.load(sys.stdin)['devices'].items()) if 'iOS' in r for d in l if d['name'].startswith('iPhone')][-1])")
xcrun simctl boot "$D"; lim 480 xcrun simctl bootstatus "$D" -b >/dev/null
lim 120 xcrun simctl install "$D" build/tel/Build/Products/Release-iphonesimulator/JocTelefon.app
lim 120 xcrun simctl launch "$D" ro.zori.alergare -captura 1; sleep 8
lim 180 xcrun simctl io "$D" screenshot "$1/telefon.png"
