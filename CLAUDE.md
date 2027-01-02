# Zori: endless runner 3D pentru Apple Watch Series 10 (46 mm)

Răspunsurile către utilizator sunt în română, scurte, bune de citit pe telefon. Spune mereu separat: testat automat, văzut în simulator, măsurat pe ceas, neverificat. Până la raportul de pe ceas scrii „60 fps: neverificat pe ceas”.

## Comenzi
- `unelte/swift.sh test --parallel` – testele logicii (folosește Docker dacă nu există Swift local).
- `unelte/trasee.sh 10000` – 10.000 de trasee pe lume, verificate de solver.
- `unelte/resurse.sh` – construiește toate modelele și sunetele în `Joc/Resurse` (cere `pip install bpy==5.3.1 numpy imageio-ffmpeg`).
- `cd Pachete/RunnerCore && .build/release/unealta buget <modele> 900` – triunghiuri și desene, toate lumile și treptele. Alte comenzi: `economie`, `curse`, `arata`, `cadre`, `vitrina`.
- `unelte/alocari.sh <modele>` – 0 alocări pe cadru în cursă (după `build -c release`).
- `unelte/previz/` – desenează cadrele în Chromium cu aceleași formule ca pe ceas; te uiți la imagini înainte de CI.
- Pictogramele și imaginile lumilor din `Assets.xcassets` se refac cu `node unelte/previz/pictograme.mjs <modele> Joc/Ceas/Assets.xcassets` și `diorame.mjs` (cadrele `f0` din `unealta vitrina`).
- `Regie/Grafica.swift` = comutatoarele îmbunătățirilor grafice; `[masoara]` în mesajul commitului rulează comparațiile din `unelte/masurare.txt`, `doua-minute.txt`, `meniuri.txt` și `durata.txt`; `[masoara meniuri]`, `[masoara doua-minute]` sau `[masoara durata]` numai una. Prima rundă de după pornirea Mac-ului are aproape mereu cadre pierdute, la orice variantă: compară perechi, nu cifre singure.
- Aplicația se compilează doar pe macOS, deci în CI (`.github/workflows/joc.yml`). Capturile și build-ul ultimei rulări ajung în pre-release-ul `lucru`. `[lansare]` în mesajul commitului publică o versiune adevărată.

## Arhitectura
- `Pachete/RunnerCore/Sources/RunnerCore` – Swift pur: simulare cu pas fix, generator, solver, bot, economie, salvare. Fără SceneKit, SwiftUI sau WatchKit. Toate valorile sunt în `Reglaje.swift` și `Economie.swift`.
- `Sources/Regie` – transformă starea cursei într-un `Cadru` (modele, poziții, oase, cameră, atmosferă). `Teme.swift` = ce modele cere fiecare lume.
- `Joc/Ceas` – aplicația de ceas. `RandareSceneKit` implementează `GameRenderer`; `Motor` leagă ecranul de joc pe firul de randare; `Joc` ține starea ecranelor.
- `Joc/Telefon` – gazda iPhone: copii ale progresului, rapoarte, zilele rămase.
- `unelte/modele` – scripturile Blender: `trusa.py` (unelte), `lume_N.py` (traseu), `cladiri*.py`, `personaje*.py`, `comune.py`.
- `pachet-acasa/` – Instaleaza, Reinnoieste, CITESTE, varianta de Mac. `descarca.ps1` trebuie să fie identic pe ramura `verificare`, de unde îl ia comanda din README.

## Bugete (CI eșuează dacă sunt depășite)
20.000 de triunghiuri, 50 de desene, 120 de particule, simulare sub 1 ms pe cadru, 0 alocări pe cadru în cursă. Pe ceas: procesor sub 7 ms, grafică sub 12 ms, memorie sub 150 MB.

## Reguli
- Rezoluția rămâne cea nativă. La cald se taie doar particule, decor, antialiasing, distanță.
- Regula culorilor în toate lumile: galben = sari, albastru = aluneci, roșu cu X = ocolești.
- Textele din joc (ceas și iPhone) sunt în engleză; numele proprii rămân cum sunt.
- Personaje, nume, modele, sunete originale. Fără dependențe în joc, App Groups, iCloud, Game Center, push, widget-uri.
- Repository public: fără Apple ID, parole, certificate, profile, UDID-uri, date personale. `unelte/verifica-secrete.sh` rulează în CI și înainte de push.
- Nu schimba `ro.zori.alergare` și `ro.zori.alergare.watchkitapp`: progresul depinde de ele. Orice câmp nou în `Progres` are valoare implicită și test de migrare.
- Pe ceas `Int` are 32 de biți (arm64_32). La `@Observable`, câte o variabilă pe rând; la fel la `static let` cu `&&` (a doua ar primi valoarea primei).
- Deciziile se notează în `DECISIONS.md`.
