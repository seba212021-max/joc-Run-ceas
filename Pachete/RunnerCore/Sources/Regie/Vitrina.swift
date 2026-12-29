import Foundation
import RunnerCore

/// Scena din meniuri: personajul în fața facilităților din lumea lui, cu o cameră care se plimbă între ele.
public final class Vitrina: Spectacol {
    /// Ce se vede: atât cât îi trebuie scenei din progres.
    public struct Stare: Equatable, Sendable {
        public var lume: Lume, personaj: Int, costum: Int
        /// Pentru fiecare facilitate a lumii: nivelul părților și unde se lucrează.
        public var niveluri: [[Int]], santiere: [[Bool]]
        public init(_ p: Progres, lume l: Lume? = nil, personaj q: Int? = nil, costum c: Int? = nil) {
            lume = l ?? p.lume; personaj = q ?? p.personaj; costum = c ?? p.costumAles[q ?? p.personaj]
            let f = Facilitate.din(lume)
            niveluri = f.map { p.cladiri[$0.id] }; santiere = f.map { p.santiere[$0.id].map { $0 > 0 } }
        }
    }
    public enum Privire: Equatable, Sendable { case acasa, personaj, facilitate(Int), parte(Int, Int) }

    public let catalog: Catalog, stare: Stare
    public let cadru = Cadru()
    public var privire = Privire.acasa
    /// Personajul se bucură cât timp este pozitiv.
    private var bucurie: Float = 0

    private let animator: Animator
    private var confeti = Particule(confeti: true), praf = Particule(confeti: false)
    private var timp: Float = 0, ochi = V3.zero, tinta = V3.zero, unghi: Float = 50, primul = true
    private var nou: (f: Int, p: Int, t: Float)?
    private struct Piesa { var model: Int, f: Int, p: Int, centru: V3, marime: V3, lucru: Bool }
    private var piese: [Piesa] = []
    private var cer = -1, scena = -1, schela = -1, podium = -1, pePodium = false
    private var lumina = Atmosfera(ceata: .zero, sus: .one, jos: .one, soare: .one)
    private let distantaIntre: Float = 17, zCladire: Float = -10

    public init(_ s: Stare, catalog k: Catalog) {
        stare = s; catalog = k
        let nume = "p\(s.personaj)_\(s.costum)", i = k[nume]
        animator = Animator(pivoti: i >= 0 ? k.intrari[i].model.oase : [V3](repeating: .zero, count: 18), stil: Stil.personaje[s.personaj])
        cer = k["l\(s.lume.rawValue)_cer"]; scena = k["l\(s.lume.rawValue)_scena"]; schela = k["schela"]; podium = k["podium"]
        for (f, fac) in Facilitate.din(s.lume).enumerated() {
            for p in fac.parti.indices {
                let m = k["f\(fac.id)_\(p)_\(s.niveluri[f][p])"]
                guard m >= 0 else { continue }
                let e = k.intrari[m].model
                piese.append(Piesa(model: m, f: f, p: p, centru: (e.minim + e.maxim) / 2, marime: e.maxim - e.minim, lucru: s.santiere[f][p]))
            }
        }
        for n in [nume, "confeti", k["scantei"] >= 0 ? "scantei" : "particule", "umbre", "praf_\(s.lume.rawValue)"] { cadru.grupuri.append(Grup(model: k[n], oase: ContiguousArray(repeating: .ascuns, count: k[n] >= 0 ? k.intrari[k[n]].model.oase.count : 1), vizibil: false)) }
        cadru.atmosfera = Teme.atmosfera(s.lume); cadru.atmosfera.curba = SIMD2(0, -0.0006)
        if Grafica.are(.contur) { cadru.atmosfera.conturPersonaj = cadru.atmosfera.contur > 0.5 ? 2.8 : 1.3; cadru.atmosfera.contrast = 0.22 }
        lumina = cadru.atmosfera
        pas(0)
    }

