import XCTest
@testable import RunnerCore

final class ProgresTests: XCTestCase {
    var folder: URL!
    override func setUp() { folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString) }
    override func tearDown() { try? FileManager.default.removeItem(at: folder) }

    func plin() -> Progres { var p = Progres(); p.aur = 1234; p.diamante = 55; p.lumi = 4; p.personaje = 4; p.lume = .insula; p.cladiri[0] = [5, 5, 5, 5, 5, 5]; p.cladiri[3][2] = 2; p.santiere[3][1] = 5000; p.seturi = 6; p.misiuni = Misiune.set(6); return p }

    func testDusIntors() throws { XCTAssertEqual(try Salvare.citeste(Salvare.scrie(plin())), plin()) }

    func testOriceStricaciuneEsteVazuta() throws {
        let bun = try Salvare.scrie(plin())
        for i in stride(from: 0, to: bun.count, by: 7) {
            var d = bun; d[i] ^= 0x15
            XCTAssertThrowsError(try Salvare.citeste(d), "octetul \(i)")
            XCTAssertThrowsError(try Salvare.citeste(bun.prefix(i)))
        }
        XCTAssertThrowsError(try Salvare.citeste(Data()))
    }

    func testIntrerupereInTimpulScrierii() throws {
        let d = Depozit(folder: folder)
        XCTAssertEqual(d.incarca().1, .nou)
        var p = plin(); try d.scrie(p)
        p.aur = 2000; try d.scrie(p)
        XCTAssertEqual(d.incarca().0.aur, 2000)
        // 1. oprit cât scria fișierul temporar
        try Data("ZORI 2 1".utf8).write(to: d.temporar); XCTAssertEqual(d.incarca().0.aur, 2000)
        // 2. oprit după ce versiunea veche a devenit rezervă
        try FileManager.default.moveItem(at: d.principal, to: folder.appendingPathComponent("x"))
        let (r, s) = d.incarca(); XCTAssertEqual(s, .rezerva); XCTAssertEqual(r.aur, 1234)
        // 3. principal stricat: se citește rezerva, iar următoarea scriere nu o strică
        try Data("gunoi\n{}".utf8).write(to: d.principal); XCTAssertEqual(d.incarca().1, .rezerva)
        p.aur = 3000; try d.scrie(p); XCTAssertEqual(d.incarca().0.aur, 3000); XCTAssertEqual(try Salvare.citeste(Data(contentsOf: d.rezerva)).aur, 1234)
    }

    func testMigrareDeLaVersiunea1() throws {
        var plat = [Int](repeating: 0, count: 60); plat[0] = 5; plat[7] = 3
        let corp = try JSONSerialization.data(withJSONObject: ["aur": 900, "lumi": 2, "cladiri": plat, "niveluri": [2, 1, 1, 1, 1]])
        let p = try Salvare.citeste(Data("ZORI 1 \(Salvare.crc32(corp))\n".utf8) + corp)
        XCTAssertEqual(p.aur, 900); XCTAssertEqual(p.lumi, 2); XCTAssertEqual(p.cladiri[0][0], 5); XCTAssertEqual(p.cladiri[1][1], 3); XCTAssertEqual(p.cladiri.count, 23); XCTAssertEqual(p.cladiri[4], [0, 0, 0]); XCTAssertEqual(p.niveluri[0], 2)
        XCTAssertEqual(p.misiuni.count, 3); XCTAssertEqual(p.chei, 2)
    }

    /// Un joc mai vechi nu suprascrie în tăcere o salvare mai nouă.
    func testVersiuneMaiNoua() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let d = Depozit(folder: folder), corp = Data("{}".utf8)
        try (Data("ZORI 99 \(Salvare.crc32(corp))\n".utf8) + corp).write(to: d.principal)
        XCTAssertEqual(d.incarca().1, .versiuneMaiNoua)
    }

    func testValoriCiudateSuntReparate() throws {
        let corp = Data(#"{"aur":-5,"lumi":99,"personaj":42,"cladiri":[[9,-1]],"niveluri":[77],"lume":7,"costumAles":[3]}"#.utf8)
        let p = try Salvare.citeste(Data("ZORI 2 \(Salvare.crc32(corp))\n".utf8) + corp)
        XCTAssertEqual(p.aur, 0); XCTAssertEqual(p.lumi, 10); XCTAssertEqual(p.personaj, 0); XCTAssertEqual(p.cladiri[0], [5, 0, 0, 0, 0, 0])
        XCTAssertEqual(p.cladiri.count, 23); XCTAssertEqual(p.niveluri, [10, 1, 1, 1, 1]); XCTAssertEqual(p.costumAles[0], 0)
    }

    /// O lucrare rămasă pornită la o parte terminată se închide, nu oprește jocul.
    func testLucrareLaMaximum() {
        var p = Progres(); p.cladiri[0][1] = 5; p.santiere[0][1] = 5000
        XCTAssertEqual(p.terminaLucrari(acum: 10), 0); XCTAssertEqual(p.cladiri[0][1], 5); XCTAssertFalse(p.seLucreaza(Facilitate.toate[0], 1))
    }

    /// Un jucător care apasă orice, oricând, cu ceasul mutat înainte și înapoi: nimic nu iese din limite și orice stare se salvează la fel.
    func testApasariLaIntamplare() throws {
        for samanta in 0..<20 as Range<UInt64> {
            var p = Progres(), z = Zar(samanta + 1), acum = 1_800_000_000.0, renasteri = 0
            func n(_ k: Int) -> Int { Int(z.urmator() % UInt64(k)) }
            for pas in 0..<15_000 {
                let aici = Facilitate.din(Lume(rawValue: p.lumi - 1)!), f = n(4) == 0 ? Facilitate.toate[n(23)] : aici[n(aici.count)], i = n(f.parti.count), zi = Int(acum / 86_400)
                switch n(15) {
                case 0: p.primeste(Recompensa(aur: n(40_000), diamante: n(60), chei: n(4), fragmente: n(30)))
                case 1, 2, 3: _ = p.construieste(f, i, acum: acum)
                case 4: _ = p.construiestePremium(f, i)
                case 5: _ = p.grabeste(f, i, acum: acum)
                case 6: acum += Double(n(7200))
                case 7: if n(20) == 0 { acum -= Double(n(200_000)) }
                case 8: if p.deschideLumea() != nil { XCTAssertLessThanOrEqual(p.lumi, 10) }
                case 9: if p.rebirth() != nil { renasteri += 1 }
                case 10: _ = p.amelioreaza(Putere.allCases[n(5)])
                case 11: _ = p.alegeLume(Lume(rawValue: n(10))!); _ = p.alegePersonaj(n(12) - 1); _ = p.costum(n(10), n(4))
                case 12: _ = p.deschide(Cufar.allCases[n(4)], acum: acum, zi: zi, zar: &z)
                case 13: _ = p.platesteContinuare(n(4))
                default: p.terminaLucrari(acum: acum)
                }
                // tot ce citesc ecranele
                for a in p.posibileAcum { XCTAssertGreaterThanOrEqual(a.aur, 0) }
                _ = p.urmatoareaTinta; _ = p.costRebirth; _ = p.costPremium(f, i); _ = p.costGrabire(f, i, acum: acum); _ = p.pregatire(samanta: 1)
                XCTAssert(p.aur >= 0 && p.diamante >= 0 && p.chei >= 0 && p.fragmente >= 0 && (1...10).contains(p.lumi) && p.lume.rawValue < p.lumi && p.personaj < p.personaje, "sămânța \(samanta), pasul \(pas)")
                XCTAssert(p.cladiri[f.id].allSatisfy { (0...5).contains($0) }, "sămânța \(samanta), pasul \(pas)")
                if pas % 200 == 0 { XCTAssertEqual(try Salvare.citeste(Salvare.scrie(p)), p) }
            }
            XCTAssertGreaterThan(renasteri, 0, "sămânța \(samanta) nu a ajuns la rebirth")
        }
    }

    func testNumarulDeFacilitati() {
        XCTAssertEqual(Lume.allCases.map { Facilitate.din($0).count }, [1, 1, 1, 2, 2, 2, 3, 3, 3, 5])
        XCTAssertEqual(Set(Facilitate.toate.map(\.nume)).count, 23)
        for l in Lume.allCases.dropFirst() {
            let v = Lume(rawValue: l.rawValue - 1)!
            XCTAssertGreaterThan(Economie.costParte(Facilitate.din(l)[0], nivel: 0, prestigiu: 0), Economie.costParte(Facilitate.din(v)[0], nivel: 0, prestigiu: 0)); XCTAssertGreaterThan(Economie.aurLume(l), Economie.aurLume(v))
        }
    }

    func testDrumulPanaLaRebirth() {
        var p = Progres(), acum = 1000.0; p.aur = 100_000_000
        XCTAssertNil(p.construieste(Facilitate.din(.neon)[0], 0, acum: acum)); XCTAssertFalse(p.alegeLume(.neon)); XCTAssertFalse(p.alegePersonaj(1)); XCTAssertNil(p.rebirth())
        for l in Lume.allCases {
            let inainte = p.aur
            for f in Facilitate.din(l) { for parte in f.parti.indices { for nivel in 0..<5 {
                XCTAssertNil(p.costLumeUrmatoare); XCTAssertNil(p.costRebirth)
                let d = p.construieste(f, parte, acum: acum)!
                XCTAssertEqual(d > 0, nivel >= 2)
                if d > 0 {
                    XCTAssertNil(p.construieste(f, parte, acum: acum), "nu se începe de două ori"); XCTAssertNil(p.costPremium(f, parte))
                    XCTAssertEqual(p.terminaLucrari(acum: acum + d - 1), 0); XCTAssertEqual(p.terminaLucrari(acum: acum + d), 1); acum += d
                }
                XCTAssertEqual(p.cladiri[f.id][parte], nivel + 1)
            } } }
            XCTAssertEqual(Double(inainte - p.aur), Double(Economie.totalLume[l.rawValue]), accuracy: 400); XCTAssertTrue(p.terminata(l))
            if l != .statie {
                let c = p.costLumeUrmatoare!
                p.diamante = c - 1; XCTAssertNil(p.deschideLumea()); p.diamante = c
                XCTAssertEqual(p.deschideLumea()?.rawValue, l.rawValue + 1); XCTAssertEqual(p.diamante, 0); XCTAssertEqual(p.personaje, l.rawValue + 2)
            }
        }
        XCTAssertEqual(p.personaje, 10); XCTAssertTrue(p.legendare)
        p.diamante = 90; XCTAssertTrue(p.costum(9, 3)); p.niveluri = [3, 3, 3, 3, 1]
        XCTAssertNil(p.rebirth(), "fără diamante"); p.diamante = p.costRebirth!
        XCTAssertEqual(p.rebirth(), Insigna(1)); XCTAssertEqual(p.diamante, 0); XCTAssertEqual(p.lumi, 1); XCTAssertEqual(p.gata(.cartier), 0)
        XCTAssertEqual(p.niveluri, [3, 3, 3, 3, 1]); XCTAssertEqual(p.personaje, 10); XCTAssertTrue(p.costume[9][3]); XCTAssertTrue(p.legendare)
        XCTAssertEqual(p.pregatire(samanta: 1).inmultireAur, 2); XCTAssertEqual(p.pregatire(samanta: 1).greutate, 1)
        p.prestigiu = 2; XCTAssertEqual(p.pregatire(samanta: 1).inmultireAur, 3); p.prestigiu = 3; XCTAssertEqual(p.pregatire(samanta: 1).inmultireAur, 4)
    }

    func testInsigneleSuntDiferite() {
        let i = (1...60).map(Insigna.init)
        XCTAssertEqual(Set(i.map(\.nume)).count, 60); XCTAssertEqual(Set(i.map { "\($0.forma)-\($0.culoare)-\($0.stele)" }).count, 60)
    }

    func testDiamanteleScutescDeAsteptatSiDeAur() {
        var p = Progres(); let f = Facilitate.toate[0]
        XCTAssertFalse(p.construiestePremium(f, 0)); p.diamante = 100; let c = p.costPremium(f, 0)!
        XCTAssertTrue(p.construiestePremium(f, 0)); XCTAssertEqual(p.diamante, 100 - c); XCTAssertEqual(p.aur, 0); XCTAssertEqual(p.cladiri[0][0], 1)
        p.cladiri[0][0] = 4; p.aur = 100_000; let d = p.construieste(f, 0, acum: 50)!
        let k = p.costGrabire(f, 0, acum: 50)!; XCTAssertEqual(k, Economie.costGrabire(secunde: d)); XCTAssertLessThanOrEqual(p.costGrabire(f, 0, acum: 50 + d - 1)!, k)
        XCTAssertTrue(p.grabeste(f, 0, acum: 50)); XCTAssertEqual(p.cladiri[0][0], 5); XCTAssertFalse(p.grabeste(f, 0, acum: 50)); XCTAssertEqual(p.terminaLucrari(acum: 1e9), 0)
        // ceasul dat înapoi nu blochează lucrarea
        p.cladiri[0][1] = 4; let e = p.construieste(f, 1, acum: 1_000_000)!
        XCTAssertEqual(p.terminaLucrari(acum: 0), 0); XCTAssertEqual(p.terminaLucrari(acum: e), 1)
    }

    func testIntaiBaza() {
        var p = Progres(); p.aur = 1_000_000; p.diamante = 1000; p.lumi = 4; let casa = Facilitate.toate[0], copac = Facilitate.toate[3]
        XCTAssertEqual(p.asteapta(casa, 1), 0); XCTAssertNil(p.construieste(casa, 1, acum: 0)); XCTAssertFalse(p.construiestePremium(casa, 5)); XCTAssertEqual(p.aur, 1_000_000)
        XCTAssertNotNil(p.construieste(casa, 0, acum: 0)); XCTAssertNil(p.asteapta(casa, 1)); XCTAssertNotNil(p.construieste(casa, 1, acum: 0))
        XCTAssertNotNil(p.construieste(copac, 0, acum: 0)); XCTAssertEqual(p.asteapta(copac, 2), 1); XCTAssertNil(p.costParte(copac, 3)); XCTAssertNotNil(p.costParte(copac, 4))
        // fiecare parte se poate ridica până la urmă
        for f in Facilitate.toate { for i in f.parti.indices { var k = i, n = 0; while let c = f.cere(k) { k = c; n += 1; XCTAssertLessThan(n, 3) } } }
    }

    func testNimicGratis() {
        var p = Progres(), z = Zar(1)
        XCTAssertNil(p.construieste(Facilitate.toate[0], 0, acum: 0)); XCTAssertNil(p.deschideLumea()); XCTAssertFalse(p.amelioreaza(.magnet)); XCTAssertFalse(p.costum(0, 1)); XCTAssertFalse(p.costum(1, 0))
        XCTAssertNil(p.deschide(.diamant, acum: 0, zi: 1, zar: &z)); XCTAssertFalse(p.platesteContinuare(3))
        XCTAssertNotNil(p.deschide(.gratuit, acum: 1000, zi: 1, zar: &z)); XCTAssertNil(p.deschide(.gratuit, acum: 1000 + 6 * 3600 - 1, zi: 1, zar: &z)); XCTAssertNotNil(p.deschide(.gratuit, acum: 1000 + 6 * 3600, zi: 1, zar: &z))
        XCTAssertNotNil(p.deschide(.zilnic, acum: 0, zi: 5, zar: &z)); XCTAssertNil(p.deschide(.zilnic, acum: 0, zi: 5, zar: &z))
        p.diamante = 1000; XCTAssertFalse(p.costum(0, 3))
    }

    /// Șansele afișate sunt cele adevărate.
    func testSanseleCuferelor() {
        for c in Cufar.allCases {
            var p = Progres(), z = Zar(3), chei = 0, dia = 0; let n = 4000
            for i in 0..<n {
                p.chei = 3
                let r = p.deschide(c, acum: Double(i) * 30_000, zi: i + 1, zar: &z)!
                chei += r.chei; dia += r.diamante > 0 ? 1 : 0
                XCTAssertTrue(c.continut.fragmente.contains(r.fragmente))
            }
            XCTAssertEqual(Double(chei) / Double(n), c.continut.sansaCheie, accuracy: 0.03); XCTAssertEqual(Double(dia) / Double(n), c.continut.sansaDiamante, accuracy: 0.03)
        }
    }

    func testMisiuni() {
        for nr in 0..<200 {
            let s = Misiune.set(nr)
            XCTAssertEqual(s.count, 3); XCTAssertEqual(Set(s.map { "\($0.contor)\($0.intrOCursa)" }).count, 3); XCTAssertTrue(s.allSatisfy { $0.tinta > 0 && $0.text.count < 48 })
        }
        var p = Progres(), z = Zar(1)
        p.misiuni = [Misiune(contor: .metri, tinta: 100, intrOCursa: true), Misiune(contor: .aur, tinta: 5, intrOCursa: false), Misiune(contor: .mutari, tinta: 1, intrOCursa: false)]
        let c = Cursa(p.pregatire(samanta: 1)); var b = Bot.perfect(1)
        while c.faza == .alearga, c.distanta < 400 { b.pas(c); c.pas(); c.golesteEvenimente() }
        let r = p.incheie(c, zi: 1, zar: &z)
        XCTAssertTrue(r.setTerminat); XCTAssertEqual(p.seturi, 1); XCTAssertEqual(p.multiplicator, 2, accuracy: 0.001); XCTAssertEqual(p.recordScor, r.scor)
    }

    func testProvocareaZilnicaEAceeasiPentruTotiSiDaPremiulOSinguraData() {
        var p = Progres(), z = Zar(1)
        XCTAssertEqual(p.pregatire(samanta: 1, mod: .zilnic, zi: 20_000).samanta, p.pregatire(samanta: 2, mod: .zilnic, zi: 20_000).samanta)
        var premii = 0
        for _ in 0..<2 {
            let c = Cursa(p.pregatire(samanta: 1, mod: .zilnic, zi: 20_000)); var b = Bot.perfect(1)
            while c.faza == .alearga, c.distanta < 750 { b.pas(c); c.pas(); c.golesteEvenimente() }
            premii += p.incheie(c, zi: 20_000, zar: &z).provocareReusita ? 1 : 0
        }
        XCTAssertEqual(premii, 1)
    }

    func testContratimp() {
        var p = Progres(), z = Zar(1)
        let c = Cursa(p.pregatire(samanta: 4, mod: .contratimp)); var b = Bot.perfect(4)
        while c.faza == .alearga { b.pas(c); c.pas(); c.golesteEvenimente() }
        XCTAssertEqual(c.faza, .terminat); XCTAssertEqual(c.timp, 90, accuracy: 0.1)
        let d = p.diamante, r = p.incheie(c, zi: 1, zar: &z)
        XCTAssertGreaterThan(r.medalie, 0); XCTAssertGreaterThanOrEqual(p.diamante - d, 2 * r.medalie)
    }

    func testCePotiImbunatatiDupaCursa() {
        var p = Progres()
        XCTAssertTrue(p.posibileAcum.isEmpty); XCTAssertEqual(p.urmatoareaTinta?.diamante, false); XCTAssertGreaterThan(p.urmatoareaTinta!.lipsa, 0)
        p.aur = p.urmatoareaTinta!.lipsa
        guard case .parte(let f, let k, let c)? = p.posibileAcum.first else { return XCTFail() }
        XCTAssertEqual(c, p.aur); XCTAssertNotNil(p.construieste(Facilitate.toate[f], k, acum: 0)); XCTAssertTrue(p.posibileAcum.isEmpty)
        p.cladiri[0] = [5, 5, 5, 5, 5, 5]; p.diamante = 3
        XCTAssertEqual(p.urmatoareaTinta?.diamante, true); p.diamante = 50
        XCTAssertEqual(p.posibileAcum.first, .lumeNoua(.neon, diamante: Economie.costLumeUrmatoare[0]))
    }
}

