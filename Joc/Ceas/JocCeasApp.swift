import Regie
import RunnerCore
import SceneKit
import SwiftUI
import WatchKit

@main
struct JocCeasApp: App {
    @State private var joc = Joc()
    @Environment(\.scenePhase) private var faza
    var body: some Scene {
        WindowGroup { Radacina(joc: joc).environment(\.jocul, joc) }
            .onChange(of: faza) { _, f in if f == .active { joc.inPrimPlan() } else { joc.inFundal() } }
    }
}

/// O singură scenă 3D stă mereu în spate; ecranele se schimbă deasupra ei.
struct Radacina: View {
    let joc: Joc
    @Environment(\.isLuminanceReduced) private var estompat
    var body: some View {
        ZStack {
            VedereScena(motor: joc.motor, aa: joc.antialias).ignoresSafeArea()
            switch joc.ecran {
            case .acasa: Acasa(joc: joc)
            case .meniu: Meniu(joc: joc)
            case .cladiri: Cladiri(joc: joc)
            case .lumi: Lumi(joc: joc)
            case .personaje: Personaje(joc: joc)
            case .puteri: Puteri(joc: joc)
            case .cufere: Cufere(joc: joc)
            case .misiuni: Misiuni(joc: joc)
            case .provocari: Provocari(joc: joc)
            case .insigne: Insigne(joc: joc)
            case .setari: Setari(joc: joc)
            case .test: EcranTest(joc: joc)
            case .cursa: EcranCursa(joc: joc).ignoresSafeArea()
            }
            if joc.ecran == .cursa, let t = joc.test { StareTest(joc: joc, t: t) }
            if let i = joc.insignaNoua { InsignaPrimita(joc: joc, i: i) }
            if joc.incarca { Pornire() }
            if joc.ecran == .cursa, joc.faza == .pregateste { Cul.noapte.ignoresSafeArea().overlay(ProgressView().tint(.white)) }
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear { joc.porneste() }
        .onChange(of: estompat) { _, e in if e { joc.inFundal() } else { joc.inPrimPlan() } }
        .alert("Înlocuiești progresul?", isPresented: Binding(get: { joc.copiePrimita != nil }, set: { if !$0 { joc.copiePrimita = nil } })) {
            Button("Înlocuiește", role: .destructive) { joc.restaureaza() }; Button("Păstrează-l pe cel de aici", role: .cancel) { joc.copiePrimita = nil }
        } message: { Text("iPhone-ul a trimis o copie mai veche a jocului.") }
    }
}
private struct Pornire: View {
    var body: some View {
        VStack(spacing: 10) { Text("ZORI").font(.joc(44, .black)).foregroundStyle(LinearGradient(colors: Cul.portocaliu, startPoint: .top, endPoint: .bottom)); ProgressView().tint(.white).frame(height: 30) }
            .frame(maxWidth: .infinity, maxHeight: .infinity).background(Cul.noapte.ignoresSafeArea())
    }
}

struct VedereScena: WKInterfaceObjectRepresentable {
    let motor: Motor
    /// 0 = fără, 1 = 2x, 2 = 4x.
    let aa: Int
    private var mod: SCNAntialiasingMode { [.none, .multisampling2X, .multisampling4X][aa] }
    func makeWKInterfaceObject(context: Context) -> WKInterfaceSCNScene {
        let v = WKInterfaceSCNScene()
        v.scene = motor.randare.scena
        v.pointOfView = motor.randare.camera
        v.delegate = motor
        v.preferredFramesPerSecond = 60
        v.antialiasingMode = mod
        v.autoenablesDefaultLighting = false
        v.isPlaying = true
        v.loops = true
        if Captura.hudSK { v.overlaySKScene = AfisajSpriteKit(motor, WKInterfaceDevice.current().screenBounds.size) }
        return v
    }
    func updateWKInterfaceObject(_ v: WKInterfaceSCNScene, context: Context) { if v.antialiasingMode != mod { v.antialiasingMode = mod } }
}
