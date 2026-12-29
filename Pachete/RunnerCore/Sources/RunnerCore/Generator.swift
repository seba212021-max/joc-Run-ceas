/// Construiește traseul rând cu rând. Pe fiecare rând există o bandă „bună”, la care se ajunge cu cel mult o comandă.
public struct Generator: Sendable {
    public enum Mod: Sendable { case normal, bonus, sef, hot }

    public let lume: Lume
    /// 0 = traseul obișnuit; prestigiul îl face mai greu.
    public let greutate: Double
    var zar: Zar
    /// Unde se află următorul rând.
    public private(set) var z: Double
    /// Banda bună de pe ultimul rând.
    public private(set) var bandaBuna = 1
    /// Până unde este ocupată fiecare bandă (nu se mai pun obstacole) și până unde nu se poate intra pe ea.
    var ocupat = [0.0, 0.0, 0.0]
    var blocat = [0.0, 0.0, 0.0]
    var peRampaPana = -1.0
    var randuri = 0
    var urmatorulObiect: Double
    var urmatorulPortal: Double
    var tiparSef = 0
    var idUrmator: Int32 = 1

    public init(samanta: UInt64, lume: Lume, greutate: Double = 0, start: Double = 0) {
        self.lume = lume; self.greutate = greutate
        zar = Zar(samanta ^ (UInt64(lume.rawValue + 1) &* 0x51_7C_C1_B7_27_22_0A_95))
        z = start + 34
        urmatorulObiect = start + 120
        urmatorulPortal = start + 620
        urmatorulPortal += zar.real(0, 500)
        for i in 0..<3 { ocupat[i] = z; blocat[i] = z }
    }

    /// Dificultatea crește cu distanța, apoi puțin cu lumea și cu prestigiul.
    func dificultate(_ z: Double) -> Double {
        // primele minute cresc repede, apoi încet până la viteza maximă
        let z = max(0, z), f = z < 3000 ? 0.62 * z / 3000 : 0.62 + 0.38 * (z - 3000) / (Reglaje.distantaMaxim - 3000)
        return min(1, f + Double(lume.rawValue) * 0.012 + greutate * 0.12)
    }
    func ritm(_ z: Double) -> Double {
        let d = dificultate(z)
        return max(lume.ritmMinim, Reglaje.ritmUsor + (Reglaje.ritmGreu - Reglaje.ritmUsor) * d.squareRoot())
    }

    mutating func pune(_ o: Obstacol, in c: inout Camp) {
        var o = o
        o.id = idUrmator; idUrmator &+= 1
        c.obstacole.append(o)
    }
    mutating func puneObiect(_ o: Obiect, in c: inout Camp) {
        var o = o
        o.id = idUrmator; idUrmator &+= 1
        c.obiecte.append(o)
    }

    /// Sare peste o porțiune: de acolo înainte se generează din nou.
    public mutating func mutaLa(_ nou: Double, banda: Int) {
        z = nou; bandaBuna = banda; peRampaPana = -1
        for i in 0..<3 { ocupat[i] = nou; blocat[i] = nou }
    }

    public mutating func umple(panaLa: Double, mod: Mod, sefNivel: Int = 0, in c: inout Camp) {
        while z < panaLa {
            switch mod {
            case .bonus: randBonus(&c)
            case .sef: randSef(sefNivel, &c)
            case .normal, .hot: rand(&c, hot: mod == .hot)
            }
        }
    }

    // MARK: Rândul obișnuit

