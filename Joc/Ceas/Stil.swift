import Regie
import RunnerCore
import SwiftUI

/// Stilul premium: fundal aproape negru, suprafețe închise cu un contur fin și un singur buton auriu pe ecran.
enum Lux {
    private static func h(_ x: UInt32) -> Color { Color(red: Double(x >> 16 & 255) / 255, green: Double(x >> 8 & 255) / 255, blue: Double(x & 255) / 255) }
    static let fundal = LinearGradient(colors: [h(0x07070D), h(0x12111D)], startPoint: .top, endPoint: .bottom)
    static let negru = h(0x07070D), panou = h(0x12111D), card = h(0x1B1A28), contur = Color.white.opacity(0.08)
    static let auriu = LinearGradient(colors: [h(0xFFD27A), h(0xF2A83B)], startPoint: .top, endPoint: .bottom), aur = h(0xFFD27A), peAuriu = h(0x2A1A05)
    static let diamant = h(0x5ADCFF), cheie = h(0xFF9F4D), fragment = h(0xBF99FF), gata = h(0x5FD98A), pericol = h(0xFF6B66)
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
/// Numai pentru un pas care nu se mai poate întoarce.
struct ButonPericol: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View {
        c.label.foregroundStyle(.white).background(RoundedRectangle(cornerRadius: 23, style: .continuous).fill(Color(red: 0.78, green: 0.22, blue: 0.22)))
            .contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.96 : 1).animation(.easeOut(duration: 0.1), value: c.isPressed)
    }
}
/// Pentru rândurile care își desenează singure fundalul.
struct Apasare: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View { c.label.contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.96 : 1).animation(.easeOut(duration: 0.1), value: c.isPressed) }
}
extension View {
    /// Pe un ecran cu mai multe butoane la fel, numai unul primește auriul.
    @ViewBuilder func buton(auriu: Bool, raza: CGFloat = 22) -> some View { if auriu { buttonStyle(ButonAuriu(raza: raza)) } else { buttonStyle(ButonDiscret(raza: raza)) } }
}

func numar(_ n: Int) -> String {
    if n < 100_000 { return n.formatted(.number.grouping(.automatic).locale(Locale(identifier: "en_US"))) }
    let (v, s) = n < 1_000_000 ? (Double(n) / 1000, "K") : n < 1_000_000_000 ? (Double(n) / 1e6, "M") : (Double(n) / 1e9, "B")
    return (v < 100 ? String(format: "%.1f", v) : String(format: "%.0f", v)) + s
}
/// Pentru plăcile din meniu, unde încap numai câteva litere: „40 min”, „6 h”.
func durataScurta(_ s: Double) -> String { let m = Int((s / 60).rounded(.up)); return m < 60 ? durata(s) : "\(Int((Double(m) / 60).rounded())) h" }
/// „2 min”, „1 h 20 min”.
func durata(_ s: Double) -> String {
    let m = Int((s / 60).rounded(.up)); if s < 60 { return "\(max(1, Int(s.rounded(.up)))) s" }
    return m < 60 ? "\(m) min" : m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(m % 60) min"
}

