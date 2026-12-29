import Foundation
import WatchConnectivity

/// Trimite pe iPhone copia progresului și rapoartele; primește înapoi o copie, dacă o ceri de pe telefon.
final class Legatura: NSObject, WCSessionDelegate, @unchecked Sendable {
    /// Se cheamă pe firul principal cu progresul trimis de pe iPhone.
    var primit: ((Data) -> Void)?
    private var deTrimis: Data?
    private let coada = DispatchQueue(label: "legatura", qos: .utility)

    func porneste() { guard WCSession.isSupported() else { return }; WCSession.default.delegate = self; WCSession.default.activate() }
    func copie(_ d: Data) { coada.async { [self] in deTrimis = d; trimite() } }
    func raport(_ d: Data) { coada.async { guard WCSession.isSupported() else { return }; WCSession.default.transferUserInfo(["raport": d]) } }
    private func trimite() {
        guard WCSession.isSupported(), WCSession.default.activationState == .activated, let d = deTrimis else { return }
        // contextul ține numai ultima versiune, deci nu se adună cozi de trimis
        if (try? WCSession.default.updateApplicationContext(["progres": d, "data": Date().timeIntervalSince1970])) != nil { deTrimis = nil }
    }
    func session(_ s: WCSession, activationDidCompleteWith: WCSessionActivationState, error: Error?) { coada.async { self.trimite() } }
    func session(_ s: WCSession, didReceiveUserInfo u: [String: Any]) { if let d = u["restaureaza"] as? Data { DispatchQueue.main.async { self.primit?(d) } } }
}
