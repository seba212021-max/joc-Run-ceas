import RunnerCore
import SwiftUI

/// Stilul premium: fundal aproape negru, suprafețe închise cu un contur fin și un singur buton auriu pe ecran.
enum Lux {
    private static func h(_ x: UInt32) -> Color { Color(red: Double(x >> 16 & 255) / 255, green: Double(x >> 8 & 255) / 255, blue: Double(x & 255) / 255) }
    static let fundal = LinearGradient(colors: [h(0x07070D), h(0x12111D)], startPoint: .top, endPoint: .bottom)
    static let negru = h(0x07070D), panou = h(0x12111D), card = h(0x1B1A28), contur = Color.white.opacity(0.08)
    static let auriu = LinearGradient(colors: [h(0xFFD27A), h(0xF2A83B)], startPoint: .top, endPoint: .bottom), aur = h(0xFFD27A), peAuriu = h(0x2A1A05)
    static let diamant = h(0x5ADCFF), gata = h(0x5FD98A), pericol = h(0xFF6B66)
    static let text = Color.white, stins = Color.white.opacity(0.64)
}
extension Font {
    /// Trei trepte: `.bold` pentru cifre și titluri, `.semibold` pentru butoane, `.medium` pentru restul. Nimic sub 13 puncte.
    static func lux(_ m: CGFloat, _ g: Font.Weight = .semibold) -> Font { .system(size: max(13, m), weight: g, design: .rounded) }
}

/// Acțiunea principală a ecranului. Una singură.
struct ButonAuriu: ButtonStyle {
    var raza: CGFloat = 23
    func makeBody(configuration c: Configuration) -> some View {
        c.label.foregroundStyle(Lux.peAuriu).background(RoundedRectangle(cornerRadius: raza, style: .continuous).fill(Lux.auriu))
            .contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.96 : 1).animation(.easeOut(duration: 0.1), value: c.isPressed)
    }
}
/// Orice alt buton: închis, cu un contur abia văzut.
struct ButonDiscret: ButtonStyle {
    var raza: CGFloat = 23
    func makeBody(configuration c: Configuration) -> some View {
        c.label.foregroundStyle(Lux.text).background(RoundedRectangle(cornerRadius: raza, style: .continuous).fill(Lux.card).overlay(RoundedRectangle(cornerRadius: raza, style: .continuous).strokeBorder(Lux.contur, lineWidth: 1)))
            .contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.96 : 1).animation(.easeOut(duration: 0.1), value: c.isPressed)
    }
}
/// Pictogramă și sumă, în stilul nou. Când nu ajunge, suma este roșie.
struct Pret: View {
    let fel: Moneda2, n: Int; var m: CGFloat = 14; var lipsa = false; var culoare: Color? = nil
    var body: some View {
        HStack(spacing: 3) { Pictograma(fel: fel, m: m); Text(numar(n)).font(.lux(m, .bold)).monospacedDigit().foregroundStyle(lipsa ? Lux.pericol : culoare ?? Lux.text) }.lineLimit(1).fixedSize()
    }
}
/// Aurul și diamantele, într-o capsulă închisă.
struct Capsula: View {
    let p: Progres
    var body: some View {
        let lung = numar(p.aur).count + numar(p.diamante).count > 9      // sumele lungi se strâng puțin, ca să nu ajungă sub ceas
        HStack(spacing: lung ? 6 : 8) { Pret(fel: .aur, n: p.aur, m: lung ? 13 : 14); Pret(fel: .diamant, n: p.diamante, m: lung ? 13 : 14) }
            .padding(.horizontal, lung ? 7 : 9).frame(height: 26).background(Capsule().fill(Lux.panou.opacity(0.9)).overlay(Capsule().strokeBorder(Lux.contur, lineWidth: 1)))
    }
}
/// Treptele unei părți: cât e gata și cât mai e.
struct TrepteLux: View {
    let n: Int; var din = Economie.niveluriParte
    var body: some View { HStack(spacing: 3) { ForEach(0..<din, id: \.self) { i in Capsule().fill(i < n ? AnyShapeStyle(n == din ? AnyShapeStyle(Lux.gata) : AnyShapeStyle(Lux.aur)) : AnyShapeStyle(.white.opacity(0.16))).frame(height: 4) } } }
}
/// Buton rotund, cu cel mult o bulină aurie.
struct RotundLux: View {
    let semn: String, bulina: Bool, nume: String, f: () -> Void
    var body: some View {
        Button(action: f) { Image(systemName: semn).font(.lux(17)).frame(width: 46, height: 46) }.buttonStyle(ButonDiscret())
            .overlay(alignment: .topTrailing) { if bulina { Circle().fill(Lux.aur).frame(width: 9, height: 9).padding(3) } }.accessibilityLabel(nume)
    }
}
