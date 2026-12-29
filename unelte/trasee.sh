#!/bin/bash
# Verifică în paralel <câte> trasee pentru fiecare lume (implicit 10000). Iese cu eroare dacă un traseu nu are soluție.
set -euo pipefail
cd "$(dirname "$0")/.."; unelte/swift.sh build -c release 2>&1 | { grep -E 'error' || true; }
if command -v swift >/dev/null; then R="Pachete/RunnerCore/.build/release/unealta"; else R="docker run --rm --network none -v $PWD/Pachete/RunnerCore:/w -w /w swift:6.2-noble .build/release/unealta"; fi
seq 0 9 | xargs -P 4 -I{} $R trasee "${1:-10000}" {}
