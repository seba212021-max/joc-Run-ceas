import RunnerCore
import SceneKit
import SpriteKit

/// Varianta SpriteKit a afișajului din cursă, doar pentru comparația de cost cu cea SwiftUI (`-captura 1 -hud sk`).
final class AfisajSpriteKit: SKScene {
    private weak var motor: Motor?
    private let scor = SKLabelNode(fontNamed: "Helvetica-Bold"), aur = SKLabelNode(fontNamed: "Helvetica-Bold"), inele = (0..<5).map { _ in SKShapeNode(circleOfRadius: 13) }
    private var ultimulScor = -1, ultimulAur = -1
    init(_ m: Motor, _ s: CGSize) {
        motor = m; super.init(size: s); backgroundColor = .clear
        scor.fontSize = 18; scor.position = CGPoint(x: s.width / 2, y: s.height - 26); addChild(scor)
        aur.fontSize = 14; aur.fontColor = .yellow; aur.position = CGPoint(x: s.width / 2, y: s.height - 44); addChild(aur)
        for (i, n) in inele.enumerated() { n.position = CGPoint(x: 28, y: s.height - 68 - CGFloat(i) * 34); n.lineWidth = 3; n.fillColor = .black.withAlphaComponent(0.45); n.isHidden = true; addChild(n) }
    }
    required init?(coder: NSCoder) { nil }
    override func update(_ t: TimeInterval) {
        guard let c = motor?.cursaCurenta else { return }
        let s = Int(c.scor), a = Int(c.aur)
        if s != ultimulScor { ultimulScor = s; scor.text = "\(s)" }
        if a != ultimulAur { ultimulAur = a; aur.text = "\(a)" }
        for i in 0..<5 { inele[i].isHidden = c.puteri[i] <= 0; inele[i].alpha = c.puteri[i] < 1.5 ? 0.5 : 1 }
    }
}
