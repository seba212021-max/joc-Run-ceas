/// Îmbunătățirile grafice, fiecare cu comutatorul ei. Pe ceas, „Test performanță” le compară pornite și oprite.
public struct Grafica: OptionSet, Sendable, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let pictograme = Grafica(rawValue: 1)
    /// Praf și fum cu margini moi, în locul bucăților albe.
    public static let praf = Grafica(rawValue: 2)
    /// Lumină de margine și contrast mai puternice pe personaj.
    public static let contur = Grafica(rawValue: 4)
    /// Monede mai lucioase și o clipire la colectare.
    public static let monede = Grafica(rawValue: 8)
    public static let toate: Grafica = [.pictograme, .praf, .contur, .monede]
    public static let nume: [(Grafica, String)] = [(.pictograme, "pictograme"), (.praf, "praf"), (.contur, "contur"), (.monede, "monede")]
    /// Ce este pornit acum. Se schimbă numai între două scene, de pe firul principal.
    nonisolated(unsafe) public static var pornite = toate
    /// Din textul „praf,contur” sau „tot”.
    public static func faraCele(_ f: String) { for (g, n) in nume where f == "tot" || f.split(separator: ",").contains(Substring(n)) { pornite.remove(g) } }
    @inline(__always) static func are(_ g: Grafica) -> Bool { pornite.contains(g) }
}
