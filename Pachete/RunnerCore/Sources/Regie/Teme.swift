import RunnerCore

@inline(__always) func rgb(_ h: UInt32) -> V3 { V3(Float((h >> 16) & 255), Float((h >> 8) & 255), Float(h & 255)) / 255 }

/// Lumina și ceața fiecărei lumi. Ceața are culoarea orizontului din cer.
public enum Teme {
    static let lumi: [Atmosfera] = [
        Atmosfera(ceata: rgb(0xD3F1FF), sus: V3(0.62, 0.68, 0.80), jos: V3(0.46, 0.42, 0.44), soare: V3(0.56, 0.50, 0.38)),
        Atmosfera(ceata: rgb(0x5B2A9E), sus: V3(0.62, 0.55, 0.95), jos: V3(0.52, 0.34, 0.62), soare: V3(0.38, 0.40, 0.62), directieSoare: V3(-0.45, 0.72, 0.53), contur: 0.6),
        Atmosfera(ceata: rgb(0xC8FBFF), sus: V3(0.64, 0.74, 0.82), jos: V3(0.52, 0.50, 0.44), soare: V3(0.58, 0.50, 0.34)),
        Atmosfera(ceata: rgb(0xDDF3B8), sus: V3(0.58, 0.68, 0.60), jos: V3(0.40, 0.42, 0.34), soare: V3(0.62, 0.55, 0.32)),
        Atmosfera(ceata: rgb(0xFFD9A0), sus: V3(0.66, 0.62, 0.66), jos: V3(0.56, 0.40, 0.34), soare: V3(0.62, 0.46, 0.28)),
        Atmosfera(ceata: rgb(0xE6F4FF), sus: V3(0.66, 0.74, 0.90), jos: V3(0.52, 0.56, 0.70), soare: V3(0.46, 0.40, 0.36), contur: 0.45),
        Atmosfera(ceata: rgb(0x8E2A24), sus: V3(0.62, 0.48, 0.52), jos: V3(0.72, 0.34, 0.22), soare: V3(0.56, 0.38, 0.26), contur: 0.55),
        Atmosfera(ceata: rgb(0xBFE6C0), sus: V3(0.56, 0.66, 0.60), jos: V3(0.42, 0.44, 0.36), soare: V3(0.60, 0.54, 0.34)),
        Atmosfera(ceata: rgb(0xFFE1EE), sus: V3(0.70, 0.70, 0.86), jos: V3(0.60, 0.52, 0.62), soare: V3(0.52, 0.44, 0.36)),
        Atmosfera(ceata: rgb(0x1E1B4B), sus: V3(0.60, 0.66, 0.90), jos: V3(0.40, 0.34, 0.60), soare: V3(0.56, 0.54, 0.52), directieSoare: V3(-0.45, 0.72, 0.53), contur: 0.6),
    ]
    static let bonus = Atmosfera(ceata: rgb(0xFFE3B0), sus: V3(0.72, 0.68, 0.84), jos: V3(0.64, 0.50, 0.58), soare: V3(0.52, 0.44, 0.34))
    /// Culoarea prafului de la pași se ia din modelul de particule; aici doar cât de des apare.
    public static func atmosfera(_ l: Lume) -> Atmosfera {
        var a = lumi[l.rawValue]; guard Grafica.are(.paleta) else { return a }
        a.sus = satureaza(a.sus, 1.35) * 1.02; a.jos = satureaza(a.jos, 1.5) * 0.9; a.soare = satureaza(a.soare, 1.2) * 1.18
        return a
    }
    /// Lumina de studio din ecranul Personaje.
    static let studio = Atmosfera(ceata: rgb(0x0B0B13), sus: V3(0.74, 0.74, 0.92), jos: V3(0.44, 0.36, 0.52), soare: V3(0.70, 0.60, 0.46), directieSoare: V3(0.50, 0.62, 0.60), contur: 0.6, conturPersonaj: 2.4, contrast: 0.22)
    private static func satureaza(_ c: V3, _ k: Float) -> V3 { let g = (c.x + c.y + c.z) / 3; return V3(repeating: g) + (c - V3(repeating: g)) * k }
}

