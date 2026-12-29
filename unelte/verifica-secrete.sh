#!/bin/bash
# Oprește secretele și datele personale înainte să ajungă în repository-ul public.
# Utilizare: verifica-secrete.sh            caută în tot istoricul ramurii curente
#            verifica-secrete.sh <interval> caută doar în commiturile din interval (de exemplu origin/main..HEAD)
#            verifica-secrete.sh --proba    verifică dacă paznicul chiar prinde secretele
set -euo pipefail

NUME='\.(p12|pfx|cer|certSigningRequest|key|pem|p8|mobileprovision|provisionprofile|mobiledevicepair(ing)?|ipa)$|(^|/)\.env(\.|$)|pairing[^/]*\.plist$'
TEXT='-----BEGIN [A-Z ]*PRIVATE KEY'                         # chei private
TEXT+='|\bgh[pousr]_[A-Za-z0-9]{36}|\bgithub_pat_[A-Za-z0-9_]{40}|\bAKIA[0-9A-Z]{16}\b|\bsk-ant-[A-Za-z0-9-]{20}'   # tokenuri
TEXT+='|\b0000[0-9A-Fa-f]{4}-[0-9A-Fa-f]{16}\b'               # UDID de iPhone sau ceas
TEXT+='|Escrow[B]ag|HostPrivate[K]ey'                         # fișiere de asociere
TEXT+='|DEVELOPMENT_TEAM\s*=\s*"?[A-Z0-9]{10}\b'              # echipa de semnare
TEXT+='|(?<![a-z-])[a-z]{4}-[a-z]{4}-[a-z]{4}-[a-z]{4}(?![a-z-])'   # parolă specifică de aplicație Apple
TEXT+='|\b[A-Za-z0-9._%+-]+@(?!users\.noreply\.github\.com|anthropic\.com|example\.com)[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}\b'

cauta() {
  local rau=0 gasit
  gasit=$(git log --format= --name-only --diff-filter=d "$1" | sort -u | grep -P "$NUME" || true)
  [ -z "$gasit" ] || { echo "Fișiere interzise:"; echo "$gasit"; rau=1; }
  # se arată numai locul, nu și secretul
  gasit=$(git log -p -m --no-color --format='commit %h' "$1" | awk '/^commit /{c=$2} /^\+\+\+ /{f=substr($0,7);next} /^\+/{print c" "f"\t"substr($0,2)}' | { grep -P "\t.*($TEXT)" || true; } | cut -f1 | sort -u)
  [ -z "$gasit" ] || { echo "Text care seamănă cu un secret (commit, fișier):"; echo "$gasit"; rau=1; }
  return $rau
}

if [ "${1:-}" = --proba ]; then
  z=$(printf '0%.0s' {1..16}); a=$(printf 'A%.0s' {1..36})
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT; cd "$d"; git init -q; git config user.name proba; git config user.email proba@example.com
  n=0
  incearca() { # incearca <prins|liber> <fișier> <conținut>
    git checkout -q --orphan "r$n"; git rm -rfq --cached . 2>/dev/null || true; rm -f ./*; n=$((n+1))
    printf '%s\n' "$3" > "$2"; git add -f "$2"; git commit -qm proba
    if cauta HEAD >/dev/null; then r=liber; else r=prins; fi
    [ "$r" = "$1" ] || { echo "PAZNICUL A GREȘIT la $2: $r, trebuia $1"; exit 1; }
  }
  incearca prins cheie.txt "-----BEGIN RSA PRIVATE ""KEY-----"
  incearca prins token.txt "ghp""_$a"
  incearca prins udid.txt "00008""310-$z"
  incearca prins mail.txt "cineva""@gmail.com"
  incearca prins parola.txt "abcd-""efgh-ijkl-mnop"
  incearca prins echipa.txt "DEVELOPMENT_TEAM = ""ABCDE12345;"
  incearca prins semnare.p12 "x"
  incearca prins a.mobileprovision "x"
  incearca liber curat.txt "Text obișnuit, bot@users.noreply.github.com, DEVELOPMENT_TEAM = \"\""
  echo "Paznicul a trecut toate cele $n probe."
  exit 0
fi

cauta "${1:-HEAD}" || { echo; echo "Oprit: scoate datele de mai sus înainte de a publica."; exit 1; }
echo "Niciun secret găsit."