    mutating func rand(_ c: inout Camp, hot: Bool) {
        let v = Reglaje.viteza(la: z), t = ritm(z), dz = v * t, d = dificultate(z)
        let anterior = bandaBuna, inceput = c.obstacole.count
        randuri += 1
        // o pauză scurtă din când în când, ca ritmul să respire
        if randuri % 9 == 0 { monede(c: &c, de: z - dz * 0.5, la: z + dz * 0.4, x0: anterior, x1: anterior, arc: false, v: v); z += dz * 0.75; return }
        if peRampaPana < z, zar.sansa(hot ? 0.18 : 0.34), special(&c, v: v, dz: dz, d: d) { return }

        // 1. banda bună
        var buna = anterior
        if peRampaPana < z {
            let st = anterior > 0 && blocat[anterior - 1] <= z - dz * 0.72, dr = anterior < 2 && blocat[anterior + 1] <= z - dz * 0.72
            if st || dr, zar.sansa(0.5) { buna = st && dr ? anterior + (zar.sansa(0.5) ? 1 : -1) : anterior + (dr ? 1 : -1) }
        }
        let mutat = buna != anterior
        var fel: Fel? = nil
        if peRampaPana >= z {
            // rămâi sus, pe platformă
        } else if mutat {
            // banda veche se închide, deci mutarea are rost
            inchide(anterior, &c, v: v, d: d)
        } else {
            let r = zar.real()
            if r < 0.34 { fel = .jos } else if r < 0.62 { fel = .inalt } else if r < 0.62 + 0.10 * (1 - d * 0.4), ocupat[buna] <= z - 8 { fel = .platforma }
        }
        if let f = fel, ocupat[buna] <= z {
            switch f {
            case .platforma: platforma(buna, lungime: dz * Double(1 + zar.intreg(2)) + 3, &c)
            default: pune(simplu(f, buna, v), in: &c); ocupat[buna] = z + 1
            }
        } else { fel = nil }

        // 2. celelalte benzi
        for b in 0..<3 where b != buna && !(mutat && b == anterior) && ocupat[b] <= z - 2 {
            let r = zar.real(), plin = 0.30 + 0.30 * d
            if r < plin { inchide(b, &c, v: v, d: d) } else if r < plin + 0.18 { pune(simplu(.jos, b, v), in: &c); ocupat[b] = z + 1 } else if r < plin + 0.32 { pune(simplu(.inalt, b, v), in: &c); ocupat[b] = z + 1 }
        }
        if hot {
            for i in inceput..<c.obstacole.count where c.obstacole[i].fel != .platforma && c.obstacole[i].miscare == .fix {
                c.obstacole[i].miscare = .cade; c.obstacole[i].avertizare = v * Reglaje.avertizare * 1.6; c.obstacole[i].model = 8
            }
        }
        // 3. aurul arată drumul bun
        monede(c: &c, de: z - dz * 0.62, la: z + dz * 0.3, x0: anterior, x1: buna, arc: fel == .jos, v: v, sus: peRampaPana >= z)
        ispita(&c, buna, v, d)
        obiecte(&c, buna)
        bandaBuna = buna
        z += dz
    }

    func simplu(_ f: Fel, _ b: Int, _ v: Double) -> Obstacol {
        Obstacol(f, banda: b, z: z, lungime: f == .inalt ? 0.8 : 0.7)
    }

    mutating func inchide(_ b: Int, _ c: inout Camp, v: Double, d: Double) {
        guard ocupat[b] <= z else { return }
        // vehiculele care vin din față au nevoie de loc liber în spatele punctului de întâlnire
        if zar.sansa(0.22 + 0.3 * d), lume.areTraficDinFata {
            var o = Obstacol(.plin, banda: b, z: z, lungime: lume == .neon ? 11 : 4.2)
            o.miscare = .vine; o.raport = 0.45; o.avertizare = v * 2.1; o.model = 1
            pune(o, in: &c)
            ocupat[b] = z + o.raport * o.avertizare + o.lungime
            blocat[b] = max(blocat[b], z)
        } else {
            var o = Obstacol(.plin, banda: b, z: z, lungime: 1.6)
            o.model = zar.sansa(0.5) ? 0 : 2
            pune(o, in: &c); ocupat[b] = z + 2; blocat[b] = max(blocat[b], z + 1.6)
        }
    }