/// Numele modelelor de care are nevoie o cursă, cu numărul de copii pregătite din fiecare.
public enum Resurse {
    public struct Cerere: Sendable { public let nume: String, strat: Strat, copii: Int }

    static let feluri = ["jos", "inalt", "plin", "groapa", "platforma", "trambulina", "gheata", "vant"]
    /// (fel, variantă) existente în fiecare lume, pe lângă cele comune.
    static let speciale: [[String]] = [
        ["plin_1"], ["plin_1", "plin_3", "semafor"], ["plin_4"], ["jos_1", "jos_2", "trambulina_1"], ["plin_1", "plin_3"],
        ["plin_1", "plin_3", "gheata_0"], ["plin_3"], ["jos_1", "inalt_4", "plin_4"], ["vant_0"], ["plin_1", "jos_1", "inalt_1", "plin_1r"],
    ]
    static let cuGroapa: Set<Int> = [2, 4, 6, 8]

    public static func cursa(lume: Lume, personaj: Int, costum: Int) -> [Cerere] {
        let w = "l\(lume.rawValue)_"
        var r: [Cerere] = [Cerere(nume: w + "cer", strat: .cer, copii: 1), Cerere(nume: "cer_bonus", strat: .cer, copii: 1)]
        for v in 0..<6 { r.append(Cerere(nume: w + "drum_\(v)", strat: .drum, copii: 2)); r.append(Cerere(nume: w + "drum_\(v)_d", strat: .drum, copii: 5)) }
        for v in 0..<3 { r.append(Cerere(nume: "bonus_\(v)", strat: .drum, copii: 2)); r.append(Cerere(nume: "bonus_\(v)_d", strat: .drum, copii: 5)) }
        // fiecare obstacol are și o variantă simplă, „_d”, pentru depărtare
        func doua(_ n: String, _ copii: Int) { for q in ["", "_d"] { r.append(Cerere(nume: w + n + q, strat: .obisnuit, copii: copii)) } }
        for n in ["jos_0", "inalt_0", "plin_0", "plin_2"] { doua(n, 12) }
        doua("rampa", 4); doua("platforma", 10)
        for n in speciale[lume.rawValue] { doua(n, 10) }
        if cuGroapa.contains(lume.rawValue) { r.append(Cerere(nume: w + "groapa", strat: .groapa, copii: 12)) }
        for n in ["o_jos_8", "o_inalt_8", "o_plin_8"] { r.append(Cerere(nume: n, strat: .obisnuit, copii: 8)) }
        for n in ["bomba", "sef_jos", "sef_inalt", "sef_plin"] { r.append(Cerere(nume: n, strat: .obisnuit, copii: 6)) }
        r.append(Cerere(nume: "tinta", strat: .drum, copii: 6))
        for n in ["put_magnet", "put_casca", "put_aurDublu", "put_avion", "put_scorDublu", "cheie", "diamant", "bomba_albastra", "punct"] { r.append(Cerere(nume: n, strat: .obisnuit, copii: 2)) }
        for n in ["casca", "parasuta"] { r.append(Cerere(nume: n, strat: .obisnuit, copii: 1)) }
        r.append(Cerere(nume: "scut", strat: .transparent, copii: 1))
        for n in ["aur", "aur2", "portal", "avion", Grafica.are(.praf) ? "scantei" : "particule", "confeti", "ciordila", w + "sef", "p\(personaj)_\(costum)"] { r.append(Cerere(nume: n, strat: .obisnuit, copii: 0)) }
        for n in ["umbre", "linii"] { r.append(Cerere(nume: n, strat: .transparent, copii: 0)) }
        if Grafica.are(.praf) { r.append(Cerere(nume: "praf_vechi", strat: .obisnuit, copii: 0)) }      // numai pentru comparația din test
        if !Grafica.pornite.isDisjoint(with: [.praf, .monede]) { r.append(Cerere(nume: "praf_\(lume.rawValue)", strat: .transparent, copii: 0)) }
        return r
    }
    /// `citeste` întoarce conținutul fișierului `<nume>.zm`.
    public static func catalog(_ cereri: [Cerere], citeste: (String) -> ModelZM?) -> Catalog {
        var c = Catalog()
        for q in cereri { if let m = citeste(q.nume) { c.adauga(q.nume, q.strat, copii: q.copii, m) } }
        return c
    }
}
