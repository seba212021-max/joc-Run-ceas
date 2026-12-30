# Decizii

## Cerute de utilizator după document (au prioritate)
1. Cursa nu are sfârșit: alergi până pierzi, tot mai repede, până la viteza maximă atinsă după cam 15 minute. La final vezi tot ce ai adunat și ce poți îmbunătăți.
2. Peisajul se schimbă cu fiecare dintre cele 10 lumi. Lumea următoare cere facilitățile curente la maximum plus diamante. Lumile 1–3 au o facilitate, 4–6 două, 7–9 trei, iar lumea 10 are cinci. Prețurile și recompensele cresc cu lumea.
3. Diamantele plătesc și nivelul premium: fără așteptare, fără aur mult.
4. Rebirth costă diamante și dă aur x2, apoi x3, x4 și tot așa, plus o insignă nouă de fiecare dată. Înlocuiește „bonusul permanent de aur” din document.
5. Textele jocului (ceas și iPhone) sunt în engleză; înlocuiește „Interfața este în română” din document. Numele proprii alese de utilizator (Zori, Ciordilă, Ghindă, Fulg…) rămân neschimbate. Pachetul de instalare de pe PC și documentația rămân în română.

## Joc
- Viteza: 9 → 18 m/s în primele 150 s, apoi până la 28 m/s la 900 s. Documentul cerea 22 m/s la 150 s; schimbat pentru cerința 1. Generatorul păstrează cel puțin 0,7 s de reacție la orice viteză.
- Fiecare parte a unei facilități se ridică după baza ei, ca să nu plutească acoperișuri peste ruine.
- Nivelurile 3–5 au o lucrare de câteva minute, care merge și cu jocul închis; diamantele o termină pe loc.
- Personajul nou vine cu lumea lui. Costumul 4, legendar, se deschide după lumea 10.

## Grafică
- Toată lumina se calculează pe vârfuri, iar umbra este coaptă în culori. Nu există texturi: un material pe strat, deci nici atlas de comprimat, nici încărcare lentă. Așa se obțin sub 32 de desene pe cadru.
- Curbura lumii, ceața, luciul și conturul luminos stau într-un singur shader modifier de geometrie.
- Dacă un cadru se apropie de 20.000 de triunghiuri, bucata de decor din față trece la varianta simplă. Obstacolele și viteza nu se schimbă.
- Modelele sunt scrise ca scripturi Blender și se refac identic; nu stau în repository.

## Instalare
- Metoda principală: WatchBridge 0.1.10 pe Windows, cu suma verificată de `Instaleaza`. Rezerva: Mac cu Xcode.
- Proiectul joc-dungeon folosește aceleași două căi, tot neconfirmate pe un ceas adevărat.
- Reînnoirea automată din WatchBridge nu acoperă aplicația de ceas, iar programul nu are comenzi. De aceea `Reinnoieste` pregătește tot, dar semnarea cere câteva clicuri. Nu este un singur buton.
- Jocul are sub 100 MB: varietatea vine din modele, nu din fișiere mari, iar copierea pe ceas rămâne scurtă.

## Interfața premium (documentul al doilea)
- Punctul de revenire este commitul `7112ef3` (tagul `inainte-de-premium` există numai local, fiindcă mediul de lucru nu poate urca taguri). `unelte/baza.txt` ține commitul cu aceeași grafică plus instrumentul de măsurare; cu el se compară totul.
- Comparațiile rulează în CI când mesajul commitului conține `[masoara]`: cel puțin 5 rulări alternate, mediană și întindere. Simulatorul prinde regresii, nu dovedește 60 fps pe ceas.
- Un singur buton auriu pe ecran. La Construiește este cel cu aur; dacă aurul nu ajunge, dar diamantele da, devine auriu „pe loc”.
- În cursă, scorul, mesajele și sfaturile din tutorial stau în primele 75 de puncte. Cercurile power-up-urilor stau pe un rând sub picioarele personajului: zona y 75–140, unde apar obstacolele, rămâne liberă, iar lângă personaj ar fi acoperit un obstacol apropiat.
- Cifrele de pornire, în simulator, Stația spațială, Ultra: testul de 2 minute a dat 60 fps, p99 16,65 ms, 0 cadre pierdute, 36,2 MB, 18.935 de triunghiuri, 24 de desene.
- Lista ecranelor trece pe sub titlul fix, deci textul nu mai ajunge niciodată sub ceas.
- „Un singur buton auriu” pe ecranele cu mai multe butoane la fel: primul care se poate face acum. Dacă nu se poate niciunul, nu este niciun buton auriu.
- Costumele se probează la toate personajele, și la cele blocate. Cumpărarea cere personajul deblocat.

