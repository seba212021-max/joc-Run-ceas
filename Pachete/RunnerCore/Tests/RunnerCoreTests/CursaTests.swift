import XCTest
@testable import RunnerCore

final class CursaTests: XCTestCase {
    func joaca(_ c: Cursa, _ b: inout Bot, pana: (Cursa) -> Bool, maxim: Double = 900) -> [Eveniment] {
        var e: [Eveniment] = []
        while c.faza == .alearga, c.timp < maxim, !pana(c) { b.pas(c); c.pas(); e += c.evenimente; c.golesteEvenimente() }
        return e
    }

    func testDeterminism() {
        for l in [Lume.cartier, .padure, .statie] {
            var stari: [[Double]] = []
            for _ in 0..<2 {
                let c = Cursa(Pregatire(samanta: 42, lume: l)); var b = Bot(neatentie: 0.05, reactie: 0.2, samanta: 9)
                _ = joaca(c, &b, pana: { _ in false }, maxim: 200)
                stari.append([c.distanta, c.scor, c.aur, c.timp, Double(c.camp.monede.count), c.alergator.x] + c.contoare.map(Double.init))
            }
            XCTAssertEqual(stari[0], stari[1])
        }
        XCTAssertNotEqual(Cursa(Pregatire(samanta: 1, lume: .cartier)).camp.obstacole.map(\.z), Cursa(Pregatire(samanta: 2, lume: .cartier)).camp.obstacole.map(\.z))
    }

    /// Toate perechile de power-up-uri se suprapun, iar același power-up luat din nou își resetează timpul.
    func testPuterileSeSuprapun() {
        for a in Putere.allCases { for b in Putere.allCases {
            let c = Cursa(Pregatire(samanta: 5, lume: .cartier))
            c.pune(a, inFata: 3); c.pune(b, inFata: 12, sus: a == .avion)
            var ia: [Putere] = []
            while c.faza == .alearga, c.timp < 1.9 { c.camp_golesteObstacole(); c.pas(); for e in c.evenimente { if case .putere(let p) = e { ia.append(p) } }; c.golesteEvenimente() }
            XCTAssertEqual(ia, [a, b], "\(a) \(b)")
            XCTAssertGreaterThan(c.puteri[a.rawValue], 0); XCTAssertGreaterThan(c.puteri[b.rawValue], 0)
            if a == b { XCTAssertGreaterThan(c.puteri[a.rawValue], c.durate[a.rawValue] - 0.9) }
        } }
    }

    func testCascaAbsoarbeUnSingurImpact() {
        for f in [Fel.jos, .inalt, .plin, .groapa, .platforma] {
            let c = Cursa(Pregatire(samanta: 5, lume: .cartier))
            c.camp_golesteObstacole(); c.pune(.casca, inFata: 3)
            c.puneObstacol(Obstacol(f, banda: 1, z: 25, lungime: 2)); c.puneObstacol(Obstacol(f, banda: 1, z: 60, lungime: 2))
            var spart = 0
            while c.faza == .alearga, c.distanta < 80 { c.pas(); spart += c.evenimente.filter { $0 == .cascaSparta }.count; c.golesteEvenimente() }
            XCTAssertEqual(spart, 1, "\(f)"); XCTAssertEqual(c.faza, .lovit); XCTAssertEqual(c.distanta, 60, accuracy: 1.5)
        }
    }

    func testAurulDublu() {
        func aur(_ p: Putere?) -> Double {
            var q = Pregatire(samanta: 5, lume: .cartier); q.avantaj = .rezistent
            let c = Cursa(q); c.camp_golesteTot()
            if let p { c.pune(p, inFata: 2) }
            for i in 0..<10 { c.puneMoneda(Moneda(z: 12 + Double(i) * 2, x: p == .magnet ? 2 : 0, y: 0.6)) }
            while c.distanta < 40 { c.pas(); c.camp_golesteObstacole() }
            return c.aur
        }
        XCTAssertEqual(aur(nil), 10); XCTAssertEqual(aur(.aurDublu), 20); XCTAssertEqual(aur(.magnet), 10)
    }

    func testDouaAtingeriInPatruSecunde() {
        func rulare(_ pauza: Double, _ a: Avantaj = .aurInPlus) -> Cursa.Faza {
            var q = Pregatire(samanta: 5, lume: .cartier); q.avantaj = a
            let c = Cursa(q); c.camp_golesteTot()
            var zid = Obstacol(.platforma, banda: 2, z: 5, lungime: 400); zid.id = 1; c.puneObstacol(zid)
            while c.distanta < 12 { c.pas() }
            c.comanda(.dreapta); let t = c.timp
            while c.timp < t + pauza { c.pas() }
            XCTAssertEqual(c.alergator.banda, 1)
            c.comanda(.dreapta); for _ in 0..<40 { c.pas() }
            return c.faza
        }
        XCTAssertEqual(rulare(2.5), .lovit); XCTAssertEqual(rulare(4.5), .alearga); XCTAssertEqual(rulare(2.5, .rezistent), .alearga)
    }

    func testContinuarea() {
        let c = Cursa(Pregatire(samanta: 3, lume: .canion))
        for cost in Reglaje.costContinuare {
            while c.faza == .alearga { c.pas(); XCTAssertLessThan(c.timp, 60) }
            XCTAssertEqual(c.costContinuare, cost)
            let s = c.distanta
            c.continua()
            XCTAssertEqual(c.faza, .alearga); XCTAssertEqual(c.invincibil, Reglaje.invincibilContinuare)
            XCTAssertTrue(c.camp.obstacole.allSatisfy { $0.sfarsit < s || $0.z - $0.rampa > s + 20 })
        }
        while c.faza == .alearga { c.pas() }
        XCTAssertNil(c.costContinuare)
        var q = Pregatire(samanta: 3, lume: .canion); q.avantaj = .continuareGratis
        let g = Cursa(q); while g.faza == .alearga { g.pas() }; XCTAssertEqual(g.costContinuare, 0)
    }

