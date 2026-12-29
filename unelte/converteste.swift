// Verifică drumul Blender -> USD -> SceneKit: încarcă modelul, caută culorile pe vârfuri și îl salvează ca .scn.
// Utilizare: swift unelte/converteste.swift intrare.usdc iesire.scn
import Foundation
import SceneKit

let intrare = URL(fileURLWithPath: CommandLine.arguments[1]), iesire = URL(fileURLWithPath: CommandLine.arguments[2])
let scena = try SCNScene(url: intrare)
guard scena.write(to: iesire, options: nil, delegate: nil, progressHandler: nil) else { fatalError("nu am putut scrie .scn") }
var gasite = 0
try SCNScene(url: iesire).rootNode.enumerateHierarchy { nod, _ in
    guard let g = nod.geometry else { return }
    gasite += 1
    let triunghiuri = g.elements.reduce(0) { $0 + $1.primitiveCount }
    let culori = !g.sources(for: .color).isEmpty
    print("\(nod.name ?? "?"): \(triunghiuri) triunghiuri, culori pe vârfuri: \(culori)")
    if !culori { exit(2) }
}
exit(gasite == 2 ? 0 : 1)
