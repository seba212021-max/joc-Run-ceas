import Foundation

public typealias V3 = SIMD3<Float>
/// Cuaternion (x, y, z, w).
public typealias Q4 = SIMD4<Float>

@inlinable func amestec(_ a: Float, _ b: Float, _ t: Float) -> Float { a + (b - a) * t }
@inlinable func limita(_ x: Float, _ a: Float = 0, _ b: Float = 1) -> Float { min(b, max(a, x)) }
@inlinable func neted(_ x: Float) -> Float { let t = limita(x); return t * t * (3 - 2 * t) }

extension Q4 {
    public static let unu = Q4(0, 0, 0, 1)
    /// Rotație din unghiuri (radiani), în ordinea Y, X, Z – la fel ca în scripturile de modelare.
    init(euler e: V3) {
        let c = V3(cos(e.x / 2), cos(e.y / 2), cos(e.z / 2)), s = V3(sin(e.x / 2), sin(e.y / 2), sin(e.z / 2))
        self.init(s.x * c.y * c.z + c.x * s.y * s.z, c.x * s.y * c.z - s.x * c.y * s.z, c.x * c.y * s.z - s.x * s.y * c.z, c.x * c.y * c.z + s.x * s.y * s.z)
    }
    @inline(__always) func ori(_ b: Q4) -> Q4 {
        Q4(w * b.x + x * b.w + y * b.z - z * b.y, w * b.y - x * b.z + y * b.w + z * b.x, w * b.z + x * b.y - y * b.x + z * b.w, w * b.w - x * b.x - y * b.y - z * b.z)
    }
    @inline(__always) func roteste(_ v: V3) -> V3 {
        let u = V3(x, y, z), t = 2 * vectorial(u, v)
        return v + w * t + vectorial(u, t)
    }
}
@inline(__always) func vectorial(_ a: V3, _ b: V3) -> V3 { V3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x) }
func normal(_ v: V3) -> V3 { v / max(1e-6, (v * v).sum().squareRoot()) }

/// Poziție, rotație și scară; aplicate în ordinea scară, rotație, translație.
public struct Loc: Sendable {
    public var poz: V3, rot: Q4, scara: V3
    public init(_ p: V3 = .zero, _ r: Q4 = .unu, _ s: V3 = .one) { poz = p; rot = r; scara = s }
    public init(_ p: V3, euler: V3, _ s: Float = 1) { poz = p; rot = Q4(euler: euler); scara = V3(repeating: s) }
    public static let ascuns = Loc(V3(0, -500, 0), .unu, V3(repeating: 0.0001))
    /// Matrice pe coloane; `pivot` este locul osului în modelul în repaus.
    public func matrice(pivot: V3 = .zero) -> [Float] {
        let a = rot.roteste(V3(scara.x, 0, 0)), b = rot.roteste(V3(0, scara.y, 0)), c = rot.roteste(V3(0, 0, scara.z))
        let t = poz - a * pivot.x - b * pivot.y - c * pivot.z
        return [a.x, a.y, a.z, 0, b.x, b.y, b.z, 0, c.x, c.y, c.z, 0, t.x, t.y, t.z, 1]
    }
}
