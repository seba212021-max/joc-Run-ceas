/// Joacă singur. Folosit la testele de anduranță, la simularea economiei și la măsurarea performanței pe ceas.
public struct Bot: Sendable {
    /// Cât de des scapă din vedere un pericol și cât îi ia să reacționeze.
    public var neatentie: Double
    public var reactie: Double
    var zar: Zar
    var asteapta = 0.0
    var orbPana = 0.0
    public init(neatentie: Double, reactie: Double, samanta: UInt64) { self.neatentie = neatentie; self.reactie = reactie; zar = Zar(samanta) }
    public static func perfect(_ s: UInt64) -> Bot { Bot(neatentie: 0, reactie: 0.08, samanta: s) }

    /// Se cheamă o dată la fiecare pas al simulării.
    public mutating func pas(_ c: Cursa) {
        asteapta -= Reglaje.pas
        guard asteapta <= 0, c.faza == .alearga else { return }
        asteapta = 0.1
        if c.timp < orbPana { return }
        if neatentie > 0, zar.sansa(neatentie * 0.1) { orbPana = c.timp + zar.real(0.5, 1.1); return }

        // dintre comenzile după care mai există o cale, o alege pe cea cu mai mult aur
        var ales: Comanda? = nil, scorAles = -1000.0
        for k in [nil, .stanga, .dreapta, .sus, .jos] as [Comanda?] {
            guard let e = evalueaza(c, k) else { continue }
            let total = e - (k == nil ? 0 : k == .sus || k == .jos ? 0.9 : 0.45)
            if total > scorAles { scorAles = total; ales = k }
        }
        if let ales { c.comanda(ales); asteapta = max(0.1, reactie) }
    }

    /// Aurul de pe banda aleasă, sau `nil` dacă nu mai există scăpare în următoarea secundă și jumătate.
    private func evalueaza(_ c: Cursa, _ k: Comanda?) -> Double? {
        var a = c.alergator
        if let k, !a.comanda(k, lume: c.pregatire.lume) { return nil }
        let s = a.s, v = c.viteza, zboara = a.zboara, xFinal = Double(a.banda - 1) * 2
        if !zboara {
            let r = Verificator.verifica(c.camp, lume: c.pregatire.lume, de: s, la: s + v * 1.5, banda: a.banda, din: a, pauza: 0.17, limita: 2500, reactie: 0.17, viteza: { _ in v })
            if !r.trece { return -500 + r.blocatLa - s }
        }
        var scor = 0.0
        for m in c.camp.monede where m.z > s + 1 && m.z < s + v * 1.1 && abs(m.x - xFinal) < 1 && (m.y < 3.5) != zboara { scor += 0.14 }
        for o in c.camp.obiecte where o.z > s && o.z < s + v * 1.1 && abs(o.x - xFinal) < 1 { scor += 4 }
        if c.hot.activ, c.hot.decalaj < 4, abs(c.hot.x - xFinal) < 1 { scor += 4 }
        return scor
    }
}
