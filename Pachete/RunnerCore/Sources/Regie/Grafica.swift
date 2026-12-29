/// Îmbunătățirile grafice, fiecare cu comutatorul ei. Pe ceas, „Test performanță” le compară pornite și oprite.
public struct Grafica: OptionSet, Sendable, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let pictograme = Grafica(rawValue: 1)
    public static let toate: Grafica = [.pictograme]
    public static let nume: [(Grafica, String)] = [(.pictograme, "pictograme")]
    /// Ce este pornit acum. Se schimbă numai între două scene, de pe firul principal.
    nonisolated(unsafe) public static var pornite = toate
    @inline(__always) static func are(_ g: Grafica) -> Bool { pornite.contains(g) }
}
