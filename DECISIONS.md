# Decizii

## Cerute de utilizator după document (au prioritate)
1. Cursa nu are sfârșit: alergi până pierzi, tot mai repede, până la viteza maximă atinsă după cam 15 minute. La final vezi tot ce ai adunat și ce poți îmbunătăți.
2. Peisajul se schimbă cu fiecare dintre cele 10 lumi. Lumea următoare cere facilitățile curente la maximum plus diamante. Lumile 1–3 au o facilitate, 4–6 două, 7–9 trei, iar lumea 10 are cinci. Prețurile și recompensele cresc cu lumea.
3. Diamantele plătesc și nivelul premium: fără așteptare, fără aur mult.
4. Rebirth costă diamante și dă aur x2, apoi x3, x4 și tot așa, plus o insignă nouă de fiecare dată. Înlocuiește „bonusul permanent de aur” din document.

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
