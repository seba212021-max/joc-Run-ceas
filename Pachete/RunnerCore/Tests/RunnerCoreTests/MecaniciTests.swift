import XCTest
@testable import RunnerCore

final class MecaniciTests: XCTestCase {
    /// Aleargă singur prin obstacolele date și dă comenzile la distanțele cerute.
    func alearga(_ o: [Obstacol], _ comenzi: [(Double, Comanda)] = [], lume: Lume = .cartier, viteza: Double = 14, pana: Double = 60, banda: Int = 1) -> (Alergator, Alergator.Contact) {
        var c = ContiguousArray<Obstacol>()
        for (i, var x) in o.enumerated() { x.id = Int32(i + 1); c.append(x) }
        var a = Alergator(s: 0, banda: banda), k = 0, ultim = Alergator.Contact.nimic
        while a.s < pana {
            while k < comenzi.count, a.s >= comenzi[k].0 { a.comanda(comenzi[k].1, lume: lume); k += 1 }
            let r = a.pas(Reglaje.pas, viteza: viteza, obstacole: c, lume: lume)
            if r != .nimic { ultim = r; if case .frontal = r { return (a, r) } }
        }
        return (a, ultim)
    }

    func testFiecareObstacolAreRaspunsulLui() {
        let v = 14.0
        for l in Lume.allCases {
            let sari = 40 - v * l.timpSaritura * 0.45, aluneca = 39.0 - 1
            func x(_ f: Fel, _ lung: Double = 0.8) -> [Obstacol] { [Obstacol(f, banda: 1, z: 40, lungime: lung)] }
            // fără comandă lovește
            for f in [Fel.jos, .inalt, .plin, .platforma] { XCTAssertEqual(alearga(x(f), lume: l).1, .frontal(0), "\(l) \(f)") }
            XCTAssertEqual(alearga(x(.groapa, 3), lume: l).1, .frontal(0))
            // comanda bună trece
            XCTAssertEqual(alearga(x(.jos), [(sari, .sus)], lume: l).1, .nimic, "\(l)")
            XCTAssertEqual(alearga(x(.groapa, 3), [(39.5, .sus)], lume: l).1, .nimic, "\(l)")
            XCTAssertEqual(alearga(x(.inalt), [(aluneca, .jos)], lume: l).1, .nimic, "\(l)")
            for f in [Fel.jos, .inalt, .plin, .groapa, .platforma] { XCTAssertEqual(alearga(x(f), [(36, .stanga)], lume: l).1, .nimic, "\(l) \(f)") }
            // comanda greșită nu trece
            XCTAssertEqual(alearga(x(.inalt), [(sari, .sus)], lume: l).1, .frontal(0))
            XCTAssertEqual(alearga(x(.plin), [(sari, .sus)], lume: l).1, .frontal(0))
            XCTAssertEqual(alearga(x(.plin), [(aluneca, .jos)], lume: l).1, .frontal(0))
            XCTAssertEqual(alearga(x(.jos), [(aluneca, .jos)], lume: l).1, .frontal(0))
        }
    }

    func testPlatformaCuRampa() {
        var p = Obstacol(.platforma, banda: 1, z: 20, lungime: 15); p.rampa = 4
        let (sus, r) = alearga([p], pana: 28)
        XCTAssertEqual(r, .nimic); XCTAssertEqual(sus.y, Obstacol.inaltimePlatforma, accuracy: 0.01)
        let (jos, r2) = alearga([p], pana: 45)
        XCTAssertEqual(r2, .nimic); XCTAssertEqual(jos.y, 0); XCTAssertTrue(jos.peSol)
        // din lateral, peretele te împinge înapoi
        let (a, r3) = alearga([p], [(25, .dreapta)], pana: 30, banda: 0)
        XCTAssertEqual(r3, .lateral); XCTAssertEqual(a.banda, 0)
    }

    func testDurateleMiscarilor() {
        var a = Alergator(); let gol = ContiguousArray<Obstacol>()
        func timp(_ pana: (Alergator) -> Bool) -> Double { var t = 0.0; repeat { _ = a.pas(Reglaje.pas, viteza: 9, obstacole: gol, lume: .cartier); t += Reglaje.pas } while !pana(a) && t < 3; return t }
        a.comanda(.sus, lume: .cartier); XCTAssertEqual(timp { $0.peSol }, Reglaje.timpSaritura, accuracy: 0.02)
        a.comanda(.dreapta, lume: .cartier); XCTAssertEqual(timp { $0.x == 2 }, Reglaje.timpBanda, accuracy: 0.01)
        a.comanda(.jos, lume: .cartier); XCTAssertEqual(timp { $0.alunecare == 0 }, Reglaje.timpAlunecare, accuracy: 0.01)
        // jos în aer: cade repede, apoi alunecă
        a.comanda(.sus, lume: .cartier); for _ in 0..<30 { _ = a.pas(Reglaje.pas, viteza: 9, obstacole: gol, lume: .cartier) }
        a.comanda(.jos, lume: .cartier); XCTAssertLessThan(timp { $0.peSol }, 0.12); XCTAssertGreaterThan(a.alunecare, 0.5)
    }

