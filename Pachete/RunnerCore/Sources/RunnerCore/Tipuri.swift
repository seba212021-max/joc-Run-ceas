/// Generator determinist (SplitMix64).
public struct Zar: Sendable {
    public var stare: UInt64
    public init(_ samanta: UInt64) { stare = samanta }
    public mutating func urmator() -> UInt64 {
        stare &+= 0x9E37_79B9_7F4A_7C15
        var z = stare
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    /// 0..<1
    public mutating func real() -> Double { Double(urmator() >> 11) * 0x1p-53 }
    public mutating func real(_ a: Double, _ b: Double) -> Double { a + (b - a) * real() }
    /// 0..<n
    public mutating func intreg(_ n: Int) -> Int { Int(urmator() % UInt64(n)) }
    public mutating func sansa(_ p: Double) -> Bool { real() < p }
}

public enum Lume: Int, CaseIterable, Codable, Sendable {
    case cartier, neon, insula, padure, canion, arctica, vulcan, templu, nori, statie

    public var nume: String {
        ["Cartierul", "Orașul neon", "Insula", "Pădurea", "Canionul", "Arctica", "Vulcanul", "Templul din junglă", "Orașul din nori", "Stația spațială"][rawValue]
    }
    public var cladire: String {
        ["Casa cu atelier", "Sala de jocuri", "Farul", "Casa din copac", "Gara veche", "Cabana cu observator", "Forja", "Templul restaurat", "Moara zburătoare", "Cupola orbitală"][rawValue]
    }
    public var sef: String {
        ["Dirijabilul", "Tramvaiul-robot", "Submarinul", "Ferăstrăul", "Locomotiva", "Plugul de zăpadă", "Forja mobilă", "Idolul de piatră", "Elicopterul", "Racheta"][rawValue]
    }
    /// Gravitația mică lungește săritura.
    public var timpSaritura: Double { self == .statie ? 0.88 : Reglaje.timpSaritura }
    public var inaltimeSaritura: Double { self == .statie ? 1.95 : Reglaje.inaltimeSaritura }
    public var gravitatie: Double { 8 * inaltimeSaritura / (timpSaritura * timpSaritura) }
    public var vitezaSaritura: Double { 4 * inaltimeSaritura / timpSaritura }
    /// Rândurile nu vin niciodată mai des decât durează o săritură.
    public var ritmMinim: Double { max(Reglaje.ritmGreu, timpSaritura + 0.16) }
}

public enum Comanda: UInt8, CaseIterable, Sendable { case stanga, dreapta, sus, jos }

public enum Putere: Int, CaseIterable, Codable, Sendable {
    case magnet, casca, aurDublu, avion, scorDublu
    public var nume: String { ["Magnet", "Cască", "Aur dublu", "Avion", "Scor dublu"][rawValue] }
}

/// Regula vizuală este aceeași în toate lumile: galben = sari, albastru = aluneci, roșu = schimbi banda.
public enum Fel: UInt8, Sendable, CaseIterable {
    case jos            // sari
    case inalt          // aluneci
    case plin           // schimbi banda
    case groapa         // lipsește drumul: sari sau schimbi banda
    case platforma      // cu rampă: alergi pe ea
    case trambulina     // te aruncă sus
    case gheata         // zonă: schimbarea benzii durează mai mult
    case vant           // zonă: te împinge o bandă
    public var solid: Bool { rawValue <= Fel.platforma.rawValue }
}

/// Mișcările depind de distanța jucătorului, nu de ceas. Locul întâlnirii este mereu `z`, deci traseul se poate verifica exact.
public enum Miscare: UInt8, Sendable {
    case fix
    case vine           // vine din față
    case traverseaza    // intră din lateral
    case cade           // cade de sus
    case dispare        // podeaua se surpă
    case ritm           // clipește, apoi rămâne pornit
}

public struct Obstacol: Sendable {
    public var id: Int32 = 0
    public var fel: Fel
    public var miscare: Miscare = .fix
    public var banda: Int8
    /// Începutul zonei de contact, în metri parcurși de jucător.
    public var z: Double
    public var lungime: Double
    /// Lungimea rampei din fața unei platforme (0 = fără rampă).
    public var rampa = 0.0
    /// Viteza față de cea a jucătorului, pentru cele care vin din față.
    public var raport = 0.0
    /// Distanța de la care pericolul nu își mai schimbă starea.
    public var avertizare = 0.0
    /// -1 sau 1: din ce parte vine ori în ce parte împinge vântul.
    public var directie: Int8 = 0
    /// Varianta de model.
    public var model: UInt8 = 0

