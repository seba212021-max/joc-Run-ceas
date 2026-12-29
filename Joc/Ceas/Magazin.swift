import Foundation
import Observation
import RunnerCore

/// Progresul jucătorului și salvarea lui. Scrierea pe disc se face în afara firului principal.
@MainActor @Observable
final class Magazin {
    private(set) var p: Progres
    let sursa: Depozit.Sursa
    @ObservationIgnored private let depozit: Depozit
    @ObservationIgnored private let coada = DispatchQueue(label: "salvare", qos: .utility)
    @ObservationIgnored var zar = Zar(UInt64.random(in: 0...UInt64.max))
    /// Se cheamă după fiecare salvare, cu fișierul scris (pentru copia de pe iPhone).
    @ObservationIgnored var dupaSalvare: ((Data) -> Void)?

    init(folder: URL = .applicationSupportDirectory.appending(path: "Zori")) {
        depozit = Depozit(folder: folder)
        (p, sursa) = depozit.incarca()
        p.terminaLucrari(acum: Self.acum)
    }

    static var acum: Double { Date().timeIntervalSince1970 }
    /// Ziua din calendarul local.
    static var zi: Int { Int((acum + Double(TimeZone.current.secondsFromGMT())) / 86_400) }

    @discardableResult
    func schimba<T>(_ f: (inout Progres) -> T) -> T {
        var q = p; let r = f(&q)
        if q != p { p = q; salveaza() }
        return r
    }
    func schimbaCuZar<T>(_ f: (inout Progres, inout Zar) -> T) -> T { var z = zar; defer { zar = z }; return schimba { f(&$0, &z) } }

    func salveaza() {
        guard sursa != .versiuneMaiNoua else { return }       // o salvare dintr-un joc mai nou nu se suprascrie
        let q = p
        coada.async { [depozit, dupaSalvare] in
            try? depozit.scrie(q)
            if let d = try? Salvare.scrie(q) { DispatchQueue.main.async { dupaSalvare?(d) } }
        }
    }
    /// Așteaptă să se termine scrierile începute; se folosește când aplicația trece în fundal.
    func goleste() { coada.sync {} }
    /// Înlocuiește progresul cu o copie primită de pe iPhone.
    func restaureaza(_ d: Data) -> Bool { guard let q = try? Salvare.citeste(d) else { return false }; p = q; salveaza(); return true }

    /// Lucrările terminate între timp; întoarce câte au fost.
    func terminaLucrari() -> Int { schimba { $0.terminaLucrari(acum: Self.acum) } }
}