    public static func necesare(_ s: Stare) -> [Resurse.Cerere] {
        let w = "l\(s.lume.rawValue)_", f = Facilitate.din(s.lume)
        var r = [Resurse.Cerere(nume: w + "cer", strat: .cer, copii: 1), Resurse.Cerere(nume: w + "scena", strat: .drum, copii: f.count + 2)]
        for (i, x) in f.enumerated() { for p in x.parti.indices { r.append(Resurse.Cerere(nume: "f\(x.id)_\(p)_\(s.niveluri[i][p])", strat: .obisnuit, copii: 1)) } }
        r.append(Resurse.Cerere(nume: "schela", strat: .obisnuit, copii: 12))
        if Grafica.are(.podium) { r.append(Resurse.Cerere(nume: "podium", strat: .drum, copii: 1)) }
        for n in ["p\(s.personaj)_\(s.costum)", "confeti", Grafica.are(.praf) ? "scantei" : "particule"] { r.append(Resurse.Cerere(nume: n, strat: .obisnuit, copii: 0)) }
        r.append(Resurse.Cerere(nume: "umbre", strat: .transparent, copii: 0))
        if !Grafica.pornite.isDisjoint(with: [.praf, .monede]) { r.append(Resurse.Cerere(nume: "praf_\(s.lume.rawValue)", strat: .transparent, copii: 0)) }
        return r
    }

    /// Camera pornește din același loc ca în scena înlocuită.
    public func preia(_ v: Vitrina) { guard v.stare.lume == stare.lume else { return }; ochi = v.ochi; tinta = v.tinta; unghi = v.unghi; timp = v.timp; primul = false; privire = v.privire; pePodium = v.pePodium }

    /// Partea abia ridicată apare cu un salt și confetti.
    public func construit(_ f: Int, _ p: Int) {
        nou = (f, p, 0); bucurie = 2.6
        guard let x = piese.first(where: { $0.f == f && $0.p == p }) else { return }
        let c = loc(f) + x.centru
        confeti.arunca(.praf, 40, la: c + V3(0, x.marime.y / 2, 2), viteza: 4.5, sus: 5.5, marime: 0.2, viata: 1.9, greutate: 7)
        praf.arunca(.praf, 14, la: V3(c.x, 0.3, c.z + x.marime.z / 2), viteza: 3.5, sus: 1.5, marime: 0.35, viata: 0.7, greutate: 1, creste: 1.5)
    }
    public func bucura() { bucurie = 2.2; confeti.arunca(.praf, 40, la: V3(focX, 3.4, 1), viteza: 3, sus: 3, marime: 0.13, viata: 1.8, greutate: 6) }

    private func loc(_ f: Int) -> V3 { V3(Float(f) * distantaIntre, 0, zCladire) }
    private var focX: Float { switch privire { case .facilitate(let f), .parte(let f, _): Float(f) * distantaIntre; default: 0 } }

