import ProbaKit
import SceneKit
import SwiftUI
import WatchKit

@main
struct ProbaCeasApp: App {
    var body: some Scene { WindowGroup { EcranProba() } }
}

struct EcranProba: View {
    @StateObject private var proba = Proba()

    var body: some View {
        ZStack(alignment: .bottom) {
            SceneView(scene: proba.scena, pointOfView: proba.camera, options: [.rendersContinuously],
                      preferredFramesPerSecond: 60, antialiasingMode: .multisampling2X, delegate: proba)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                Text(proba.linia1).font(.system(size: 17, weight: .bold, design: .rounded)).monospacedDigit()
                Text(proba.linia2).font(.system(size: 12, design: .rounded))
            }
            .foregroundStyle(.white)
            .padding(.bottom, 18)
        }
        .ignoresSafeArea()
    }
}

/// Scena de probă: un cub rotit și o fâșie de drum, ambele deformate prin shader modifiers.
final class Proba: NSObject, ObservableObject, SCNSceneRendererDelegate {
    @Published var linia1 = "pornesc…"
    @Published var linia2 = ""
    let scena = SCNScene()
    let camera = SCNNode()
    private var contor = ContorCadre()          // folosit numai pe firul de randare
    private let marime: String

    override init() {
        let d = WKInterfaceDevice.current()
        marime = "\(Int(d.screenBounds.width * d.screenScale))x\(Int(d.screenBounds.height * d.screenScale)) px"
        super.init()

        scena.background.contents = UIColor(red: 0.16, green: 0.42, blue: 0.78, alpha: 1)

        camera.camera = SCNCamera()
        camera.position = SCNVector3(0, 1.6, 4.2)
        camera.eulerAngles.x = -0.22
        scena.rootNode.addChildNode(camera)

        // curbarea lumii: totul coboară cu pătratul distanței față de cameră
        let curbare = """
        float4 v = scn_node.modelViewTransform * _geometry.position;
        v.y -= 0.02 * v.z * v.z;
        _geometry.position = scn_node.inverseModelViewTransform * v;
        """
        // dungi în culoare, calculate pentru fiecare pixel
        let dungi = """
        float d = step(0.5, fract(_surface.diffuseTexcoord.y * 6.0));
        _surface.diffuse.rgb = mix(float3(1.0, 0.55, 0.10), float3(1.0, 0.85, 0.25), d);
        """
        // lumină simplă, scrisă în shader, ca să nu fie nevoie de lumini în scenă
        let lumina = "_output.color.rgb *= 0.55 + 0.45 * saturate(dot(_surface.normal, normalize(float3(0.4, 0.8, 0.5))));"

        let cub = SCNBox(width: 1.3, height: 1.3, length: 1.3, chamferRadius: 0.12)
        cub.firstMaterial!.lightingModel = .constant
        cub.firstMaterial!.shaderModifiers = [.geometry: curbare, .surface: dungi, .fragment: lumina]
        let nodCub = SCNNode(geometry: cub)
        nodCub.position.y = 0.95
        nodCub.runAction(.repeatForever(.rotateBy(x: 0.7, y: 2, z: 0, duration: 2)))
        scena.rootNode.addChildNode(nodCub)

        let drum = SCNPlane(width: 3, height: 40)
        drum.heightSegmentCount = 60
        drum.firstMaterial!.lightingModel = .constant
        drum.firstMaterial!.shaderModifiers = [.geometry: curbare, .surface: """
        float d = step(0.5, fract(_surface.diffuseTexcoord.y * 20.0));
        _surface.diffuse.rgb = mix(float3(0.20, 0.55, 0.30), float3(0.27, 0.66, 0.36), d);
        """]
        let nodDrum = SCNNode(geometry: drum)
        nodDrum.eulerAngles.x = -.pi / 2
        nodDrum.position.z = -14
        scena.rootNode.addChildNode(nodDrum)
    }

    func renderer(_ renderer: any SCNSceneRenderer, updateAtTime time: TimeInterval) {
        guard contor.cadru(la: time) else { return }
        let c = contor
        DispatchQueue.main.async { [self] in
            linia1 = "\(Int(c.fps.rounded())) fps"
            linia2 = "\(c.total) cadre · \(marime)"
            // CI-ul citește fișierul acesta ca să dovedească faptul că scena chiar se randează
            let text = "{\"fps\":\(c.fps),\"cadre\":\(c.total),\"cel_mai_lung_ms\":\(c.celMaiLungMs),\"ecran\":\"\(marime)\"}\n"
            try? text.write(to: URL.documentsDirectory.appending(path: "proba.json"), atomically: true, encoding: .utf8)
        }
    }
}