    func testComandaPreaDevremeEsteTinutaMinte() {
        var a = Alergator(); let gol = ContiguousArray<Obstacol>()
        a.comanda(.sus, lume: .cartier)
        for _ in 0..<Int((Reglaje.timpSaritura - 0.08) / Reglaje.pas) { _ = a.pas(Reglaje.pas, viteza: 9, obstacole: gol, lume: .cartier) }
        XCTAssertFalse(a.peSol)
        a.comanda(.sus, lume: .cartier); a.aSarit = false
        for _ in 0..<20 { _ = a.pas(Reglaje.pas, viteza: 9, obstacole: gol, lume: .cartier) }
        XCTAssertTrue(a.aSarit)
    }

    func testMecaniciProprii() {
        var gheata = Obstacol(.gheata, banda: 1, z: 0, lungime: 40)
        var (a, _) = alearga([gheata], [(5, .stanga)], viteza: 10, pana: 6.6); XCTAssertGreaterThan(a.x, -1.7)
        gheata.z = 100; (a, _) = alearga([gheata], [(5, .stanga)], viteza: 10, pana: 6.6); XCTAssertEqual(a.x, -2)
        var vant = Obstacol(.vant, banda: 1, z: 10, lungime: 5); vant.directie = 1
        XCTAssertEqual(alearga([vant], pana: 20).0.banda, 2)
        XCTAssertEqual(alearga([vant], pana: 20, banda: 2).0.banda, 2)
        let zid = Obstacol(.plin, banda: 1, z: 20 + 14 * Lume.padure.timpSaritura * 0.8, lungime: 1.6)
        XCTAssertEqual(alearga([Obstacol(.trambulina, banda: 1, z: 20, lungime: 1.2), zid], lume: .padure).1, .nimic)
    }

    /// Pericolele care își schimbă starea o arată din timp.
    func testAvertizare() {
        for l in Lume.allCases {
            for i in 0..<120 {
                let start = Double(i) * 30
                var g = Generator(samanta: UInt64(i), lume: l, start: start), c = Camp()
                g.umple(panaLa: start + 250, mod: [.normal, .hot, .sef][i % 3], sefNivel: i % 12, in: &c)
                for o in c.obstacole where o.miscare != .fix {
                    let v = Reglaje.viteza(la: o.z)
                    XCTAssertGreaterThan(o.avertizare / v, Reglaje.reactieMinima, "\(l) \(o)")
                    let final = o.poza(s: o.z - v * Reglaje.reactieMinima * 0.7)
                    XCTAssertEqual(final.x, o.x, accuracy: 0.01)
                    if o.miscare == .ritm || o.miscare == .traverseaza { XCTAssertEqual(o.poza(s: o.z - v * Reglaje.reactieMinima).stare, 1, accuracy: 0.01) }
                }
            }
        }
    }

    /// Un eșantion la fiecare rulare; CI-ul verifică 10.000 pe lume cu `unelte/trasee.sh`.
    func testTraseeleAuMereuOCale() {
        for l in Lume.allCases {
            for i in 0..<150 {
                let start = Double(i) * 24
                var g = Generator(samanta: UInt64(i + 50_000), lume: l, greutate: Double(i % 5), start: start), c = Camp()
                g.umple(panaLa: start + 260, mod: [.normal, .hot, .sef, .bonus][i % 4], sefNivel: i % 12, in: &c)
                XCTAssertTrue(Verificator.verifica(c, lume: l, de: start, la: start + 250, banda: 1).trece, "\(l) \(i)")
            }
        }
    }

    /// Verificatorul chiar respinge un traseu imposibil.
    func testVerificatorulVedeTraseeImposibile() {
        var c = Camp()
        for b in 0..<3 { c.obstacole.append(Obstacol(.plin, banda: b, z: 50, lungime: 1)) }
        let r = Verificator.verifica(c, lume: .cartier, de: 0, la: 100, banda: 1)
        XCTAssertFalse(r.trece); XCTAssertEqual(r.blocatLa, 50, accuracy: 1)
    }
}
