/// Numără cadrele și ține statistici simple, fără alocări la fiecare cadru.
public struct ContorCadre {
    private var ultimul: Double?
    private var inceputFereastra: Double?
    private var cadreFereastra = 0

    public private(set) var total = 0
    /// Cadre pe secundă în ultima fereastră încheiată.
    public private(set) var fps = 0.0
    /// Cel mai lung cadru de la pornire, în milisecunde.
    public private(set) var celMaiLungMs = 0.0
    public let fereastra: Double

    public init(fereastra: Double = 1) { self.fereastra = fereastra }

    /// Întoarce `true` când s-a încheiat o fereastră și `fps` are o valoare nouă.
    @discardableResult
    public mutating func cadru(la timp: Double) -> Bool {
        total += 1
        if let u = ultimul { celMaiLungMs = max(celMaiLungMs, (timp - u) * 1000) }
        ultimul = timp
        guard let start = inceputFereastra else { inceputFereastra = timp; return false }
        cadreFereastra += 1
        guard timp - start >= fereastra else { return false }
        fps = Double(cadreFereastra) / (timp - start)
        cadreFereastra = 0
        inceputFereastra = timp
        return true
    }
}
