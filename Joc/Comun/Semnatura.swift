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
        guard let e = expira, let z = zile else { return "Unsigned build (simulator or test)." }
        let d = e.formatted(.dateTime.day().month(.wide).hour().minute().locale(Locale(identifier: "en_GB")))
        return z < 0 ? "Expired. Reinstall over it from your PC." : (z == 0 ? "Expires today" : z == 1 ? "1 day left" : "\(z) days left") + " (\(d)). Reinstall over it from your PC; your progress stays."
    }
}