enum Moneda2 { case aur, diamant, cheie, fragment
    var desen: String { switch self { case .aur: "ic_aur"; case .diamant: "ic_diamant"; case .cheie: "ic_cheie"; case .fragment: "ic_fragment" } }
    var culoare: Color { switch self { case .aur: Lux.aur; case .diamant: Lux.diamant; case .cheie: Lux.cheie; case .fragment: Lux.fragment } }
}
struct Pictograma: View {
    let fel: Moneda2; var m: CGFloat = 13
    var body: some View {
        if Grafica.pornite.contains(.pictograme) { Desen(fel.desen, m * 1.12) } else { vechea }
    }
    @ViewBuilder private var vechea: some View {
        switch fel {
        case .aur: Circle().fill(LinearGradient(colors: [Color(red: 1, green: 0.90, blue: 0.40), Color(red: 0.98, green: 0.66, blue: 0.08)], startPoint: .top, endPoint: .bottom)).overlay(Circle().strokeBorder(Color(red: 0.80, green: 0.46, blue: 0.02), lineWidth: m * 0.12)).overlay(Image(systemName: "pawprint.fill").font(.system(size: m * 0.48)).foregroundStyle(Color(red: 0.72, green: 0.40, blue: 0.0))).frame(width: m, height: m)
        case .diamant: Image(systemName: "diamond.fill").font(.system(size: m * 0.95)).foregroundStyle(LinearGradient(colors: [.white, Lux.diamant, Color(red: 0.1, green: 0.55, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: m, height: m)
        case .cheie: Image(systemName: "key.fill").font(.system(size: m * 0.9)).foregroundStyle(Lux.cheie).frame(width: m, height: m)
        case .fragment: Image(systemName: "puzzlepiece.fill").font(.system(size: m * 0.9)).foregroundStyle(Lux.fragment).frame(width: m, height: m)
        }
    }
}
/// O pictogramă randată din modelele jocului (`unelte/previz/pictograme.mjs`).
struct Desen: View {
    let n: String, m: CGFloat
    init(_ n: String, _ m: CGFloat) { self.n = n; self.m = m }
    var body: some View { Image(n).resizable().interpolation(.high).scaledToFit().frame(width: m, height: m) }
}
/// Umbră fixă sub ceas și sub titlu, peste scena 3D: textul alb se citește și pe zăpadă.
struct UmbraSus: View {
    var body: some View { LinearGradient(colors: [.black.opacity(0.5), .black.opacity(0.28), .clear], startPoint: .top, endPoint: .bottom).frame(height: 76).frame(maxHeight: .infinity, alignment: .top).allowsHitTesting(false) }
}
extension Putere { var desen: String { ["ic_magnet", "ic_casca", "ic_aurDublu", "ic_avion", "ic_scorDublu"][rawValue] } }
extension Cufar { var desen: String { self == .diamant ? "ic_cufar_2" : self == .zilnic ? "ic_cufar_1" : "ic_cufar_0" } }
/// Pictogramă și sumă. Când nu ajunge, suma este roșie.
struct Pret: View {
    let fel: Moneda2, n: Int; var m: CGFloat = 14; var lipsa = false; var culoare: Color? = nil; var plus = false; var semn: CGFloat? = nil
    var body: some View {
        HStack(spacing: semn == nil ? 3 : 2) { Pictograma(fel: fel, m: semn ?? m); Text((plus ? "+" : "") + numar(n)).font(.lux(m, .bold)).monospacedDigit().foregroundStyle(lipsa ? Lux.pericol : culoare ?? Lux.text) }.lineLimit(1).fixedSize()
    }
}
/// Ce ai strâns, într-o capsulă închisă. Fiecare ecran arată numai banii de care are nevoie.
struct Capsula: View {
    let p: Progres; var feluri: [Moneda2] = [.aur, .diamant]
    private func cat(_ f: Moneda2) -> Int { switch f { case .aur: p.aur; case .diamant: p.diamante; case .cheie: p.chei; case .fragment: p.fragmente } }
    var body: some View {
        let cifre = feluri.reduce(0) { $0 + numar(cat($1)).count }, lung = cifre > 7, plin = cifre > 9      // sumele lungi se strâng puțin, ca să nu ajungă sub ceas nici la 12:30
        HStack(spacing: plin ? 4 : lung ? 6 : 8) { ForEach(feluri, id: \.self) { Pret(fel: $0, n: cat($0), m: lung ? 13 : 14, semn: plin ? 11 : nil) } }
            .padding(.horizontal, plin ? 5 : lung ? 6 : 9).frame(height: 26).background(Capsule().fill(Lux.panou.opacity(0.9)).overlay(Capsule().strokeBorder(Lux.contur, lineWidth: 1)))
    }
}
struct Cartonas<C: View>: View {
    var ales = false; @ViewBuilder let continut: C
    var body: some View { continut.padding(10).frame(maxWidth: .infinity, alignment: .leading).background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Lux.card).overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(ales ? Lux.aur.opacity(0.7) : Lux.contur, lineWidth: 1))) }
}
/// Titlul unui cartonaș; o atingere arată sau ascunde detaliile.
struct TitluDetalii<V: View>: View {
    let titlu: String, deschis: Bool, f: () -> Void; @ViewBuilder let langa: V
    var body: some View {
        Button(action: f) {
            HStack(spacing: 6) { langa; Text(titlu).font(.lux(15, .bold)).foregroundStyle(Lux.text).lineLimit(2).lineSpacing(-2); Spacer(minLength: 2); Image(systemName: deschis ? "chevron.up" : "info.circle").font(.lux(14)).foregroundStyle(Lux.stins) }.frame(minHeight: 44).contentShape(Rectangle())
        }.buttonStyle(.plain).padding(.vertical, -6).accessibilityHint(deschis ? "Hides details" : "Shows details")
    }
}
/// Text ajutător.
struct Nota: View {
    let t: String; init(_ t: String) { self.t = t }
    var body: some View { Text(t).font(.lux(13, .medium)).foregroundStyle(Lux.stins).fixedSize(horizontal: false, vertical: true) }
}
struct Bara: View {
    let f: Double; var culoare = Lux.aur; var h: CGFloat = 5
    var body: some View { GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(.white.opacity(0.14)); Capsule().fill(f >= 1 ? Lux.gata : culoare).frame(width: max(f > 0 ? h : 0, g.size.width * min(1, f))) } }.frame(height: h) }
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

