#!/bin/bash
# Cere 0 alocări de memorie pe cadru în cursă: simularea și regia, după primul minut, în fiecare lume.
# Utilizare: alocari.sh <folder cu modele>. Cere unealta compilată cu -c release.
set -euo pipefail
cd "$(dirname "$0")/.."; M=$(cd "${1:-Joc/Resurse/Modele}" && pwd)
C='clang -O2 -shared -fPIC -o /tmp/alocari.so /u/alocari.c && LD_PRELOAD=/tmp/alocari.so .build/release/unealta alocari /m'
if command -v swift >/dev/null; then cd Pachete/RunnerCore; C=${C//\/u\//../../unelte/}; bash -c "${C/ \/m/ $M}"
else docker run --rm --network none -v "$PWD/Pachete/RunnerCore":/w -v "$PWD/unelte":/u -v "$M":/m -w /w swift:6.2-noble bash -c "$C"; fi
