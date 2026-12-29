import Foundation
import RunnerCore

/// Efectele mici. Locurile sunt împărțite pe culori: praf, scântei, foc, fum. Praful și fumul au și un model moale, transparent („praf_<lume>”).
struct Particule {
    enum Fel { case praf, scanteie, foc, fum, clipire }
    private struct P { var poz = V3.zero, vit = V3.zero, rot = V3.zero, viata: Float = 0, total: Float = 1, marime: Float = 0, greutate: Float = 0, creste: Float = 0 }
    private var p: ContiguousArray<P>
    private var urmator = [0, 16, 32, 42, 48]
    private static let zone = [(0, 16), (16, 32), (32, 42), (42, 48), (48, 50)]
    /// Cu praful moale ajung mai puține bucăți.
    private static let putine = [(0, 10), (16, 32), (32, 42), (42, 46), (48, 50)]
    private var zar = Zar(77)
    let confeti: Bool
    /// Cât din efecte se desenează (treptele de calitate).
    var densitate: Float = 1
    private var rest: Float = 0

    init(confeti: Bool) { self.confeti = confeti; p = ContiguousArray(repeating: P(), count: confeti ? 40 : 52) }
    var active: Int { p.reduce(0) { $0 + ($1.viata > 0 ? 1 : 0) } }

    private mutating func r(_ a: Float, _ b: Float) -> Float { Float(zar.real(Double(a), Double(b))) }

    mutating func arunca(_ f: Fel, _ n: Int, la o: V3, viteza v: Float, sus: Float, marime: Float, viata: Float, greutate: Float = 12, creste: Float = 0) {
        let k = f == .praf ? 0 : f == .scanteie ? 1 : f == .foc ? 2 : f == .fum ? 3 : 4, (a, b) = confeti ? (0, 40) : Grafica.are(.praf) ? Self.putine[k] : Self.zone[k]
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
    mutating func pas(_ dt: Float, inapoi: Float, in g: inout ContiguousArray<Grup>, _ tare: Int, moale: Int = -1, vechi: Int = -1) {
        let cuMoale = moale >= 0 && g[moale].model >= 0
        let cuVechi = vechi >= 0 && g[vechi].model >= 0
        var vreuna = false, vreunaMoale = false, vreunaVeche = false
        for i in p.indices {
            guard p[i].viata > 0 else { continue }
            p[i].viata -= dt
            // osul din modelul moale: 0–9 praful, 10–13 fumul, 14–15 clipirile
            let os = !cuMoale || confeti ? -1 : i >= 48 ? i - 34 : Grafica.are(.praf) ? (i < 10 ? i : i >= 42 && i < 46 ? i - 32 : -1) : -1
            // praful și fumul tari au modelul lor, când cel comun nu le mai conține
            let tare = cuVechi && os < 0 && (i < 16 || i >= 42) ? vechi : tare
            if p[i].viata <= 0 { if os >= 0 { g[moale].oase[os] = .ascuns } else if i < g[tare].oase.count { g[tare].oase[i] = .ascuns }; continue }
            if os >= 0 { vreunaMoale = true } else if cuVechi, tare == vechi { vreunaVeche = true } else { vreuna = true }
            p[i].vit.y -= p[i].greutate * dt
            p[i].poz += p[i].vit * dt; if i < 48 { p[i].poz.z += inapoi }      // clipirea rămâne lângă jucător
            if p[i].poz.y < 0.04, p[i].greutate > 0 { p[i].poz.y = 0.04; p[i].vit *= 0.4 }
            // fumul și focul se micșorează lângă cameră, ca să nu acopere jucătorul
            let langa = i >= 32 && !confeti ? limita((1 - p[i].poz.z) / 7, 0.12, 1) : 1
            let f = p[i].viata / p[i].total, s = langa * p[i].marime * (p[i].creste > 0 ? (1 + p[i].creste * (1 - f)) * min(1, f * 2.2) : min(1, f * 1.8))
            if confeti { p[i].rot += V3(5, 7, 3) * dt; p[i].vit.x *= 1 - dt * 1.5; p[i].vit.z *= 1 - dt * 1.5; p[i].vit.y = max(p[i].vit.y, -2.2) }
            if i >= 48, !confeti {      // clipirea crește și se stinge pe loc, puțin rotită
                let t = 1 - p[i].viata / p[i].total; if os >= 0 { g[moale].oase[os] = Loc(p[i].poz, Q4(0, 0, sin(t * 0.5), cos(t * 0.5)), V3(repeating: p[i].marime * sin(.pi * min(1, max(0.02, t))))) }
                continue
            }
            if os >= 0 { let k: Float = i < 16 ? 1.9 : 1.35; g[moale].oase[os] = Loc(p[i].poz + V3(0, s * k * 0.45, 0), .unu, V3(repeating: s * k)); continue }
            g[tare].oase[i] = Loc(p[i].poz, confeti ? Q4(euler: p[i].rot) : .unu, V3(repeating: s))
        }
        g[tare].vizibil = vreuna; if cuMoale { g[moale].vizibil = vreunaMoale }; if cuVechi { g[vechi].vizibil = vreunaVeche }
    }
}
