import RunnerCore
import SwiftUI

/// Culorile și piesele de interfață folosite peste tot.
enum Cul {
    static let noapte = Color(red: 0.10, green: 0.07, blue: 0.26), panou = Color(red: 0.16, green: 0.12, blue: 0.38), contur = Color(red: 0.36, green: 0.29, blue: 0.68)
    static let aur = Color(red: 1.0, green: 0.80, blue: 0.16), diamant = Color(red: 0.35, green: 0.86, blue: 1.0), cheie = Color(red: 1.0, green: 0.62, blue: 0.30), fragment = Color(red: 0.75, green: 0.60, blue: 1.0)
    static let portocaliu = [Color(red: 1.0, green: 0.72, blue: 0.20), Color(red: 1.0, green: 0.42, blue: 0.12)], verde = [Color(red: 0.55, green: 0.90, blue: 0.30), Color(red: 0.18, green: 0.68, blue: 0.28)]
    static let albastru = [Color(red: 0.40, green: 0.72, blue: 1.0), Color(red: 0.18, green: 0.42, blue: 0.92)], mov = [Color(red: 0.72, green: 0.50, blue: 1.0), Color(red: 0.46, green: 0.24, blue: 0.86)], gri = [Color(white: 0.52), Color(white: 0.36)]
    static let rosu = [Color(red: 1.0, green: 0.45, blue: 0.42), Color(red: 0.86, green: 0.18, blue: 0.26)], cyan = [Color(red: 0.40, green: 0.88, blue: 1.0), Color(red: 0.10, green: 0.58, blue: 0.88)]
}
extension Font { static func joc(_ m: CGFloat, _ g: Font.Weight = .heavy) -> Font { .system(size: m, weight: g, design: .rounded) } }

func numar(_ n: Int) -> String {
    if n < 100_000 { return n.formatted(.number.grouping(.automatic).locale(Locale(identifier: "ro_RO"))) }
    let (v, s) = n < 1_000_000 ? (Double(n) / 1000, "K") : n < 1_000_000_000 ? (Double(n) / 1e6, "M") : (Double(n) / 1e9, "MLD")
    return (v < 100 ? String(format: "%.1f", v) : String(format: "%.0f", v)).replacingOccurrences(of: ".", with: ",") + s
}
/// „2 min”, „1 h 20 min”.
func durata(_ s: Double) -> String {
    let m = Int((s / 60).rounded(.up)); if s < 60 { return "\(max(1, Int(s.rounded(.up)))) s" }
    return m < 60 ? "\(m) min" : m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(m % 60) min"
}

/// Buton cu volum: se apasă în jos ca într-un joc.
struct Apasat: ButtonStyle {
    var culori = Cul.portocaliu, raza: CGFloat = 16, adanc: CGFloat = 4
    @Environment(\.isEnabled) private var activ
    func makeBody(configuration c: Configuration) -> some View {
        let q = activ ? culori : Cul.gri, jos = c.isPressed ? adanc - 1 : 0
        c.label
            .foregroundStyle(.white).shadow(color: .black.opacity(0.35), radius: 0, y: 1)
            .background { RoundedRectangle(cornerRadius: raza, style: .continuous).fill(LinearGradient(colors: q, startPoint: .top, endPoint: .bottom)).overlay(RoundedRectangle(cornerRadius: raza, style: .continuous).strokeBorder(.white.opacity(0.35), lineWidth: 1.5)) }
            .offset(y: jos)
            .background { RoundedRectangle(cornerRadius: raza, style: .continuous).fill(q[1]).brightness(-0.25).offset(y: adanc) }
            .padding(.bottom, adanc)
            .contentShape(Rectangle())
    }
}