    /// Aterizarea din avion și ieșirea din bonus se fac pe drum liber, în toate lumile și la orice nivel.
    func testAterizareaEstePeDrumLiber() {
        for l in Lume.allCases { for (s, nivel) in [(1, 1), (2, 5), (3, 10), (4, 10)] {
            var q = Pregatire(samanta: UInt64(s), lume: l); q.niveluri = [1, 1, 1, nivel, 1]
            let c = Cursa(q); var b = Bot.perfect(UInt64(s))
            _ = joaca(c, &b, pana: { $0.distanta > Double(s * 90) })
            c.pune(.avion, inFata: 0.5)
            _ = joaca(c, &b, pana: { $0.alergator.zboara }); _ = joaca(c, &b, pana: { !$0.alergator.zboara })
            XCTAssertEqual(c.faza, .alearga)
            let p = c.distanta
            XCTAssertTrue(c.camp.obstacole.allSatisfy { !$0.fel.solid || $0.sfarsit < p || $0.z - $0.rampa > p + c.viteza * 1.2 }, "\(l) \(s)")
        } }
    }

    func testZonaBonus() {
        for l in Lume.allCases {
            let c = Cursa(Pregatire(samanta: 8, lume: l)); var b = Bot.perfect(8)
            _ = joaca(c, &b, pana: { $0.distanta > 60 })
            c.puneObiect(Obiect(.portal, banda: c.alergator.banda, z: c.distanta + 0.5))
            _ = joaca(c, &b, pana: { $0.inBonus }); let t = c.timp, aur = c.aur
            _ = joaca(c, &b, pana: { !$0.inBonus })
            XCTAssertEqual(c.faza, .alearga); XCTAssertEqual(c.timp - t, Reglaje.durataBonus, accuracy: 1.5); XCTAssertGreaterThan(c.aur - aur, 60)
            let p = c.distanta
            XCTAssertTrue(c.camp.obstacole.allSatisfy { !$0.fel.solid || $0.z - $0.rampa > p + c.viteza * 1.2 })
        }
    }

    func testSefulSiHotul() {
        for l in Lume.allCases {
            let c = Cursa(Pregatire(samanta: 21, lume: l)); var b = Bot.perfect(21)
            let e = joaca(c, &b, pana: { $0.contor(.sefi) >= 2 }, maxim: 500)
            XCTAssertGreaterThanOrEqual(c.contor(.sefi), 2, "\(l)")
            XCTAssertTrue(e.contains(.sefApare)); XCTAssertTrue(e.contains(.sefLovit(ramase: 2))); XCTAssertTrue(e.contains(.hotApare))
            XCTAssertGreaterThan(c.contor(.hoti), 0, "\(l)"); XCTAssertGreaterThan(c.diamante, 3)
        }
        // cine nu lovește nicio bombă scapă totuși: șeful pleacă
        let c = Cursa(Pregatire(samanta: 4, lume: .cartier)); var b = Bot.perfect(4)
        var pleaca = false
        while c.timp < 400, !pleaca, c.faza == .alearga { b.pas(c); c.pas(); c.scoateBombeAlbastre(); pleaca = c.evenimente.contains(.sefPleaca); c.golesteEvenimente() }
        XCTAssertTrue(pleaca)
    }

    func testTutorialulSeTerminaSub40DeSecunde() {
        var q = Pregatire(samanta: 1, lume: .cartier); q.mod = .tutorial
        let c = Cursa(q); var b = Bot.perfect(1)
        _ = joaca(c, &b, pana: { $0.distanta >= Cursa.sfarsitTutorial })
        XCTAssertEqual(c.faza, .alearga); XCTAssertLessThan(c.timp, 40)
    }

    /// 30 de minute fără blocaje și fără creșterea listelor.
    func testAnduranta() {
        var q = Pregatire(samanta: 77, lume: .statie); q.mod = .test
        let c = Cursa(q); var b = Bot.perfect(77)
        let cap = (c.camp.obstacole.capacity, c.camp.monede.capacity, c.camp.obiecte.capacity, c.evenimente.capacity)
        var ultim = 0.0
        for minut in 1...30 {
            while c.timp < Double(minut) * 60 { b.pas(c); c.pas(); c.golesteEvenimente() }
            XCTAssertGreaterThan(c.distanta, ultim + 600); ultim = c.distanta
        }
        XCTAssertEqual(c.faza, .alearga); XCTAssertGreaterThan(c.contor(.sefi), 10)
        XCTAssertEqual(cap.0, c.camp.obstacole.capacity); XCTAssertEqual(cap.1, c.camp.monede.capacity); XCTAssertEqual(cap.2, c.camp.obiecte.capacity); XCTAssertEqual(cap.3, c.evenimente.capacity)
    }

    func testTimpulDeSimulare() {
        var q = Pregatire(samanta: 5, lume: .statie); q.mod = .test
        let c = Cursa(q), t = ContinuousClock().measure { while c.timp < 60 { c.pas(); c.golesteEvenimente() } }
        let msPeCadru = Double(t.components.attoseconds) / 1e15 / 3600 + Double(t.components.seconds) * 1000 / 3600
        print("Simulare: \(msPeCadru) ms pe cadru")
        #if DEBUG
        XCTAssertLessThan(msPeCadru, 1.5)
        #else
        XCTAssertLessThan(msPeCadru, 0.15)
        #endif
    }
}
