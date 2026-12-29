/// Statistici despre timpul de cadru, fără alocări în timpul măsurătorii: o histogramă cu pas de 0,1 ms până la 200 ms.
public struct Masuratoare: Sendable {
    private var histograma = [Int32](repeating: 0, count: 2001)
    private var ultimul = 0.0
    public private(set) var cadre = 0
    public private(set) var durata = 0.0
    public private(set) var celMaiLungMs = 0.0
    public private(set) var peste20 = 0, peste50 = 0
    /// Cadre care ar fi trebuit să apară la 60 fps și au lipsit.
    public private(set) var pierdute = 0

    public init() {}
    /// După o pauză, timpul dintre cadre nu se mai socotește.
    public mutating func intrerupe() { ultimul = 0 }
    public mutating func cadru(la timp: Double) {
        defer { ultimul = timp }
        guard ultimul > 0, timp > ultimul else { return }
        let ms = (timp - ultimul) * 1000
        cadre += 1; durata += ms / 1000; celMaiLungMs = max(celMaiLungMs, ms)
        if ms > 20 { peste20 += 1 }; if ms > 50 { peste50 += 1 }
        pierdute += max(0, Int((ms / (1000.0 / 60)).rounded()) - 1)
        histograma[min(2000, Int(ms * 10))] += 1
    }
    public var fps: Double { durata > 0 ? Double(cadre) / durata : 0 }
    /// Timpul de cadru, în ms, sub care se află fracția `p` din cadre.
    public func percentila(_ p: Double) -> Double {
        let tinta = Int((Double(cadre) * p).rounded(.up)); var s = 0
        for i in histograma.indices { s += Int(histograma[i]); if s >= tinta, s > 0 { return Double(i) / 10 + 0.05 } }
        return 0
    }
    /// „1% low”: media de cadre pe secundă a celor mai lente 1% din cadre.
    public var unuLaSutaJos: Double {
        var rest = max(1, cadre / 100), ms = 0.0; let n = rest
        for i in histograma.indices.reversed() where rest > 0 { let k = min(rest, Int(histograma[i])); ms += Double(k) * (Double(i) / 10 + 0.05); rest -= k }
        return ms > 0 ? 1000 * Double(n) / ms : 0
    }
}
