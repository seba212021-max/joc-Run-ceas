import AVFoundation
import Foundation

/// Sunetele se încarcă o dată, la pornire, și se cântă de pe un fir separat, ca să nu țină în loc jocul.
final class Sunet: @unchecked Sendable {
    private let coada = DispatchQueue(label: "sunet", qos: .userInitiated)
    // numai pe `coada`
    private var efecte: [String: [AVAudioPlayer]] = [:], urmatorul: [String: Int] = [:]
    private var piesa: AVAudioPlayer?, numePiesa: String?
    private var efectePornite = true, muzicaPornita = true, pauza = false
    private var ultimulAur = 0.0, treapta = 0

    private static func fisier(_ n: String) -> URL? { Bundle.main.url(forResource: n, withExtension: "caf", subdirectory: "Resurse/Sunete") }

    func pregateste() {
        coada.async { [self] in
            try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try? AVAudioSession.sharedInstance().setActive(true)
            let toate = Bundle.main.urls(forResourcesWithExtension: "caf", subdirectory: "Resurse/Sunete") ?? []
            for u in toate where u.lastPathComponent.hasPrefix("s_") {
                let n = String(u.deletingPathExtension().lastPathComponent.dropFirst(2)), copii = n.hasPrefix("aur") || n == "banda" ? 2 : 1
                efecte[n] = (0..<copii).compactMap { _ in let p = try? AVAudioPlayer(contentsOf: u); p?.prepareToPlay(); return p }
            }
        }
    }
    func seteaza(efecte e: Bool, muzica m: Bool) {
        coada.async { [self] in
            efectePornite = e; muzicaPornita = m
            if m { if !pauza { piesa?.play() } } else { piesa?.pause() }
        }
    }
    func canta(_ n: String, _ volum: Float = 0.8) {
        coada.async { [self] in
            guard efectePornite, let l = efecte[n], !l.isEmpty else { return }
            let i = urmatorul[n, default: 0] % l.count; urmatorul[n] = i + 1
            let p = l[i]; p.volume = volum; p.currentTime = 0; p.play()
        }
    }
    /// Monedele luate una după alta urcă pe o scară de cinci note.
    func aur() {
        let t = ProcessInfo.processInfo.systemUptime
        treapta = t - ultimulAur < 0.45 ? min(4, treapta + 1) : 0; ultimulAur = t
        canta("aur\(treapta)", 0.45)
    }
    func muzica(_ n: String?, volum: Float = 0.5) {
        coada.async { [self] in
            guard n != numePiesa else { piesa?.setVolume(volum, fadeDuration: 0.3); return }
            numePiesa = n; let veche = piesa; veche?.setVolume(0, fadeDuration: 0.25)
            coada.asyncAfter(deadline: .now() + 0.3) { veche?.stop() }
            piesa = n.flatMap { Self.fisier("m_" + $0) }.flatMap { try? AVAudioPlayer(contentsOf: $0) }
            piesa?.numberOfLoops = -1; piesa?.volume = volum
            if muzicaPornita, !pauza { piesa?.play() }
        }
    }
    func opreste(_ o: Bool) { coada.async { [self] in pauza = o; if o { piesa?.pause() } else if muzicaPornita { piesa?.play() } } }
}
