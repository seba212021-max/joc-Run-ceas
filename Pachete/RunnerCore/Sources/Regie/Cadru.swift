import RunnerCore

/// Cum se desenează un model.
public enum Strat: UInt8, Sendable {
    case cer            // în spate, fără ceață
    case drum           // înaintea gropilor
    case groapa         // peste drum, fără test de adâncime
    case obisnuit
    case transparent
}

/// Lumina, ceața și curbura lumii.
public struct Atmosfera: Sendable {
    public var ceata: V3, sus: V3, jos: V3, soare: V3
    public var directieSoare = V3(0.45, 0.72, 0.53)
    public var ceataDeLa: Float = 42, ceataPanaLa: Float = 104
    /// Coeficienți pentru deplasarea laterală și în jos: x += cx·d², y += cy·d².
    public var curba = SIMD2<Float>(0, -0.0009)
    public var contur: Float = 0.35
    /// Lumina de margine a personajelor, contrastul lor și luciul în plus al monedelor.
    public var conturPersonaj: Float = 0.7, contrast: Float = 0, luciu: Float = 0
}

/// Un model desenat o singură dată (un draw call).
public struct Instanta: Sendable {
    public var model: Int
    public var loc: Loc
}

/// Mai multe piese mobile dintr-un singur model, desenate cu un singur draw call.
public struct Grup: Sendable {
    public var model: Int
    public var oase: ContiguousArray<Loc>
    public var vizibil = true
}

/// Tot ce are de desenat motorul grafic la un cadru. Memoria se rezervă o singură dată.
public final class Cadru {
    public internal(set) var instante = ContiguousArray<Instanta>()
    public internal(set) var grupuri = ContiguousArray<Grup>()
    public var ochi = V3(0, 3.6, 5.4), tinta = V3(0, 1, -7), ruliu: Float = 0, unghi: Float = 60
    public var atmosfera = Atmosfera(ceata: .one, sus: .one, jos: .one, soare: .one)
    /// 0…1: ecranul se albește la trecerea prin portal.
    public var fulger: Float = 0

    public init() { instante.reserveCapacity(96); grupuri.reserveCapacity(12) }
    func pune(_ m: Int, _ l: Loc) { if m >= 0 { instante.append(Instanta(model: m, loc: l)) } }
}

/// Ce modele sunt încărcate și cum se desenează. Indicii din `Instanta.model` și `Grup.model` sunt cei de aici.
public struct Catalog: Sendable {
    public struct Intrare: Sendable {
        public let nume: String, strat: Strat
        /// Câte copii pot fi pe ecran în același timp (câte noduri se pregătesc).
        public let copii: Int
        public let model: ModelZM
        /// Personajele au lumina lor de margine.
        public var personaj: Bool { copii == 0 && nume.first == "p" && nume.dropFirst().first?.isNumber == true }
    }
    public private(set) var intrari: [Intrare] = []
    private var dupaNume: [String: Int] = [:]
    public init() {}
    public mutating func adauga(_ nume: String, _ strat: Strat, copii: Int, _ m: ModelZM) { dupaNume[nume] = intrari.count; intrari.append(.init(nume: nume, strat: strat, copii: copii, model: m)) }
    /// -1 dacă modelul nu există.
    public subscript(_ n: String) -> Int { dupaNume[n] ?? -1 }
}

/// Partea care desenează. Jocul nu știe ce motor grafic este în spate.
public protocol GameRenderer: AnyObject {
    func incarca(_ c: Catalog)
    func aplica(_ c: Cadru)
}

/// Ceva ce se desfășoară pe ecran: o cursă sau o scenă din meniu.
public protocol Spectacol: AnyObject {
    var catalog: Catalog { get }
    var cadru: Cadru { get }
    func pas(_ dt: Double)
}
