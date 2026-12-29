import XCTest
@testable import RunnerCore

final class ProgresTests: XCTestCase {
    var folder: URL!
    override func setUp() { folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString) }
    override func tearDown() { try? FileManager.default.removeItem(at: folder) }

    func plin() -> Progres { var p = Progres(); p.aur = 1234; p.diamante = 55; p.lumi = 4; p.personaje = 4; p.lume = .insula; p.cladiri[0] = [5, 5, 5, 5, 5, 5]; p.cladiri[3][2] = 2; p.seturi = 6; p.misiuni = Misiune.set(6); return p }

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
        XCTAssertEqual(p.aur, 900); XCTAssertEqual(p.lumi, 2); XCTAssertEqual(p.cladiri[0][0], 5); XCTAssertEqual(p.cladiri[1][1], 3); XCTAssertEqual(p.niveluri[0], 2)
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
        XCTAssertEqual(p.cladiri.count, 10); XCTAssertEqual(p.niveluri, [10, 1, 1, 1, 1]); XCTAssertEqual(p.costumAles[0], 0)
    }

    func testClaadirileDeschidLumeaUrmatoare() {
        var p = Progres(); p.aur = 10_000_000
        XCTAssertNil(p.construieste(.neon, 0)); XCTAssertFalse(p.alegeLume(.neon)); XCTAssertFalse(p.alegePersonaj(1)); XCTAssertFalse(p.faPrestigiu())
        for l in Lume.allCases {
            var cost = 0
            for parte in 0..<6 { for nivel in 0..<5 {
                cost += p.costParte(l, parte)!
                let r = p.construieste(l, parte)
                if parte == 5, nivel == 4 { XCTAssertEqual(r, l == .statie ? .legendare : .lume(Lume(rawValue: l.rawValue + 1)!)) } else { XCTAssertEqual(r, .nimic) }
            } }
            XCTAssertEqual(Double(cost), Double(Economie.totalCladire[l.rawValue]), accuracy: 200); XCTAssertNil(p.construieste(l, 0))
        }
        XCTAssertEqual(p.personaje, 10); XCTAssertTrue(p.legendare)
        p.diamante = 500; XCTAssertTrue(p.costum(9, 3)); p.niveluri = [3, 3, 3, 3, 1]
        XCTAssertTrue(p.faPrestigiu())
        XCTAssertEqual(p.nivelCladire(.cartier), 0); XCTAssertEqual(p.niveluri, [3, 3, 3, 3, 1]); XCTAssertEqual(p.personaje, 10); XCTAssertTrue(p.costume[9][3])
        XCTAssertEqual(p.pregatire(samanta: 1).bonusAur, 0.25); XCTAssertEqual(p.pregatire(samanta: 1).greutate, 1); XCTAssertFalse(p.poatePrestigiu)
    }

    func testNimicGratis() {
        var p = Progres(), z = Zar(1)
        XCTAssertNil(p.construieste(.cartier, 0)); XCTAssertFalse(p.amelioreaza(.magnet)); XCTAssertFalse(p.costum(0, 1)); XCTAssertFalse(p.costum(1, 0))
        XCTAssertNil(p.deschide(.diamant, acum: 0, zi: 1, zar: &z)); XCTAssertFalse(p.platesteContinuare(3))
        XCTAssertNotNil(p.deschide(.gratuit, acum: 1000, zi: 1, zar: &z)); XCTAssertNil(p.deschide(.gratuit, acum: 1000 + 6 * 3600 - 1, zi: 1, zar: &z)); XCTAssertNotNil(p.deschide(.gratuit, acum: 1000 + 6 * 3600, zi: 1, zar: &z))
        XCTAssertNotNil(p.deschide(.zilnic, acum: 0, zi: 5, zar: &z)); XCTAssertNil(p.deschide(.zilnic, acum: 0, zi: 5, zar: &z))
        p.legendare = false; p.diamante = 1000; XCTAssertFalse(p.costum(0, 3))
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
}