    public init(_ fel: Fel, banda: Int, z: Double, lungime: Double) {
        self.fel = fel; self.banda = Int8(banda); self.z = z; self.lungime = lungime
    }
    public static let inaltimePlatforma = 1.7

    /// Sfârșitul contactului, tot în metri parcurși de jucător.
    @inlinable public var sfarsit: Double { z + lungime / (1 + raport) }
    @inlinable public var x: Double { Double(banda - 1) * 2 }

    /// Unde se desenează când jucătorul este la distanța `s`: poziție și 0…1 pentru starea animației.
    public func poza(s: Double) -> (x: Double, y: Double, z: Double, stare: Double) {
        let d = z - s
        switch miscare {
        case .fix: return (x, 0, z, 1)
        case .vine:
            let pornire = min(d, avertizare)
            return (x, 0, z + raport * pornire, d < avertizare ? 1 : 0)
        case .traverseaza:
            let f = min(1, max(0, (d - avertizare) / max(8, avertizare)))
            return (x + Double(directie) * 6 * f, 0, z, 1 - f)
        case .cade:
            let f = min(1, max(0, (d - avertizare * 0.55) / (avertizare * 0.45)))
            return (x, 11 * f, z, 1 - f)
        case .dispare:
            return (x, 0, z, min(1, max(0, (avertizare * 1.5 - d) / (avertizare * 0.5))))
        case .ritm:
            if d < avertizare { return (x, 0, z, 1) }
            let faza = ((d - avertizare) / 9).truncatingRemainder(dividingBy: 1)
            return (x, 0, z, faza < 0.5 ? 0 : 1)
        }
    }
}

public struct Moneda: Sendable {
    public var z: Double
    public var x: Double
    public var y: Double
    /// Atrasă de magnet.
    public var atrasa = false
    public init(z: Double, x: Double, y: Double) { self.z = z; self.x = x; self.y = y }
}

public enum FelObiect: UInt8, Sendable {
    case magnet, casca, aurDublu, avion, scorDublu, cheie, diamant, portal, bombaAlbastra
    public var putere: Putere? { Putere(rawValue: Int(rawValue)) }
}

public struct Obiect: Sendable {
    public var id: Int32 = 0
    public var fel: FelObiect
    public var banda: Int8
    public var z: Double
    public var y: Double
    public init(_ fel: FelObiect, banda: Int, z: Double, y: Double = 0.9) { self.fel = fel; self.banda = Int8(banda); self.z = z; self.y = y }
    public var x: Double { Double(banda - 1) * 2 }
}

/// Ce s-a întâmplat la pasul curent; desenul, sunetul și vibrațiile pornesc de aici.
public enum Eveniment: Sendable, Equatable {
    case moneda(x: Double, y: Double), banda, saritura, alunecare, aterizare, trambulina, vant
    case atingere, impact, cascaSparta, continuare
    case putere(Putere), putereSeTermina(Putere), putereGata(Putere)
    case cheie, diamant
    case punctControl(Int)
    case hotApare, hotArunca, hotLovit(aur: Int, cheie: Bool, cufar: Bool), hotScapa
    case sefApare, sefArunca, bombaLovita, sefLovit(ramase: Int), sefInvins(aur: Int, diamante: Int), sefPleaca
    case bonusIntrare, bonusIesire
    case decolare, parasuta
}