### Cele 10 îmbunătățiri grafice
- Fiecare are comutatorul ei în `Regie/Grafica.swift`. `-fara praf,contur` (aplicație) și `FARA=…` (unealta) le opresc; `tot` le oprește pe toate. Așa se compară cu aceeași aplicație.
- Conturul personajului și monedele (luciu, clipire) apar numai pe Ultra. Praful moale și paleta apar pe toate treptele: praful are mai puține triunghiuri decât cel vechi, paleta schimbă numai culorile luminii.
- Praful moale a trecut inițial limita cu 27 de triunghiuri (20.027, Orașul din nori, toate puterile deodată). Limita nu s-a schimbat: 10 bucăți de praf în loc de 16, șase laturi, iar praful vechi a fost scos din modelul comun. Maximul este 19.649, față de 19.868 fără îmbunătățiri.
- Pictogramele 3D și imaginile lumilor sunt randate dinainte din modelele jocului (`unelte/previz/pictograme.mjs`, `diorame.mjs`) și stau în repository, pentru că CI-ul nu are nevoie să le refacă.
- Cufărul: animație 2D scurtă, din două imagini. Clădirile aveau deja săritura și confetti; nu s-a mai adăugat nimic.
- Animațiile de personaj: numai gesturi de stat, câte unul de personaj. Record și înfrângere: neschimbate. Decorul apropiat și cel îndepărtat: neschimbate.
- Lada care părea agățată de cer, la scor, nu era un defect de fizică: era aruncată de hoț și cobora drept, prin dreptul scorului. Acum se rotește și iese repede de acolo; clipa aterizării și coliziunile sunt aceleași.
- „Test performanță” are „Grafica veche / nouă”: 6 minute, șase variante alternate de câte 12 s, cinci runde, într-un singur raport.
- **Măsurat în simulator, 5 rulări alternate** (rularea 52522656938; mediana, apoi întinderea). Nu spune nimic despre ceas.
  - Afișajul cursei: SwiftUI 2,99 ms de procesor [2,96–3,74], SpriteKit 3,41 ms [3,31–4,09]. Rămâne SwiftUI.
  - Meniuri, cu și fără îmbunătățire: 0 cadre pierdute ca mediană la toate. Procesor: Power-up cu pictograme 1,30 / fără 1,39 ms; Personaje cu podium 1,26 / 1,25; Acasă cu gesturi 1,41 / 1,36; Lumi cu imagini 1,33 / 1,31. Întinderile se suprapun; imaginile lumilor cer 1,9 MB în plus. Păstrate toate patru.
  - Rândurile „cufar-cu / cufar-fara” (2,75 / 2,52 ms) sunt **anulate**: opțiunea `-cufar` pornea din greșeală plimbarea prin toate meniurile. Cauza: cu două `&&` într-o singură declarație `static let a = …, b = …`, compilatorul dă celei de-a doua valoarea primei (reprodus și pe Linux, cu și fără optimizări). Era numai în unealta de captură. CI-ul verifică acum că fiecare captură arată ecranul cerut.
  - Construiește vechi 59,4 fps, 5 cadre pierdute; nou 60 fps, 0. Acasă vechi 1,35 ms, nou 1,41 ms.
  - Cursa: cu toate îmbunătățirile, mediana a fost de **18 cadre pierdute [0–37]**; fără niciuna 0 [0–7]; versiunea veche 0 [0–40]; cu oricare una scoasă 0. Neconcludent, deci nu s-a hotărât nimic pe baza ei: „toate” rula imediat după o reinstalare în 3 runde din 5, iar cifrele fiecărei rulări nu se păstrau.
  - Repetată cu 12 runde, ordine rotită, o cursă de încălzire necontorizată după fiecare instalare și cifrele fiecărei rulări scrise. Regula de păstrare este în `unelte/masurare.txt`, scrisă înainte de rulare.
  - **Rezultatul celor 12 runde** (rularea 52545855307), mediana [întinderea]: cu toate 60 fps, 0 cadre pierdute [0–3], 3,04 ms de procesor [2,68–3,89], 36,7 MB, 17.846 de triunghiuri; fără niciuna 60 fps, 0 [0–38], 3,00 ms [2,60–3,44], 36,2 MB, 18.277; versiunea veche 60 fps, 0 [0–16], 3,23 ms [2,77–4,08]. Cadre pierdute: p = 0,74; procesor: +1,4%, p = 0,78. Regula este îndeplinită: **praful, conturul, monedele și paleta rămân toate**. Cele 18 cadre pierdute de la prima măsurătoare nu s-au repetat.
  - Cufărul, măsurat acum corect: cu animație 60 fps, 0 cadre pierdute [0–0], 2,29 ms [1,76–2,66]; fără 60 fps, 0 [0–2], 2,17 ms [1,68–2,54]; p = 0,56. **Păstrat.**
  - Testul de 2 minute a ieșit totuși „Sub prag” de trei ori la rând, cu 8–22 de cadre pierdute din 7.200 și câte 1–2 peste 50 ms. Se compară separat (`unelte/doua-minute.txt`), iar raportul scrie acum secunda fiecărei întârzieri: traseul testului este fix, deci o cauză din joc ar cădea mereu în același loc.
  - **Comparația de 2 minute** (rularea 52568423042, 8 runde alternate), cadre pierdute din 7.200 pe rundă: grafica nouă 115 6 15 30 0 0 5 1; fără nimic 181 14 1 0 18 1 2 0; versiunea veche 135 38 1 0 0 66 0 38. Medii 21,5 / 27,1 / 34,8; p = 0,86 și 0,54. Nicio secundă nu se repetă în mai mult de două runde ale graficii noi, iar două runde întregi au ieșit fără niciun cadru pierdut. Regula este îndeplinită: întârzierile nu vin de la grafica nouă; apar la fel la versiunea veche și sunt cele mai multe în prima rundă, când Mac-ul abia a pornit. Peste toate rulările, secunda 110 apare de 4 ori din 17 (p = 0,07), de obicei cu un singur cadru; nu este o dovadă, dar se urmărește pe ceas.
  - Pasul unic de 6 MB apare la toate trei variantele, inclusiv la cea veche, deci nu este din cele 10 îmbunătățiri.
  - **Rulările lungi** (aceeași rulare, câte una): memoria crește o dată cu 6 MB, apoi rămâne plată: 10 minute 42,1 → 42 MB, 30 de minute 42,4 → 42,3 MB; maxim 43,2 MB. 59,5 și 59,9 fps, 284 și 185 de cadre pierdute, deci nu este încă un rezultat bun.
  - Plimbarea prin meniuri (peste 100 de schimbări în 60 s): memoria stă la 37 MB, dar 61 de cadre pierdute, 8 peste 50 ms. S-a căutat ecranul (`unelte/meniuri.txt`).
  - **Meniurile, 6 runde alternate** (rularea 52570166501, peste 100 de schimbări de ecran în 50 s), cadre pierdute din 3.000: cu îmbunătățiri 46 5 3 10 0 0; fără 3 32 83 0 11 0 (p = 0.61). Întârzierile nu țin de un ecran: cad în ture diferite, pe ecrane diferite. Două runde cu îmbunătățiri au ieșit fără niciun cadru pierdut. Memoria nu crește de la o tură la alta (37 MB; fără îmbunătățiri 33,5 MB, diferența sunt imaginile). Nimic de reparat în joc. Nu este măsurat aici: schimbarea scenei când glisezi între personaje sau lumi, pentru că măsurătoarea sare peste cadrul în care se înlocuiește scena.
