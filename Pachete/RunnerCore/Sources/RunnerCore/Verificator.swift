/// Caută o cale printr-un traseu, cu fizica adevărată și cu cel puțin `reactieMinima` între două comenzi.
public struct Verificator {
    public struct Rezultat { public var trece: Bool; public var pasi: Int; public var blocatLa: Double; public var comenzi: [(Double, Comanda)] }

    public static func verifica(_ c: Camp, lume: Lume, de start: Double, la sfarsit: Double, banda: Int, din: Alergator? = nil, pauza: Double = 0, limita: Int = 400_000, reactie: Double = Reglaje.reactieMinima, viteza: ((Double) -> Double)? = nil) -> Rezultat {
        let dt = 1.0 / 60, subpasi = 4                  // o decizie la fiecare 4 cadre
        struct Nod { var a: Alergator; var pauza: Double; var primul: Int; var incercat: Int }
        var stiva = [Nod(a: din ?? Alergator(s: start, banda: banda), pauza: pauza, primul: 0, incercat: 0)]
        stiva.reserveCapacity(din == nil ? 1500 : 60)
        var esuate = Set<UInt64>(), pasi = 0, maxim = start
        let ordine: [Comanda?] = [nil, .stanga, .dreapta, .sus, .jos]

        func cheie(_ n: Nod, _ adancime: Int) -> UInt64 {
            let a = n.a
            var k = UInt64(adancime)
            k = k << 2 | UInt64(a.banda); k = k << 4 | UInt64((a.x + 2) * 3.4)
            k = k << 6 | UInt64(min(63, max(0, a.y * 12))); k = k << 5 | UInt64(min(31, max(0, (a.vy + 16) * 0.9)))
            k = k << 4 | UInt64(min(15, a.alunecare * 20)); k = k << 4 | (n.pauza <= 0 ? 0 : UInt64(min(15, 1 + n.pauza * 15)))
            return k << 1 | (a.alunecaLaSol ? 1 : 0)
        }

        while let n = stiva.last {
            if n.a.s >= sfarsit {
                var cmd: [(Double, Comanda)] = []
                for k in stiva.dropLast() { if let x = ordine[k.incercat - 1] { cmd.append((k.a.s, x)) } }
                return Rezultat(trece: true, pasi: pasi, blocatLa: sfarsit, comenzi: cmd)
            }
            if n.incercat >= ordine.count || pasi > limita {
                if pasi > limita { break }
                esuate.insert(cheie(n, stiva.count)); stiva.removeLast(); continue
            }
            stiva[stiva.count - 1].incercat += 1
            let com = ordine[n.incercat]
            var u = Nod(a: n.a, pauza: max(0, n.pauza - dt * Double(subpasi)), primul: n.primul, incercat: 0)
            if let com {
                guard n.pauza <= 0, u.a.comanda(com, lume: lume) else { continue }
                u.pauza = reactie
            }
            while u.primul < c.obstacole.count, c.obstacole[u.primul].sfarsit < u.a.s - 25 { u.primul += 1 }
            var bun = true
            for _ in 0..<subpasi {
                pasi += 1
                let v = viteza?(u.a.s) ?? Reglaje.viteza(la: u.a.s)
                if u.a.pas(dt, viteza: v, obstacole: c.obstacole, deLa: u.primul, lume: lume) != .nimic { bun = false; break }
            }
            maxim = max(maxim, u.a.s)
            guard bun, !esuate.contains(cheie(u, stiva.count + 1)) else { continue }
            stiva.append(u)
        }
        return Rezultat(trece: false, pasi: pasi, blocatLa: maxim, comenzi: [])
    }
}