    mutating func platforma(_ b: Int, lungime: Double, _ c: inout Camp) {
        var o = Obstacol(.platforma, banda: b, z: z, lungime: lungime)
        o.rampa = 4
        pune(o, in: &c)
        // după coborâre rămâne loc liber
        ocupat[b] = z + lungime + 7; blocat[b] = z + lungime + 1; peRampaPana = z + lungime
    }

    // MARK: Aur și obiecte

    mutating func monede(c: inout Camp, de a: Double, la b: Double, x0: Int, x1: Int, arc: Bool, v: Double, sus: Bool = false) {
        let pasM = max(1.5, v * 0.115)
        let xa = Double(x0 - 1) * 2, xb = Double(x1 - 1) * 2
        let n = Int((b - a) / pasM)
        guard n > 1, zar.sansa(0.8) else { return }
        // mijlocul săriturii cade deasupra obstacolului
        let salt = v * lume.timpSaritura
        for i in 0..<n where c.monede.count < Camp.capMonede {
            let zi = a + Double(i) * pasM
            var f = min(1, max(0, (zi - a) / (b - a) * 2.4))
            f = f * f * (3 - 2 * f)
            var y = 0.6
            if arc {
                let k = (zi - (z + 0.35)) / (salt / 2)
                if abs(k) < 1 { y += (lume.inaltimeSaritura - 0.1) * (1 - k * k) }
            }
            if sus { y += Obstacol.inaltimePlatforma } else { y += c.sol(z: zi, x: xa + (xb - xa) * f) }
            c.monede.append(Moneda(z: zi, x: xa + (xb - xa) * f, y: y))
        }
    }

    /// Un șir scurt lângă un pericol, ca tentație.
    mutating func ispita(_ c: inout Camp, _ buna: Int, _ v: Double, _ d: Double) {
        guard zar.sansa(0.16) else { return }
        let b = (buna + 1 + zar.intreg(2)) % 3
        guard blocat[b] < z - 9 else { return }
        for i in 0..<4 where c.monede.count < Camp.capMonede { c.monede.append(Moneda(z: z - 8 + Double(i) * 1.7, x: Double(b - 1) * 2, y: 0.6)) }
    }

    mutating func obiecte(_ c: inout Camp, _ buna: Int) {
        let zo = z + Reglaje.viteza(la: z) * ritm(z) * 0.45
        guard peRampaPana < z else { return }
        if z > urmatorulPortal {
            puneObiect(Obiect(.portal, banda: buna, z: zo), in: &c)
            urmatorulPortal = z + zar.real(1300, 2300)
        } else if z > urmatorulObiect {
            let r = zar.real()
            let f: FelObiect = r < 0.24 ? .magnet : r < 0.42 ? .casca : r < 0.62 ? .aurDublu : r < 0.74 ? .avion : r < 0.93 ? .scorDublu : r < 0.975 ? .cheie : .diamant
            puneObiect(Obiect(f, banda: buna, z: zo), in: &c)
            urmatorulObiect = z + zar.real(190, 330)
        }
    }

    // MARK: Mecanica proprie a fiecărei lumi