enum Moneda2 { case aur, diamant, cheie, fragment
    var culoare: Color { switch self { case .aur: Cul.aur; case .diamant: Cul.diamant; case .cheie: Cul.cheie; case .fragment: Cul.fragment } }
}
struct Pictograma: View {
    let fel: Moneda2; var m: CGFloat = 13
    var body: some View {
        switch fel {
        case .aur: Circle().fill(LinearGradient(colors: [Color(red: 1, green: 0.90, blue: 0.40), Color(red: 0.98, green: 0.66, blue: 0.08)], startPoint: .top, endPoint: .bottom)).overlay(Circle().strokeBorder(Color(red: 0.80, green: 0.46, blue: 0.02), lineWidth: m * 0.12)).overlay(Image(systemName: "pawprint.fill").font(.system(size: m * 0.48)).foregroundStyle(Color(red: 0.72, green: 0.40, blue: 0.0))).frame(width: m, height: m)
        case .diamant: Image(systemName: "diamond.fill").font(.system(size: m * 0.95)).foregroundStyle(LinearGradient(colors: [.white, Cul.diamant, Color(red: 0.1, green: 0.55, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: m, height: m)
        case .cheie: Image(systemName: "key.fill").font(.system(size: m * 0.9)).foregroundStyle(Cul.cheie).frame(width: m, height: m)
        case .fragment: Image(systemName: "puzzlepiece.fill").font(.system(size: m * 0.9)).foregroundStyle(Cul.fragment).frame(width: m, height: m)
        }
    }
}
/// Pictogramă și sumă.
struct Suma: View {
    let fel: Moneda2, n: Int; var m: CGFloat = 13; var plus = false; var lipsa = false
    var body: some View {
        HStack(spacing: 3) { Pictograma(fel: fel, m: m); Text((plus ? "+" : "") + numar(n)).font(.joc(m)).monospacedDigit().foregroundStyle(lipsa ? Color(red: 1, green: 0.55, blue: 0.5) : .white) }.fixedSize()
    }
}
/// Banii strânși, sus în meniuri.
struct Punga: View {
    let p: Progres; var tot = true
    var body: some View {
        HStack(spacing: 7) { Suma(fel: .aur, n: p.aur, m: 12); Suma(fel: .diamant, n: p.diamante, m: 12); if tot { Suma(fel: .cheie, n: p.chei, m: 12) } }
            .padding(.horizontal, 9).padding(.vertical, 4).background(Capsule().fill(.black.opacity(0.42)))
    }
}
struct Cartonas<C: View>: View {
    var culoare = Cul.panou; @ViewBuilder let continut: C
    var body: some View { continut.padding(9).frame(maxWidth: .infinity, alignment: .leading).background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(culoare).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Cul.contur, lineWidth: 1.5))) }
}
struct Bara: View {
    let f: Double; var culori = Cul.verde; var h: CGFloat = 8
    var body: some View { GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(.black.opacity(0.45)); Capsule().fill(LinearGradient(colors: culori, startPoint: .top, endPoint: .bottom)).frame(width: max(f > 0 ? h : 0, g.size.width * min(1, f))) } }.frame(height: h) }
}
struct Trepte: View {
    let n: Int; var din = Economie.niveluriParte
    var body: some View { HStack(spacing: 2.5) { ForEach(0..<din, id: \.self) { i in RoundedRectangle(cornerRadius: 2).fill(i < n ? AnyShapeStyle(LinearGradient(colors: Cul.verde, startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.white.opacity(0.18))).frame(height: 6) } } }
}

/// Cadrul comun al ecranelor cu listă: înapoi, titlu, banii și conținutul care se derulează cu coroana.
struct Pagina<C: View>: View {
    let joc: Joc, titlu: String; var inapoi: Ecran = .meniu; var bani = true
    @ViewBuilder let continut: C
    @FocusState private var focus: Bool
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Inapoi(joc: joc, la: inapoi); Text(titlu).font(.joc(18)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.65); Spacer(minLength: 54)
                }.padding(.top, 6)
                if bani { Punga(p: joc.p) }
                continut
            }.padding(.horizontal, 9).padding(.bottom, 26)
        }
        .defaultScrollAnchor(Captura.jos ? .bottom : .top)
        .ignoresSafeArea()
        .focusable().focused($focus).onAppear { focus = true }
        .background(LinearGradient(colors: [Cul.noapte, Color(red: 0.20, green: 0.10, blue: 0.40)], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }
}
struct Inapoi: View {
    let joc: Joc, la: Ecran
    var body: some View {
        Button { joc.apasa(); joc.ecran = la } label: { Image(systemName: "chevron.left").font(.joc(17)).foregroundStyle(.white).frame(width: 34, height: 34).background(Circle().fill(.black.opacity(0.4))).frame(width: 44, height: 44).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel("Înapoi")
    }
}
extension View {
    /// Double Tap apasă butonul principal, pe ceasurile care îl au.
    @ViewBuilder func principal() -> some View { if #available(watchOS 11, *) { handGestureShortcut(.primaryAction) } else { self } }
    func umbraText() -> some View { shadow(color: .black.opacity(0.75), radius: 1.5, y: 1) }
}
