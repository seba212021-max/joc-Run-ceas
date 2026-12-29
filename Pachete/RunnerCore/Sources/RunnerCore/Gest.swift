/// Transformă mișcarea degetului în comenzi. Comanda pleacă imediat ce degetul trece pragul, nu când se ridică,
/// iar o singură atingere poate da mai multe comenzi la rând.
public struct Gest: Sendable {
    /// În puncte de ecran.
    public static let prag = 11.0
    /// Cât mai trebuie mers în aceeași direcție pentru încă o comandă la fel, fără ridicarea degetului.
    public static let pragRepetat = 40.0

    /// Punctul de la care se măsoară. Cât timp degetul merge înainte, punctul îl urmează, deci o întoarcere se simte imediat.
    private var x = 0.0, y = 0.0
    private var parcurs = 0.0
    private var ultima: Comanda?
    private var apasat = false

    public init() {}

    public mutating func incepe(x: Double, y: Double) { self.x = x; self.y = y; ultima = nil; parcurs = 0; apasat = true }
    public mutating func termina() { apasat = false; ultima = nil }

    public mutating func misca(x nx: Double, y ny: Double) -> Comanda? {
        guard apasat else { incepe(x: nx, y: ny); return nil }
        if let u = ultima {
            let orizontal = u == .stanga || u == .dreapta, semn = u == .dreapta || u == .jos ? 1.0 : -1.0
            let inainte = (orizontal ? nx - x : ny - y) * semn
            if inainte > 0 {
                parcurs += inainte
                // o tragere puțin strâmbă rămâne o singură comandă
                let lateral = orizontal ? ny - y : nx - x, iertat = min(abs(lateral), inainte * 0.4) * (lateral < 0 ? -1 : 1)
                if orizontal { x = nx; y += iertat } else { y = ny; x += iertat }
                if parcurs >= Self.pragRepetat { parcurs = 0; x = nx; y = ny; return u }
            }
        }
        let dx = nx - x, dy = ny - y
        guard max(abs(dx), abs(dy)) >= Self.prag else { return nil }
        let c: Comanda = abs(dx) > abs(dy) ? (dx > 0 ? .dreapta : .stanga) : (dy > 0 ? .jos : .sus)
        x = nx; y = ny; ultima = c; parcurs = 0
        return c
    }
}

/// Coroana digitală ca volan: o comandă la fiecare pas clar.
public struct Volan: Sendable {
    public static let pas = 0.55
    private var baza: Double?
    public init() {}
    public mutating func roteste(la v: Double) -> Comanda? {
        guard let b = baza else { baza = v; return nil }
        guard abs(v - b) >= Self.pas else { return nil }
        baza = v
        return v > b ? .dreapta : .stanga
    }
    public mutating func uita() { baza = nil }
}