    public func pas(_ d: Double) {
        let dt = Float(min(d, 0.1)); timp += dt
        // --- camera
        var o = V3(0, 1.75, 5.3), t = V3(0, 1.0, -1), u: Float = 50, ap: Float = 4
        switch privire {
        case .acasa: o.x = 0.25 * sin(timp * 0.25); o.y = 1.5; t = V3(0, 0.56, 0)      // picioarele rămân deasupra rândului cu obiectivul
        case .personaj: o = V3(0, 1.25, 6.4); t = V3(0, 0.42, 0); u = 48      // tot corpul între nume și panoul de jos
        case .facilitate(let f): let c = loc(f); o = c + V3(2.2 * sin(timp * 0.22), 5.4, 19.5); t = c + V3(0, 1.4, 0); u = 44
        case .parte(let f, let p):
            let c = loc(f), x = piese.first { $0.f == f && $0.p == p }, m = c + (x?.centru ?? V3(0, 2, 0)), r = max(2.2, (x?.marime ?? V3(repeating: 3)).max())
            o = m + V3(0.35 * r + 0.5 * sin(timp * 0.4), 0.45 * r + 0.8, 4.5 + 2.4 * r); t = m - V3(0, 0.25 * r + 0.45, 0); u = 44; ap = 5
        }
        // podiumul este alt loc: camera nu zboară până la el, ci apare direct acolo
        let pod = privire == .personaj && podium >= 0
        if pod != pePodium { pePodium = pod; primul = true }
        if pod { t.y = 0.36 }
        cadru.atmosfera = pod ? Teme.studio : lumina
        if primul { ochi = o; tinta = t; unghi = u; primul = d == 0 }
        let k = min(1, dt * ap); ochi += (o - ochi) * k; tinta += (t - tinta) * k; unghi += (u - unghi) * k
        cadru.ochi = ochi; cadru.tinta = tinta; cadru.unghi = unghi

        // --- decorul
        cadru.instante.removeAll(keepingCapacity: true)
        if pod { cadru.pune(podium, Loc(.zero)) } else { cadru.pune(cer, Loc(V3(ochi.x, ochi.y - 3, ochi.z))) }
        // ce nu intră în cadru nu se desenează
        let fata = normal(tinta - ochi), lat = normal(V3(-fata.z, 0, fata.x)), tg = tan(unghi * .pi / 360) * 0.86, sec = (1 + tg * tg).squareRoot()
        let ochi = ochi
        func seVede(_ c: V3, _ r: Float) -> Bool { let d = c - ochi, z = (d * fata).sum(); return z > -r && abs((d * lat).sum()) < z * tg + r * sec }
        if !pod { for f in -1...stare.niveluri.count { let x = Float(f) * distantaIntre; if seVede(V3(x, 2, -8.5), 19.5) { cadru.pune(scena, Loc(V3(x, 0, 0))) } } }
        if var n = nou { n.t += dt; nou = n.t > 1.2 ? nil : n }
        var santiere = 0
        for x in piese where !pod {
            var l = Loc(loc(x.f))
            guard seVede(l.poz + x.centru, (x.marime * x.marime).sum().squareRoot() / 2) else { continue }
            if let n = nou, n.f == x.f, n.p == x.p {
                let q = n.t / 0.75, s = q >= 1 ? 1 : 1 - pow(2, -9 * q) * cos(q * 11)
                l.scara = V3(0.55 + 0.45 * s, max(0.02, s), 0.55 + 0.45 * s)
                l.poz += V3(x.centru.x, 0, x.centru.z) * (1 - l.scara)      // crește din propriul loc
            }
            cadru.pune(x.model, l)
            if x.lucru, santiere < 12 {
                santiere += 1
                let c = loc(x.f) + V3(x.centru.x, 0, x.centru.z + x.marime.z / 2 + 0.5)
                cadru.pune(schela, Loc(c, .unu, V3(repeating: limita(max(x.marime.x, x.marime.y) / 3, 0.6, 1.5))))
                if dt > 0, Int(timp * 6) % 5 == 0 { praf.arunca(.scanteie, 1, la: c + V3(0, 1.2, 0.2), viteza: 1.5, sus: 2.5, marime: 0.14, viata: 0.4) }
            }
        }
        // --- personajul
        bucurie = max(0, bucurie - dt)
        let laCladire = privire != .acasa && privire != .personaj
        let pozitie = laCladire ? V3(focX + 5.6, 0, -4.2) : .zero
        var st = Animator.Stare(); st.acasa = bucurie > 0 ? 2 : 1
        animator.pas(st, dt: dt); animator.rade = bucurie > 0 ? 1 : 0
        let yaw: Float = .pi + (privire == .personaj ? 0.5 * sin(timp * 0.6) : laCladire ? 0.5 : -0.12)
        var laParte = false; if case .parte = privire { laParte = true }      // la o parte de clădire se vede numai ea
        cadru.grupuri[0].vizibil = cadru.grupuri[0].model >= 0 && !laParte
        let salt: Float = bucurie > 0 ? 0.22 * abs(sin(timp * 8)) : 0
        animator.scrie(&cadru.grupuri[0].oase, loc: Loc(pozitie + V3(0, salt, 0), euler: V3(0, yaw, 0)))
        cadru.grupuri[3].vizibil = !laParte
        cadru.grupuri[3].oase[0] = Loc(pozitie + V3(0, 0.03, 0), .unu, V3(0.62, 1, 0.5))
        confeti.pas(dt, inapoi: 0, in: &cadru.grupuri, 1); praf.pas(dt, inapoi: 0, in: &cadru.grupuri, 2, moale: 4)
    }
}