final class GestTests: XCTestCase {
    /// Trece printr-o listă de puncte ca un deget adevărat, din 2 în 2 puncte.
    func trage(_ p: [(Double, Double)]) -> [Comanda] {
        var g = Gest(), r: [Comanda] = [], (x, y) = p[0]
        g.incepe(x: x, y: y)
        for (a, b) in p.dropFirst() {
            let n = max(1, Int(max(abs(a - x), abs(b - y)) / 2)), (x0, y0) = (x, y)
            for i in 1...n { x = x0 + (a - x0) * Double(i) / Double(n); y = y0 + (b - y0) * Double(i) / Double(n); if let c = g.misca(x: x, y: y) { r.append(c) } }
        }
        return r
    }
    func testGesturi() {
        XCTAssertEqual(trage([(100, 100), (108, 100)]), []); XCTAssertEqual(trage([(100, 100), (112, 101)]), [.dreapta])
        XCTAssertEqual(trage([(100, 100), (60, 104)]), [.stanga]); XCTAssertEqual(trage([(100, 100), (103, 70)]), [.sus]); XCTAssertEqual(trage([(100, 100), (99, 135)]), [.jos])
        XCTAssertEqual(trage([(20, 100), (90, 100)]), [.dreapta, .dreapta], "o tragere lungă trece două benzi")
        XCTAssertEqual(trage([(100, 100), (125, 100), (100, 100)]), [.dreapta, .stanga]); XCTAssertEqual(trage([(100, 100), (125, 100), (126, 75)]), [.dreapta, .sus])
        XCTAssertEqual(trage([(100, 100), (100, 75), (100, 100), (125, 101)]), [.sus, .jos, .dreapta])
        XCTAssertEqual(trage([(100, 100), (128, 109)]), [.dreapta], "o ușoară abatere nu dă altă comandă")
    }
    func testCoroana() {
        var v = Volan(); XCTAssertNil(v.roteste(la: 5)); XCTAssertNil(v.roteste(la: 5.4)); XCTAssertEqual(v.roteste(la: 5.6), .dreapta); XCTAssertNil(v.roteste(la: 5.2)); XCTAssertEqual(v.roteste(la: 5.0), .stanga)
    }
}
