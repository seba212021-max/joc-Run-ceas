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
    /// Lumina fiecărei lumi, cu umbre mai colorate și soare mai cald. Doar culori, fără cost.
    public static let paleta = Grafica(rawValue: 16)
    /// Ecranul Personaje: podium, fundal simplu și lumină proprie.
    public static let podium = Grafica(rawValue: 32)
    /// Cufărul care se scutură și se deschide.
    public static let cufar = Grafica(rawValue: 64)
    /// Imaginile lumilor în lista de lumi.
    public static let diorame = Grafica(rawValue: 128)
    /// Fiecare personaj are gestul lui când stă.
    public static let gesturi = Grafica(rawValue: 256)
    public static let toate: Grafica = [.pictograme, .praf, .contur, .monede, .paleta, .podium, .cufar, .diorame, .gesturi]
    public static let nume: [(Grafica, String)] = [(.pictograme, "pictograme"), (.praf, "praf"), (.contur, "contur"), (.monede, "monede"),
        (.paleta, "paleta"), (.podium, "podium"), (.cufar, "cufar"), (.diorame, "diorame"), (.gesturi, "gesturi")]
    /// Ce este pornit acum. Se citește pe firul de randare; se schimbă la pornire sau, în test, chiar de pe acel fir.
    nonisolated(unsafe) public static var pornite = toate
    /// Cele care costă ceva în timpul cursei; restul sunt numai în meniuri.
    public static let inCursa: Grafica = [.praf, .contur, .monede, .paleta]
    /// Din textul „praf,contur” sau „tot”.
    public static func faraCele(_ f: String) { for (g, n) in nume where f == "tot" || f.split(separator: ",").contains(Substring(n)) { pornite.remove(g) } }
    @inline(__always) static func are(_ g: Grafica) -> Bool { pornite.contains(g) }
}