    /// Întoarce `false` dacă nu este loc; altfel pune rândul și mută `z`.
    mutating func special(_ c: inout Camp, v: Double, dz: Double, d: Double) -> Bool {
        guard ocupat.allSatisfy({ $0 <= z }) else { return false }
        let p = bandaBuna, av = v * Reglaje.avertizare
        let vecin = p == 1 ? (zar.sansa(0.5) ? 0 : 2) : 1
        func liber(_ b: Int) -> Bool { blocat[b] <= z - dz * 0.72 }
        var final = p
        var urmator = dz

        switch lume {
        case .cartier:      // mașină parcată cu rampă, între garduri
            platforma(p, lungime: dz + 4, &c)
            for b in 0..<3 where b != p { pune(simplu(zar.sansa(0.5) ? .jos : .inalt, b, v), in: &c); ocupat[b] = z + 1 }
            monede(c: &c, de: z, la: z + dz, x0: p, x1: p, arc: false, v: v, sus: true)
        case .neon:         // semaforul se face verde și tramvaiele pornesc pe două benzi
            guard liber(vecin) else { return false }
            final = zar.sansa(0.5) ? vecin : p
            for b in 0..<3 where b != final {
                var o = Obstacol(.plin, banda: b, z: z, lungime: 12)
                o.miscare = .vine; o.raport = 0.6; o.avertizare = v * 1.7; o.model = 3
                pune(o, in: &c); ocupat[b] = z + o.raport * o.avertizare + 12
            }
            monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.3, x0: p, x1: final, arc: false, v: v)
        case .insula:       // valul acoperă o bandă; uneori lipsește o bucată de pod
            if zar.sansa(0.45) {
                for b in 0..<3 { var o = Obstacol(.groapa, banda: b, z: z, lungime: min(3.4, v * 0.2)); o.model = 1; pune(o, in: &c); ocupat[b] = z + 4 }
                monede(c: &c, de: z - dz * 0.4, la: z + dz * 0.4, x0: p, x1: p, arc: true, v: v)
            } else {
                guard liber(vecin) else { return false }
                final = vecin
                var o = Obstacol(.plin, banda: p, z: z, lungime: dz * 0.5)
                o.miscare = .traverseaza; o.avertizare = av; o.directie = p == 0 ? -1 : 1; o.model = 4
                pune(o, in: &c); ocupat[p] = o.sfarsit + 1; blocat[p] = o.sfarsit
                monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.4, x0: p, x1: final, arc: false, v: v)
            }
        case .padure:
            if zar.sansa(0.5) {     // ciuperca te aruncă peste un perete de trunchiuri
                var o = Obstacol(.trambulina, banda: p, z: z, lungime: 1.2); o.model = 1
                pune(o, in: &c)
                let salt = v * lume.timpSaritura * 1.62
                for b in 0..<3 where b != p { var g = Obstacol(.plin, banda: b, z: z + salt * 0.5, lungime: 1.6); g.model = 2; pune(g, in: &c) }
                var g = Obstacol(.jos, banda: p, z: z + salt * 0.5, lungime: 1.6); g.model = 2
                pune(g, in: &c)
                for i in 0..<8 where c.monede.count < Camp.capMonede {
                    let k = Double(i) / 7 * 2 - 1
                    c.monede.append(Moneda(z: z + salt * (0.5 + 0.42 * k), x: Double(p - 1) * 2, y: 0.8 + 3.6 * (1 - k * k * 0.85)))
                }
                for b in 0..<3 { ocupat[b] = z + salt; blocat[b] = z + salt * 0.5 + 2 }
                urmator = salt + dz * 0.8
            } else {                // bușteni care se rostogolesc
                for b in 0..<3 {
                    var o = Obstacol(.jos, banda: b, z: z, lungime: 1.1)
                    o.miscare = .vine; o.raport = 0.35; o.avertizare = v * 2; o.model = 1
                    pune(o, in: &c); ocupat[b] = z + o.raport * o.avertizare + 2
                }
                monede(c: &c, de: z - dz * 0.4, la: z + dz * 0.4, x0: p, x1: p, arc: true, v: v)
            }
        case .canion:       // prăpastie peste tot sau vagonete pe două șine
            if zar.sansa(0.55) {
                for b in 0..<3 { pune(Obstacol(.groapa, banda: b, z: z, lungime: min(4.2, v * 0.24)), in: &c); ocupat[b] = z + 5 }
                monede(c: &c, de: z - dz * 0.4, la: z + dz * 0.4, x0: p, x1: p, arc: true, v: v)
            } else {
                guard liber(vecin) else { return false }
                final = zar.sansa(0.6) ? vecin : p
                for b in 0..<3 where b != final {
                    var o = Obstacol(.plin, banda: b, z: z, lungime: 6)
                    o.miscare = .vine; o.raport = 0.7; o.avertizare = v * 1.8; o.model = 3
                    pune(o, in: &c); ocupat[b] = z + o.raport * o.avertizare + 6
                }
                monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.3, x0: p, x1: final, arc: false, v: v)
            }
        case .arctica:      // gheață: mutarea durează mai mult, deci banda bună se vede din timp
            guard liber(vecin) else { return false }
            final = vecin
            pune(Obstacol(.gheata, banda: 1, z: z - dz * 0.75, lungime: dz * 1.6), in: &c)
            for b in 0..<3 where b != final { var o = Obstacol(.plin, banda: b, z: z, lungime: 1.6); o.model = 3; pune(o, in: &c); ocupat[b] = z + 2; blocat[b] = z + 1.6 }
            monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.4, x0: p, x1: final, arc: false, v: v)
        case .vulcan:
            guard liber(vecin) else { return false }
            final = vecin
            if zar.sansa(0.5) {     // lava acoperă două benzi
                for b in 0..<3 where b != final {
                    var o = Obstacol(.groapa, banda: b, z: z, lungime: dz * 0.55)
                    o.miscare = .dispare; o.avertizare = av; o.model = 2
                    pune(o, in: &c); ocupat[b] = o.sfarsit + 1; blocat[b] = o.sfarsit
                }
            } else {                // pietre care cad
                for b in 0..<3 where b != final {
                    var o = Obstacol(.plin, banda: b, z: z, lungime: 1.8)
                    o.miscare = .cade; o.avertizare = av * 1.6; o.model = 3
                    pune(o, in: &c); ocupat[b] = z + 3; blocat[b] = z + 1.8
                }
            }
            monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.4, x0: p, x1: final, arc: false, v: v)
        case .templu:
            if zar.sansa(0.5) {     // țepi cu ritm
                for b in 0..<3 {
                    var o = Obstacol(.jos, banda: b, z: z, lungime: 1)
                    o.miscare = .ritm; o.avertizare = av; o.model = 1
                    pune(o, in: &c); ocupat[b] = z + 1.5
                }
                monede(c: &c, de: z - dz * 0.4, la: z + dz * 0.4, x0: p, x1: p, arc: true, v: v)
            } else {                // uși care se închid; pe o bandă poți aluneca pe dedesubt
                for b in 0..<3 {
                    var o = Obstacol(b == p ? .inalt : .plin, banda: b, z: z, lungime: 1)
                    o.miscare = .cade; o.avertizare = av * 1.6; o.model = 4
                    pune(o, in: &c); ocupat[b] = z + 1.5; blocat[b] = z + 1
                }
            }
        case .nori:
            if zar.sansa(0.5) {     // plăcile de pe două benzi cad
                guard liber(vecin) else { return false }
                final = vecin
                for b in 0..<3 where b != final {
                    var o = Obstacol(.groapa, banda: b, z: z, lungime: dz * 0.5)
                    o.miscare = .dispare; o.avertizare = av; o.model = 3
                    pune(o, in: &c); ocupat[b] = o.sfarsit + 1; blocat[b] = o.sfarsit
                }
                monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.4, x0: p, x1: final, arc: false, v: v)
            } else {                // curent de aer: te mută singur o bandă
                final = vecin
                guard liber(vecin) else { return false }
                var o = Obstacol(.vant, banda: 1, z: z - dz * 0.35, lungime: 5); o.directie = Int8(vecin - p)
                pune(o, in: &c)
                var g = Obstacol(.plin, banda: p, z: z + dz * 0.35, lungime: 1.6); g.model = 2
                pune(g, in: &c); ocupat[p] = z + dz * 0.35 + 2; blocat[p] = ocupat[p]
                monede(c: &c, de: z - dz * 0.35, la: z + dz * 0.5, x0: p, x1: final, arc: false, v: v)
                urmator = dz * 1.35
            }
        case .statie:       // porți laser cu ritm
            let tip = zar.intreg(3)
            if tip == 2, !liber(vecin) { return false }
            final = tip == 2 ? vecin : p
            for b in 0..<3 {
                if tip == 2 && b == final { continue }
                var o = Obstacol(tip == 0 ? .jos : tip == 1 ? .inalt : .plin, banda: b, z: z, lungime: 0.6)
                o.miscare = .ritm; o.avertizare = av; o.model = 1
                pune(o, in: &c); ocupat[b] = z + 1; blocat[b] = tip == 2 ? z + 1 : blocat[b]
            }
            monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.4, x0: p, x1: final, arc: tip == 0, v: v)
        }
        bandaBuna = final
        z += urmator
        return true
    }

    // MARK: Zona bonus

    mutating func randBonus(_ c: inout Camp) {
        let v = Reglaje.viteza(la: z), dz = v * 1.5
        let anterior = bandaBuna
        let nou = min(2, max(0, anterior + zar.intreg(3) - 1))
        randuri += 1
        if randuri % 3 == 0, nou == anterior { pune(simplu(.jos, anterior, v), in: &c); arcBonus(&c, anterior, v) } else {
            for r in 0..<3 {    // șerpuire deasă, pe trei rânduri de monede
                let n = Int(dz / 1.9)
                for i in 0..<n where c.monede.count < Camp.capMonede && (r == 0 || i % 2 == 0) {
                    let f = Double(i) / Double(n), e = f * f * (3 - 2 * f)
                    let x = Double(anterior - 1) * 2 + Double(nou - anterior) * 2 * e
                    if r == 0 { c.monede.append(Moneda(z: z + f * dz, x: x, y: 0.6)) } else if r == 1 { c.monede.append(Moneda(z: z + f * dz, x: x, y: 1.3)) }
                }
            }
        }
        if randuri % 11 == 0 { puneObiect(Obiect(zar.sansa(0.3) ? .diamant : .aurDublu, banda: nou, z: z + dz), in: &c) }
        bandaBuna = nou; z += dz
        for i in 0..<3 { ocupat[i] = z; blocat[i] = z }
    }
    mutating func arcBonus(_ c: inout Camp, _ b: Int, _ v: Double) {
        let salt = v * lume.timpSaritura
        for i in 0..<9 where c.monede.count < Camp.capMonede {
            let k = Double(i) / 4 - 1
            c.monede.append(Moneda(z: z + 0.35 + k * salt / 2, x: Double(b - 1) * 2, y: 0.6 + 1.3 * (1 - k * k)))
        }
    }

    // MARK: Bătălia cu șeful

    /// Tiparele de atac, câte unul pentru fiecare lume. 0 bombă pe banda ta, 1 bombe pe două benzi, 2 undă joasă,
    /// 3 undă înaltă, 4 proiectil din față, 5 bombe pe margini, 9 bomba albastră.
    static let tipare: [[Int]] = [
        [0, 0, 9], [4, 0, 4, 9], [2, 0, 2, 9], [0, 1, 0, 9], [4, 1, 4, 9],
        [1, 5, 1, 9], [0, 2, 1, 9], [3, 1, 3, 9], [2, 3, 0, 9], [1, 2, 3, 4, 9],
    ]

    mutating func randSef(_ nivel: Int, _ c: inout Camp) {
        let v = Reglaje.viteza(la: z)
        let t = max(lume.ritmMinim + 0.04, 1.5 - 0.07 * Double(min(nivel, 9)) - 0.2 * dificultate(z)), dz = v * t
        let tipar = Self.tipare[lume.rawValue], p = bandaBuna, av = v * Reglaje.avertizare
        let vecin = p == 1 ? (zar.sansa(0.5) ? 0 : 2) : 1
        func bomba(_ b: Int, _ s: inout Generator, _ c: inout Camp) {
            var o = Obstacol(.plin, banda: b, z: s.z, lungime: 1.2)
            o.miscare = .cade; o.avertizare = av * 1.6; o.model = 9
            s.pune(o, in: &c)
        }
        func unda(_ f: Fel, _ s: inout Generator, _ c: inout Camp) {
            for b in 0..<3 {
                var o = Obstacol(f, banda: b, z: s.z, lungime: 0.7)
                o.miscare = .vine; o.raport = 0.3; o.avertizare = v * 1.8; o.model = 9
                s.pune(o, in: &c)
            }
        }
        var final = p
        switch tipar[tiparSef % tipar.count] {
        case 0: bomba(p, &self, &c); final = vecin
        case 1: final = zar.sansa(0.5) ? vecin : p; for b in 0..<3 where b != final { bomba(b, &self, &c) }
        case 2: unda(.jos, &self, &c)
        case 3: unda(.inalt, &self, &c)
        case 4:
            var o = Obstacol(.plin, banda: p, z: z, lungime: 2)
            o.miscare = .vine; o.raport = 0.6; o.avertizare = v * 1.7; o.model = 9
            pune(o, in: &c); final = vecin
        case 5: bomba(0, &self, &c); bomba(2, &self, &c); final = 1
            if p != 1 { final = 1 }
        default: puneObiect(Obiect(.bombaAlbastra, banda: vecin, z: z), in: &c); final = vecin
        }
        monede(c: &c, de: z - dz * 0.6, la: z + dz * 0.2, x0: p, x1: final, arc: tipar[tiparSef % tipar.count] == 2, v: v)
        tiparSef += 1
        bandaBuna = final; z += dz
        for i in 0..<3 { ocupat[i] = z; blocat[i] = z - dz }
    }
}

