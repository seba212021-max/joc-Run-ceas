import Foundation
import Regie
import RunnerCore
import SceneKit

/// Leagă ceasul ecranului de joc: la fiecare cadru înaintează spectacolul curent și îl dă la desenat.
/// Tot ce atinge simularea se întâmplă pe firul de randare; restul aplicației trimite cereri prin coadă.
final class Motor: NSObject, SCNSceneRendererDelegate {
    let randare = RandareSceneKit()
    private let lacat = NSLock()
    private var cereri: [(Motor) -> Void] = []
    // numai pe firul de randare
    private(set) var spectacol: (any Spectacol)?
    private var ultimul = 0.0
    var masuratoare: Masuratoare?
    /// Se cheamă după fiecare cadru, pe firul de randare.
    var dupaCadru: ((Motor, Double) -> Void)?
    var oprit = false
    /// Timpul de lucru al procesorului pentru ultimul cadru, în milisecunde.
    private(set) var msLucru = 0.0

    override init() { super.init(); cereri.reserveCapacity(16) }

    /// Execută ceva pe firul de randare, înaintea cadrului următor.
    func cere(_ f: @escaping (Motor) -> Void) { lacat.lock(); cereri.append(f); lacat.unlock() }

    func arata(_ s: any Spectacol) {
        spectacol = s
        randare.incarca(s.catalog)
        randare.aplica(s.cadru)
        ultimul = 0; masuratoare?.intrerupe()
    }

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
        masuratoare?.cadru(la: timp)
        if !oprit { s.pas(dt) }
        randare.aplica(s.cadru)
        msLucru = Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6
        dupaCadru?(self, dt)
    }
}

/// Modelele din aplicație.
enum Fisiere {
    static func model(_ nume: String) -> ModelZM? {
        Bundle.main.url(forResource: nume, withExtension: "zm", subdirectory: "Resurse/Modele").flatMap { try? Data(contentsOf: $0, options: .mappedIfSafe) }.flatMap(ModelZM.init)
    }
}