/// Cadrul comun al ecranelor cu listă. Înapoi și titlul rămân pe loc; conținutul trece pe sub ele, deci nu ajunge niciodată sub ceas.
struct Pagina<C: View>: View {
    let joc: Joc, titlu: String; var inapoi: Ecran = .meniu; var bani: [Moneda2] = [.aur, .diamant]
    @ViewBuilder let continut: C
    @FocusState private var focus: Bool
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                if !bani.isEmpty { Capsula(p: joc.p, feluri: bani) }
                continut
            }.padding(.horizontal, 9).padding(.top, 52).padding(.bottom, 26)
        }
        .defaultScrollAnchor(Captura.jos ? .bottom : .top)
        .focusable().focused($focus).onAppear { focus = true }
        .overlay(alignment: .top) {
            HStack(spacing: 3) { Inapoi(joc: joc, la: inapoi); Text(titlu).font(.lux(17, .bold)).foregroundStyle(Lux.text).lineLimit(1).minimumScaleFactor(0.8); Spacer(minLength: 54) }
                .padding(.leading, 6).padding(.top, 4).frame(height: 56, alignment: .top)
                .background(LinearGradient(stops: [.init(color: Lux.negru, location: 0), .init(color: Lux.negru, location: 0.8), .init(color: Lux.negru.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false))
        }
        .ignoresSafeArea()
        .background(Lux.fundal.ignoresSafeArea())
    }
}
struct Inapoi: View {
    let joc: Joc, la: Ecran
    var body: some View {
        Button { joc.apasa(); joc.ecran = la } label: { Image(systemName: "chevron.left").font(.lux(16)).foregroundStyle(.white).frame(width: 34, height: 34).background(Circle().fill(Lux.panou.opacity(0.9)).overlay(Circle().strokeBorder(Lux.contur, lineWidth: 1))).frame(width: 44, height: 44).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel("Back")
    }
}
extension View {
    /// Double Tap apasă butonul principal, pe ceasurile care îl au.
    @ViewBuilder func principal() -> some View { if #available(watchOS 11, *) { handGestureShortcut(.primaryAction) } else { self } }
    func umbraText() -> some View { shadow(color: .black.opacity(0.75), radius: 1.5, y: 1) }
}
