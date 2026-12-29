import Foundation
import RunnerCore

/// Cât mai ține semnătura de 7 zile, citită din profilul pus în aplicație la instalare.
enum Semnatura {
    static let versiune: String = {
        let i = Bundle.main.infoDictionary; return "\(i?["CFBundleShortVersionString"] as? String ?? "?") (\(i?["CFBundleVersion"] as? String ?? "?"))"
    }()
    static let expira: Date? = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision").flatMap { try? Data(contentsOf: $0) }.flatMap(Profil.expirare)
    static var zile: Int? { expira.map { Int(($0.timeIntervalSinceNow / 86_400).rounded(.down)) } }
    static var text: String {
        guard let e = expira, let z = zile else { return "Build fără semnătură (simulator sau test)." }
        let d = e.formatted(.dateTime.day().month(.wide).hour().minute().locale(Locale(identifier: "ro_RO")))
        return z < 0 ? "A expirat. Reinstalează peste, de pe PC." : (z == 0 ? "Expiră azi" : z == 1 ? "Mai ține o zi" : "Mai ține \(z) zile") + " (\(d)). Reinstalează peste ea de pe PC; progresul rămâne."
    }
}
