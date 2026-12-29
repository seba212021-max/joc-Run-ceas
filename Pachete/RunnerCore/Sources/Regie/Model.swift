import Foundation

/// Un model citit din formatul `.zm` (vezi `unelte/modele/trusa.py`).
public struct ModelZM: Sendable {
    public let varfuri: Int, triunghiuri: Int
    /// Locul fiecărui os în repaus.
    public let oase: [V3]
    public let minim: V3, maxim: V3
    public let date: Data
    let inceputVarfuri: Int, inceputIndici: Int, inceputOase: Int

    public init?(_ d: Data) {
        let d = Data(d)
        guard d.count > 40, d.prefix(4) == Data("ZM03".utf8) else { return nil }
        func u(_ o: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
        func v(_ o: Int) -> V3 { d.withUnsafeBytes { b in V3((0..<3).map { b.loadUnaligned(fromByteOffset: o + $0 * 4, as: Float.self) }) } }
        varfuri = u(4); triunghiuri = u(8) / 3; let n = u(12)
        minim = v(16); maxim = v(28)
        inceputVarfuri = 40 + n * 12; inceputIndici = inceputVarfuri + varfuri * 20; inceputOase = inceputIndici + triunghiuri * 6
        guard n > 0, d.count == inceputOase + varfuri else { return nil }
        oase = (0..<n).map { v(40 + $0 * 12) }
        date = d
    }

    /// Poziții, normale (3 × Float), culori (4 × Float; alfa = material) și indici, gata pentru placa grafică.
    public func desfacut() -> (pozitii: [Float], normale: [Float], culori: [Float], indici: [UInt16], oase: [UInt8]) {
        date.withUnsafeBytes { b in
            var p = [Float](), n = [Float](), c = [Float]()
            p.reserveCapacity(varfuri * 3); n.reserveCapacity(varfuri * 3); c.reserveCapacity(varfuri * 4)
            for i in 0..<varfuri {
                let o = inceputVarfuri + i * 20
                for k in 0..<3 { p.append(b.loadUnaligned(fromByteOffset: o + k * 4, as: Float.self)); n.append(Float(b.load(fromByteOffset: o + 12 + k, as: Int8.self)) / 127) }
                for k in 0..<4 { c.append(Float(b[o + 16 + k]) / 255) }
            }
            return (p, n, c, (0..<triunghiuri * 3).map { b.loadUnaligned(fromByteOffset: inceputIndici + $0 * 2, as: UInt16.self) }, Array(b[inceputOase..<(inceputOase + varfuri)]))
        }
    }
}
