# Zori: alergare 3D pentru Apple Watch

Un endless runner pentru Apple Watch Series 10 de 46 mm: 10 lumi, 10 personaje, 23 de facilități de construit, șefi, misiuni și rebirth. Textele jocului sunt în engleză. Se instalează cu un Apple ID gratuit și se reînnoiește la 7 zile.

**60 fps: neverificat pe ceas.** Până acum jocul a rulat doar în simulator.

## 1. Descarcă pe PC (Windows)

1. Apasă tasta Windows, scrie `powershell` și deschide **Windows PowerShell**.
2. Copiază comanda, lipește-o cu clic dreapta și apasă Enter:

```powershell
irm https://raw.githubusercontent.com/seba212021-max/joc-Run-ceas/verificare/descarca.ps1 | iex
```

Pe Desktop apare folderul **JocCeas**. Alt folder? Scrie întâi `$env:JOC_FOLDER = 'D:\Jocuri\JocCeas'`, apoi comanda.

Aceeași comandă aduce și versiunile noi. Nu atinge folderele `Setari` și `Unelte`.

## 2. Instalează

Îți trebuie: Windows 10 22H2 sau 11, cablu, iPhone-ul asociat cu **un singur** ceas și **Apple Devices** din Microsoft Store.

1. Deschide Apple Devices, leagă iPhone-ul și apasă **Ai încredere**.
2. Dublu-click pe **Instaleaza** din folderul JocCeas. Verifică PC-ul, descarcă WatchBridge și îl pornește.
3. Urmează pașii din fereastră: ceasul, Developer Mode, Apple ID, `JocCeas.ipa`.
4. Pe iPhone: Settings > General > VPN & Device Management > Apple ID-ul tău > **Trust**.
5. Deschide Zori pe iPhone, apoi pe ceas.

Apple ID-ul și parola le scrii doar în WatchBridge. E un program neoficial, iar pe Series 10 nu avem încă o confirmare.

**Ai un Mac cu Xcode?** Dublu-click pe `Proiect/pachet-acasa/Instaleaza-pe-Mac.command`. E calea oficială și cea mai sigură.

## 3. Reînnoiește la 7 zile

1. **Nu șterge jocul.** Progresul stă în el.
2. Leagă iPhone-ul și dă dublu-click pe **Reinnoieste**.
3. În WatchBridge: același Apple ID, același `JocCeas.ipa`, instalare peste.

Nu e un singur buton: semnarea mai cere câteva clicuri în WatchBridge. Jocul te anunță cu o zi înainte, iar în Settings vezi câte zile mai ai.

## 4. Testul de performanță

1. Încarcă ceasul peste 50% și oprește Low Power Mode.
2. Pe ceas: Menu > Settings > Performance test > **2-minute test**, apoi **10-minute test**.
3. În același loc: **Old / new graphics**, 6 minute. Compară singur grafica veche cu fiecare îmbunătățire.
4. Pe iPhone, în Zori, deschide raportul, apasă **Copy** și trimite-l lui Claude.

## Dacă ceva nu merge

| Ce vezi | Ce faci |
| --- | --- |
| Nu vede iPhone-ul | Deblochează-l, pornește Apple Devices, încearcă alt cablu. |
| Untrusted Developer | Pasul 4 de la Instalează. |
| Jocul nu mai pornește | Au trecut cele 7 zile: Reinnoieste. |
| Limită de App ID-uri sau aplicații | Contul gratuit permite 3 aplicații și 10 identificatori pe săptămână. Așteaptă sau șterge altă aplicație instalată așa. |
| Progres pierdut | În Zori pe iPhone, atinge o copie și apasă **Send to watch**. |

## Siguranță

Repository-ul este public. Nu pune aici Apple ID, parole, certificate, profile de semnare, UDID-uri sau fișiere de asociere. `unelte/verifica-secrete.sh` rulează la fiecare push.

Codul jocului este pe ramura `claude/relaxed-euler-djmeyw`. Ramura aceasta păstrează comanda de descărcare și aplicația de probă de la început.