extension Lume {
    /// Lumile în care trec vehicule sau creaturi din față și în afara mecanicii proprii.
    var areTraficDinFata: Bool {
        switch self { case .cartier, .neon, .canion, .arctica, .statie: true; default: false }
    }
}

/// Tot ce se află pe drum. Capacitatea se rezervă o singură dată, la început.
public struct Camp: Sendable {
    public static let capMonede = 260, capObstacole = 110, capObiecte = 24
    public var obstacole = ContiguousArray<Obstacol>()
    public var monede = ContiguousArray<Moneda>()
    public var obiecte = ContiguousArray<Obiect>()

    public init() {
        obstacole.reserveCapacity(Self.capObstacole + 20)
        monede.reserveCapacity(Self.capMonede)
        obiecte.reserveCapacity(Self.capObiecte)
    }

    /// Înălțimea platformei de sub un punct, pentru monede.
    func sol(z: Double, x: Double) -> Double {
        var h = 0.0
        for o in obstacole where o.fel == .platforma && abs(o.x - x) < 0.95 && z > o.z - o.rampa && z < o.sfarsit {
            h = max(h, Obstacol.inaltimePlatforma * min(1, max(0, (z - o.z + o.rampa) / max(0.1, o.rampa))))
        }
        return h
    }

    /// Scoate ce a rămas în urmă, fără alocări.
    public mutating func curata(inainteDe z: Double) {
        obstacole.removeAll { $0.sfarsit < z }
        monede.removeAll { $0.z < z }
        obiecte.removeAll { $0.z < z }
    }
    public mutating func goleste(de a: Double, la b: Double, siMonede: Bool = false) {
        obstacole.removeAll { $0.sfarsit > a && $0.z - $0.rampa < b }
        obiecte.removeAll { $0.z > a && $0.z < b && $0.fel == .portal }
        if siMonede { monede.removeAll { $0.z > a && $0.z < b } }
    }
}
