import Regie
import RunnerCore
import SceneKit
import SwiftUI
import WatchKit

@main
struct JocCeasApp: App {
    var body: some Scene { WindowGroup { Prototip() } }
}

struct VedereScena: WKInterfaceObjectRepresentable {
    let motor: Motor
    var aa: SCNAntialiasingMode
    func makeWKInterfaceObject(context: Context) -> WKInterfaceSCNScene {
        let v = WKInterfaceSCNScene()
        v.scene = motor.randare.scena
        v.pointOfView = motor.randare.camera
        v.delegate = motor
        v.preferredFramesPerSecond = 60
        v.antialiasingMode = aa
        v.autoenablesDefaultLighting = false
        v.isPlaying = true
        v.loops = true
        return v
    }
    func updateWKInterfaceObject(_ v: WKInterfaceSCNScene, context: Context) { if v.antialiasingMode != aa { v.antialiasingMode = aa } }
}

struct Prototip: View {
    @State private var motor = Motor()
    @State private var text = ""
    var body: some View {
        ZStack(alignment: .bottom) {
            VedereScena(motor: motor, aa: [.none, .multisampling2X, .multisampling4X][UserDefaults.standard.integer(forKey: "aa")]).ignoresSafeArea()
            Text(text).font(.system(size: 12, design: .rounded)).foregroundStyle(.white).padding(.bottom, 4)
        }
        .ignoresSafeArea()
        .onAppear {
            let d = UserDefaults.standard, l = Lume(rawValue: d.integer(forKey: "lume"))!, p = d.integer(forKey: "personaj")
            motor.cere { m in
                let k = Resurse.catalog(Resurse.cursa(lume: l, personaj: p, costum: 0), citeste: Fisiere.model)
                var pr = Pregatire(samanta: 5, lume: l); if d.bool(forKey: "test") { pr.mod = .test }
                let s = Partida(Cursa(pr), catalog: k, personaj: p, costum: 0); s.bot = .perfect(1)
                m.arata(s); m.masuratoare = Masuratoare()
                var n = 0
                m.dupaCadru = { m, _ in
                    n += 1; guard n % 60 == 0, let q = m.masuratoare, let s = m.spectacol as? Partida else { return }
                    let t = String(format: "%.0f fps · %.2f ms · %dk · %d", q.fps, m.msLucru, s.triunghiuri / 1000, m.randare.desene)
                    var u = rusage(); getrusage(RUSAGE_SELF, &u)
                    let cpu = Double(u.ru_utime.tv_sec + u.ru_stime.tv_sec) + Double(u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1e6
                    let j = String(format: "{\"fps\":%.1f,\"cadre\":%d,\"p99\":%.1f,\"cpu_total_s\":%.2f,\"ms_lucru\":%.3f,\"triunghiuri\":%d,\"desene\":%d,\"ecran\":\"%.0fx%.0f px\"}", q.fps, n, q.percentila(0.99), cpu, m.msLucru, s.triunghiuri, m.randare.desene, WKInterfaceDevice.current().screenBounds.width * 2, WKInterfaceDevice.current().screenBounds.height * 2)
                    try? j.write(to: URL.documentsDirectory.appending(path: "proba.json"), atomically: true, encoding: .utf8)
                    DispatchQueue.main.async { text = t }
                }
            }
        }
    }
}
