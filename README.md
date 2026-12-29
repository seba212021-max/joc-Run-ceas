# Joc endless runner 3D pentru Apple Watch

Stadiu: **verificare**. Aici este doar o aplicație de probă; jocul nu a fost început.

## Descarcă pe PC (Windows)

1. Apasă tasta Windows, scrie `powershell` și deschide **Windows PowerShell**.
2. Copiază comanda, lipește-o cu clic dreapta și apasă Enter:

```powershell
irm https://raw.githubusercontent.com/seba212021-max/joc-Run-ceas/verificare/descarca.ps1 | iex
```

Pe Desktop apare folderul **JocCeas**, cu `JocCeas.ipa` (iPhone + ceas), folderul `Proiect` și folderul `Setari`. Comanda verifică singură fișierele. Rulată din nou, actualizează tot, în afară de `Setari`.

Alt folder? Scrie întâi linia aceasta, cu locul dorit, apoi comanda de mai sus:

```powershell
$env:JOC_FOLDER = 'D:\Jocuri\JocCeas'
```

Comanda nu depinde de nicio conversație cu Claude.

## Siguranță

Repository-ul este public. Nu pune aici Apple ID, parole, certificate, profile de semnare, UDID-uri sau fișiere de asociere. Paznicul `unelte/verifica-secrete.sh` rulează în CI și, dacă pornești `git config core.hooksPath .githooks`, și înainte de fiecare push.
