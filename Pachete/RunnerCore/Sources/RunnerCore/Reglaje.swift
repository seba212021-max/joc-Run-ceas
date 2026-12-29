/// Toate valorile de joc care se ajustează stau aici.
public enum Reglaje {
    // Alergarea
    public static let latimeBanda = 2.0
    public static let vitezaInitiala = 9.0
    /// Cursa nu se termină niciodată singură: accelerează repede la început, apoi încet, până la un maxim foarte greu.
    public static let vitezaMedie = 18.0
    public static let timpPanaLaMedie = 150.0
    public static let vitezaMaxima = 28.0
    public static let timpPanaLaMaxim = 900.0       // 15 minute
    public static let timpBanda = 0.14
    public static let timpSaritura = 0.62
    public static let inaltimeSaritura = 1.5
    public static let timpAlunecare = 0.60
    public static let memorareComanda = 0.12
    /// Cât mai poți sări după ce ai călcat peste marginea unei platforme.
    public static let gratieMargine = 0.08
    public static let vitezaCadere = 16.0

    // Simularea
    public static let pas = 1.0 / 120.0
    /// Cât de departe se vede drumul și cât se generează în față.
    public static let distantaVizibila = 70.0
    public static let distantaGenerata = 150.0
    public static let inUrma = 8.0

    // Impacturi
    public static let fereastraDouaAtingeri = 4.0
    public static let incetinire = 0.55
    public static let timpIncetinire = 0.9
    public static let invincibilContinuare = 2.0
    public static let invincibilCasca = 1.4
    public static let curatareContinuare = 3.0       // secunde de drum liber
    public static let costContinuare = [1, 2, 4]     // chei

    // Generatorul: secunde între două rânduri de obstacole
    public static let ritmUsor = 1.45
    public static let ritmGreu = 0.94
    /// Timpul minim garantat pentru a citi un pericol care își schimbă starea.
    public static let avertizare = 0.95
    /// Timpul de reacție pe care îl verifică testele.
    public static let reactieMinima = 0.7

    // Ritmul evenimentelor, în metri
    public static let punctControl = 500.0
    public static let primulHot = 260.0
    public static let intreHoti = 620.0
    public static let lungimeHot = 210.0
    public static let primulSef = 1150.0
    public static let intreSefi = 1500.0
    public static let cicluriSef = 7
    public static let durataBonus = 17.0

    // Power-up-uri: durata la nivelul 1 și la nivelul 10
    public static let durate: [(Double, Double)] = [(6, 15), (10, 25), (8, 18), (5, 10), (10, 10)]
    public static let avertizarePutere = 1.5
    public static let inaltimeZbor = 5.2
    public static let timpParasuta = 1.1

    static let a1 = (vitezaMedie - vitezaInitiala) / timpPanaLaMedie
    static let a2 = (vitezaMaxima - vitezaMedie) / (timpPanaLaMaxim - timpPanaLaMedie)
    static let d1 = (vitezaInitiala + vitezaMedie) / 2 * timpPanaLaMedie
    /// Distanța la care se atinge viteza maximă (circa 19 km).
    public static let distantaMaxim = d1 + (vitezaMedie + vitezaMaxima) / 2 * (timpPanaLaMaxim - timpPanaLaMedie)

    /// Viteza țintă la o distanță dată. Pe fiecare porțiune accelerația este constantă, deci formula e exactă.
    public static func viteza(la d: Double) -> Double {
        if d < d1 { return (vitezaInitiala * vitezaInitiala + 2 * a1 * max(0, d)).squareRoot() }
        return min(vitezaMaxima, (vitezaMedie * vitezaMedie + 2 * a2 * (d - d1)).squareRoot())
    }
    /// Câți metri se parcurg în `t` secunde pornind de la distanța `s`.
    public static func parcurs(de s: Double, in t: Double) -> Double {
        var d = s, rest = t
        while rest > 0 { let h = min(0.25, rest); let v = viteza(la: d); d += viteza(la: d + v * h / 2) * h; rest -= h }
        return d - s
    }

    public static func durata(_ p: Putere, nivel: Int) -> Double {
        let (a, b) = durate[p.rawValue]
        return a + (b - a) * Double(max(1, min(10, nivel)) - 1) / 9
    }
}
