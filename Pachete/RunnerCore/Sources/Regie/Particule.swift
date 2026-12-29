import Foundation
import RunnerCore

/// Efectele mici, toate într-un singur draw call. Locurile sunt împărțite pe culori: praf, scântei, foc, fum.
struct Particule {
    enum Fel { case praf, scanteie, foc, fum }
    private struct P { var poz = V3.zero, vit = V3.zero, rot = V3.zero, viata: Float = 0, total: Float = 1, marime: Float = 0, greutate: Float = 0, creste: Float = 0 }
    private var p: ContiguousArray<P>
    private var urmator = [0, 16, 32, 42]
    private static let zone = [(0, 16), (16, 32), (32, 42), (42, 48)]
    private var zar = Zar(77)
    let confeti: Bool
    /// Cât din efecte se desenează (treptele de calitate).
    var densitate: Float = 1
    private var rest: Float = 0

    init(confeti: Bool) { self.confeti = confeti; p = ContiguousArray(repeating: P(), count: confeti ? 40 : 48) }
    var active: Int { p.reduce(0) { $0 + ($1.viata > 0 ? 1 : 0) } }

    private mutating func r(_ a: Float, _ b: Float) -> Float { Float(zar.real(Double(a), Double(b))) }

    mutating func arunca(_ f: Fel, _ n: Int, la o: V3, viteza v: Float, sus: Float, marime: Float, viata: Float, greutate: Float = 12, creste: Float = 0) {
        let k = f == .praf ? 0 : f == .scanteie ? 1 : f == .foc ? 2 : 3, (a, b) = confeti ? (0, 40) : Self.zone[k]
        rest += Float(n) * densitate; let m = Int(rest); rest -= Float(m)
        for _ in 0..<m {
            var i = confeti ? urmator[0] : urmator[k]
            if i >= b { i = a }
            if confeti { urmator[0] = i + 1 } else { urmator[k] = i + 1 }
            let u = r(0, 2 * .pi), l = r(0.3, 1) * v
            p[i] = P(poz: o, vit: V3(cos(u) * l, sus * r(0.5, 1.15), sin(u) * l), rot: V3(r(0, 6), r(0, 6), r(0, 6)), viata: viata * r(0.7, 1.1), total: viata, marime: marime * r(0.7, 1.2), greutate: greutate, creste: creste)
        }
    }

    /// `inapoi` = cât a înaintat lumea în acest cadru.
    mutating func pas(_ dt: Float, inapoi: Float, in g: inout Grup) {
        var vreuna = false
        for i in p.indices {
            guard p[i].viata > 0 else { continue }
            p[i].viata -= dt
            if p[i].viata <= 0 { g.oase[i] = .ascuns; continue }
            vreuna = true
            p[i].vit.y -= p[i].greutate * dt
            p[i].poz += p[i].vit * dt; p[i].poz.z += inapoi
            if p[i].poz.y < 0.04, p[i].greutate > 0 { p[i].poz.y = 0.04; p[i].vit *= 0.4 }
            // fumul și focul se micșorează lângă cameră, ca să nu acopere jucătorul
            let langa = i >= 32 && !confeti ? limita((1 - p[i].poz.z) / 7, 0.12, 1) : 1
            let f = p[i].viata / p[i].total, s = langa * p[i].marime * (p[i].creste > 0 ? (1 + p[i].creste * (1 - f)) * min(1, f * 2.2) : min(1, f * 1.8))
            if confeti { p[i].rot += V3(5, 7, 3) * dt; p[i].vit.x *= 1 - dt * 1.5; p[i].vit.z *= 1 - dt * 1.5; p[i].vit.y = max(p[i].vit.y, -2.2) }
            g.oase[i] = Loc(p[i].poz, confeti ? Q4(euler: p[i].rot) : .unu, V3(repeating: s))
        }
        g.vizibil = vreuna
    }
}
