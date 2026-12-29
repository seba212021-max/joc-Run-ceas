import Foundation
import Regie
import RunnerCore
import SceneKit

/// Leagă ceasul ecranului de joc: la fiecare cadru înaintează spectacolul curent și îl dă la desenat.
/// Tot ce atinge simularea se întâmplă pe firul de randare; restul aplicației trimite cereri prin coadă.
final class Motor: NSObject, SCNSceneRendererDelegate, @unchecked Sendable {
    let randare = RandareSceneKit()
    private let lacat = NSLock()
    private var cereri: [@Sendable (Motor) -> Void] = []
    // numai pe firul de randare
    private(set) var spectacol: (any Spectacol)?
    private var ultimul = 0.0
    /// Pornit cât timp se măsoară performanța.
    var colector: Colector?
    /// Se cheamă după fiecare cadru, pe firul de randare.
    var dupaCadru: (@Sendable (Motor, Double) -> Void)?
    var oprit = false
    /// Timpul de lucru al procesorului pentru ultimul cadru, în milisecunde.
    private(set) var msLucru = 0.0

    override init() { super.init(); cereri.reserveCapacity(16) }

    /// Execută ceva pe firul de randare, înaintea cadrului următor.
    func cere(_ f: @escaping @Sendable (Motor) -> Void) { lacat.lock(); cereri.append(f); lacat.unlock() }

    /// Pe firul de randare, din `cere`.
    func arata(_ s: any Spectacol, _ set: RandareSceneKit.Set) {
        spectacol = s
        randare.foloseste(set)
        uitaTimpul()
    }
    var cursaCurenta: Cursa? { (spectacol as? Partida)?.cursa }
    /// După o pauză, timpul dintre cadre nu se socotește.
    func uitaTimpul() { ultimul = 0; colector?.intrerupe() }

    func renderer(_ renderer: any SCNSceneRenderer, updateAtTime timp: TimeInterval) {
        SCNTransaction.begin(); SCNTransaction.animationDuration = 0
        defer { SCNTransaction.commit() }
        lacat.lock()
        let c = cereri; if !cereri.isEmpty { cereri.removeAll(keepingCapacity: true) }
        lacat.unlock()
        for f in c { f(self) }
        guard let s = spectacol else { return }
        let t0 = DispatchTime.now().uptimeNanoseconds
        let dt = ultimul == 0 ? 1.0 / 60 : min(0.1, max(0, timp - ultimul))
        ultimul = timp
        if !oprit { s.pas(dt) }
        randare.aplica(s.cadru)
        msLucru = Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6
        if !oprit, let q = colector { q.cadru(la: timp, ms: msLucru, triunghiuri: (s as? Partida)?.triunghiuri ?? 0, desene: randare.desene) }
        dupaCadru?(self, dt)
    }
}

/// Modelele din aplicație.
enum Fisiere {
    static func model(_ nume: String) -> ModelZM? {
        Bundle.main.url(forResource: nume, withExtension: "zm", subdirectory: "Resurse/Modele").flatMap { try? Data(contentsOf: $0, options: .mappedIfSafe) }.flatMap(ModelZM.init)
    }
}
