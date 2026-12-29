import Regie
import RunnerCore
import SwiftUI

/// Cursa: tot ecranul primește gesturi, iar deasupra stă afișajul.
struct EcranCursa: View {
    let joc: Joc
    @State private var apasat = false
    @State private var roata = 0.0
    @FocusState private var focus: Bool
    var body: some View {
        ZStack {
            Color.clear.contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { g in
                        if !apasat { apasat = true; joc.atinge(g.startLocation.x, g.startLocation.y, inceput: true) }
                        joc.atinge(g.location.x, g.location.y, inceput: false)
                    }
                    .onEnded { _ in apasat = false; joc.ridica() })
                .focusable(joc.p.setari.coroana).focused($focus)
                .digitalCrownRotation($roata, from: -1_000_000, through: 1_000_000, sensitivity: .low, isContinuous: true, isHapticFeedbackEnabled: false)
                .onChange(of: roata) { _, v in joc.coroana(v) }
            if joc.faza == .alearga || joc.faza == .pregateste { if !Captura.hudSK { Sus(joc: joc); Puterile(a: joc.afisaj) }; Mijloc(a: joc.afisaj) }
            Fulger(a: joc.afisaj)
            switch joc.faza {
            case .pauza: Pauza(joc: joc)
            case .numara(let n): Text("\(n)").font(.lux(88, .bold)).foregroundStyle(.white).umbraText().id(n).transition(.scale(scale: 1.7).combined(with: .opacity)).allowsHitTesting(false)
            case .lovit(let c?) where joc.p.tutorialFacut || c > 0: Continua(joc: joc, cost: c)
            case .rezumat: EcranRezumat(joc: joc)
            default: EmptyView()
            }
        }
        .animation(.easeOut(duration: 0.18), value: joc.faza)
        .onAppear { focus = true }
    }
}

/// Un gradient închis și static face scorul și ora citețe în orice lume. Zona y 75–140, unde apar obstacolele, rămâne liberă.
private struct Sus: View {
    let joc: Joc
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [.black.opacity(0.62), .black.opacity(0.34), .clear], startPoint: .top, endPoint: .bottom).frame(height: 56).allowsHitTesting(false)
            Button { joc.pauza() } label: { Image(systemName: "pause.fill").font(.lux(14)).foregroundStyle(.white).frame(width: 30, height: 30).background(Circle().fill(.black.opacity(0.45))).frame(width: 48, height: 48).contentShape(Rectangle()) }
                .buttonStyle(.plain).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 6).padding(.top, 4).accessibilityLabel("Pauză")
            VStack(spacing: -1) { Scor(a: joc.afisaj); Aur(a: joc.afisaj) }.padding(.top, 9).allowsHitTesting(false)
            Sef(a: joc.afisaj).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 13).padding(.top, 39).allowsHitTesting(false)
        }.frame(maxHeight: .infinity, alignment: .top)
    }
    struct Scor: View { let a: Afisaj; var body: some View { Text(numar(a.scor)).font(.lux(18, .bold)).monospacedDigit().foregroundStyle(.white) } }
    struct Aur: View { let a: Afisaj; var body: some View { HStack(spacing: 3) { Pictograma(fel: .aur, m: 12); Text(numar(a.aur)).font(.lux(14, .bold)).monospacedDigit().foregroundStyle(Lux.aur) } } }
    struct Sef: View { let a: Afisaj; var body: some View { if let v = a.sef { HStack(spacing: 2) { ForEach(0..<3, id: \.self) { Image(systemName: $0 < v ? "heart.fill" : "heart").font(.lux(13)).foregroundStyle(Lux.pericol) } } } } }
}

/// Un cerc de timp pentru fiecare power-up pornit, pe un rând sub picioarele personajului: acolo nu acoperă niciun obstacol.
private struct Puterile: View {
    let a: Afisaj
    static let semn = ["bolt.horizontal.circle", "shield.fill", "2.circle.fill", "airplane", "star.fill"], cul: [Color] = [Color(red: 1, green: 0.35, blue: 0.4), Color(red: 0.4, green: 0.8, blue: 1), Lux.aur, Color(red: 1, green: 0.65, blue: 0.3), Color(red: 0.75, green: 0.55, blue: 1)]
    var body: some View {
        let l = (0..<5).filter { a.puteri[$0] > 0 }
        HStack(spacing: 5) {
            ForEach(l, id: \.self) { i in
                ZStack {
                    Circle().fill(.black.opacity(0.55)); Circle().stroke(.white.opacity(0.16), lineWidth: 2.5)
                    Circle().trim(from: 0, to: a.puteri[i]).stroke(a.peTerminate[i] ? .white : Self.cul[i], style: StrokeStyle(lineWidth: 2.5, lineCap: .round)).rotationEffect(.degrees(-90))
                    if i == 0 { Text("U").font(.lux(14, .bold)).rotationEffect(.degrees(180)).foregroundStyle(Self.cul[i]) } else if i == 2 { Text("x2").font(.lux(13, .bold)).foregroundStyle(Self.cul[i]) } else { Image(systemName: Self.semn[i]).font(.lux(13)).foregroundStyle(Self.cul[i]) }
                }.frame(width: 27, height: 27).scaleEffect(a.peTerminate[i] ? 1.1 : 1)
            }
        }.padding(.bottom, 7).frame(maxHeight: .infinity, alignment: .bottom).allowsHitTesting(false)
    }
}

/// Mesajele scurte și sfaturile din tutorial, pe un singur rând, deasupra zonei cu obstacole.
private struct Mijloc: View {
    let a: Afisaj
    var body: some View {
        ZStack(alignment: .top) {
            if let s = a.sfat {
                HStack(spacing: 5) {
                    if let c = a.sageata { Image(systemName: ["arrow.left", "arrow.right", "arrow.up", "arrow.down"][Int(c.rawValue)]).font(.lux(17, .bold)).foregroundStyle(Lux.aur) }
                    Text(s).font(.lux(14)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.93)
                }.padding(.horizontal, 11).frame(height: 25).background(Capsule().fill(Lux.panou.opacity(0.92))).padding(.top, 49).transition(.opacity)
            } else if let m = a.mesaj {
                Text(m.text).font(.lux(m.mare ? 16 : 14, .bold)).foregroundStyle(m.mare ? Lux.aur : .white).umbraText().lineLimit(1).minimumScaleFactor(m.mare ? 0.82 : 0.93).padding(.horizontal, 10).padding(.top, 53).id(m.id).transition(.opacity)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top).allowsHitTesting(false)
        .animation(.easeOut(duration: 0.15), value: a.mesaj).animation(.easeOut(duration: 0.15), value: a.sfat)
    }
}
private struct Fulger: View {
    let a: Afisaj; @State private var alb = 0.0
    var body: some View { Color.white.opacity(alb).ignoresSafeArea().allowsHitTesting(false).onChange(of: a.fulger) { alb = 1; withAnimation(.easeOut(duration: 0.5)) { alb = 0 } } }
}

/// Distanța și aurul de până acum, sub titlurile din cursă.
private struct PanaAcum: View {
    let a: Afisaj
    var body: some View { HStack(spacing: 12) { Text("\(numar(a.metri)) m").font(.lux(16, .bold)).monospacedDigit().foregroundStyle(.white); Pret(fel: .aur, n: a.aur, m: 16) }.padding(.bottom, 5) }
}
private struct Pauza: View {
    let joc: Joc
    var body: some View {
        VStack(spacing: 7) {
            Text("Pauză").font(.lux(22, .bold)).foregroundStyle(.white)
            PanaAcum(a: joc.afisaj)
            Button { joc.reia() } label: { Text("Continuă").font(.lux(18, .bold)).frame(maxWidth: .infinity).frame(height: 48) }.buttonStyle(ButonAuriu(raza: 24)).principal()
            Button { joc.apasa(); joc.paraseste() } label: { Text("Termină cursa").font(.lux(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(ButonDiscret(raza: 22))
        }.padding(.horizontal, 18).padding(.top, 14).frame(maxWidth: .infinity, maxHeight: .infinity).background(Lux.negru.opacity(0.78).ignoresSafeArea())
    }
}

/// Oferta de a continua cu chei; dispare singură după 5 secunde.
private struct Continua: View {
    let joc: Joc, cost: Int
    @State private var rest = 1.0
    var body: some View {
        VStack(spacing: 7) {
            Text("Mai alergi?").font(.lux(20, .bold)).foregroundStyle(.white)
            PanaAcum(a: joc.afisaj)
            Button { joc.continua() } label: {
                HStack(spacing: 7) { Text("Continuă").font(.lux(18, .bold)); if cost > 0 { Pret(fel: .cheie, n: cost, m: 17, culoare: Lux.peAuriu) } else { Text("gratis").font(.lux(14)) } }.frame(maxWidth: .infinity).frame(height: 48)
            }.buttonStyle(ButonAuriu(raza: 24)).principal()
            HStack(spacing: 8) { Bara(f: rest, culoare: .white.opacity(0.6)); Pret(fel: .cheie, n: joc.p.chei, m: 13) }.padding(.horizontal, 8).padding(.vertical, 2)
            Button { joc.renunta() } label: { Text("Vezi ce ai strâns").font(.lux(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(ButonDiscret(raza: 22))
        }.padding(.horizontal, 18).padding(.top, 14).frame(maxWidth: .infinity, maxHeight: .infinity).background(Lux.negru.opacity(0.72).ignoresSafeArea())
        .task { withAnimation(.linear(duration: 5)) { rest = 0 }; try? await Task.sleep(for: .seconds(5)); if !Task.isCancelled, case .lovit = joc.faza, !Captura.activa { joc.renunta() } }
    }
}

/// Finalul: distanța și aurul mari, o recomandare, apoi restul. „Din nou” rămâne mereu la îndemână.
struct EcranRezumat: View {
    let joc: Joc
    @FocusState private var focus: Bool
    var body: some View {
        let r = joc.rezumat, p = joc.p, posibile = p.posibileAcum
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 8) {
                    VStack(spacing: 1) {
                        Text(r.record ? "Record nou!" : r.provocareReusita ? "Provocare reușită!" : r.metri == 0 ? "Bravo, știi să alergi!" : "Ai alergat").font(.lux(15, .bold)).foregroundStyle(r.record || r.provocareReusita ? Lux.aur : Lux.stins)
                        if r.metri > 0 { Text("\(numar(r.metri)) m").font(.lux(34, .bold)).monospacedDigit().foregroundStyle(.white) }
                        HStack(spacing: 12) { Pret(fel: .aur, n: r.aur, m: 21, plus: true); if r.diamante > 0 { Pret(fel: .diamant, n: r.diamante, m: 17, plus: true) }; if r.chei > 0 { Pret(fel: .cheie, n: r.chei, m: 17, plus: true) } }
                        if r.medalie > 0 { HStack(spacing: 3) { ForEach(0..<r.medalie, id: \.self) { _ in Image(systemName: "medal.fill").foregroundStyle(Lux.aur) } }.font(.lux(15)) }
                    }.padding(.top, 38).padding(.bottom, 2)
                    if let i = posibile.first { RandImbunatatire(joc: joc, i: i) } else if let t = p.urmatoareaTinta {
                        Cartonas { HStack(spacing: 4) { VStack(alignment: .leading, spacing: 0) { Text(t.nume).font(.lux(14)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.93); Text("mai ai nevoie de").font(.lux(13, .medium)).foregroundStyle(Lux.stins) }; Spacer(minLength: 2); Pret(fel: t.diamante ? .diamant : .aur, n: t.lipsa) } }
                    } else { Cartonas { Nota("Se lucrează la clădiri. Aleargă între timp!") } }
                    if !r.cufere.isEmpty || r.setTerminat {
                        Cartonas { VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(r.cufere.enumerated()), id: \.offset) { _, c in HStack(spacing: 7) { if Grafica.pornite.contains(.pictograme) { Desen("ic_cufar_0", 22) } else { Image(systemName: "shippingbox.fill").font(.lux(14)).foregroundStyle(Lux.aur) }; Premiu(r: c) } }
                            if r.setTerminat { Label("Misiuni gata! Scor x\(1 + p.seturi)", systemImage: "checkmark.circle.fill").font(.lux(13)).foregroundStyle(Lux.gata) }
                        } }
                    }
                    if posibile.count > 1 {
                        HStack { Text("Mai poți lua").font(.lux(14)).foregroundStyle(.white); Spacer(); Pret(fel: .aur, n: p.aur, m: 13) }.padding(.horizontal, 5).padding(.top, 3)
                        ForEach(posibile.dropFirst().prefix(5)) { RandImbunatatire(joc: joc, i: $0) }
                    }
                    HStack { Text("Misiuni").font(.lux(14)).foregroundStyle(.white); Spacer(); if r.scor > 0 { Text("\(numar(r.scor)) puncte").font(.lux(13, .medium)).foregroundStyle(Lux.stins) } }.padding(.horizontal, 5).padding(.top, 3)
                    ForEach(Array(p.misiuni.enumerated()), id: \.offset) { _, m in RandMisiune(m: m) }
                }.padding(.horizontal, 10).padding(.bottom, 8)
            }.defaultScrollAnchor(Captura.jos ? .bottom : .top).focusable().focused($focus).onAppear { focus = true }
                .overlay(alignment: .top) { LinearGradient(stops: [.init(color: Lux.negru, location: 0), .init(color: Lux.negru, location: 0.7), .init(color: Lux.negru.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom).frame(height: 40).allowsHitTesting(false) }
            HStack(spacing: 8) {
                Button { joc.apasa(); joc.inapoiAcasa() } label: { Image(systemName: "house.fill").font(.lux(17)).frame(width: 48, height: 46) }.buttonStyle(ButonDiscret()).accessibilityLabel("Acasă")
                Button { joc.dinNou() } label: { Text("Din nou").font(.lux(18, .bold)).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(ButonAuriu()).principal()
            }.padding(.horizontal, 14).padding(.top, 6).padding(.bottom, 12).background(Lux.panou)
        }.background(Lux.negru).ignoresSafeArea()
    }
}
struct Premiu: View {
    let r: Recompensa; var m: CGFloat = 13
    var body: some View { HStack(spacing: 6) { if r.aur > 0 { Pret(fel: .aur, n: r.aur, m: m) }; if r.diamante > 0 { Pret(fel: .diamant, n: r.diamante, m: m) }; if r.chei > 0 { Pret(fel: .cheie, n: r.chei, m: m) }; if r.fragmente > 0 { Pret(fel: .fragment, n: r.fragmente, m: m) } } }
}
/// O îmbunătățire care se cumpără dintr-o atingere.
struct RandImbunatatire: View {
    let joc: Joc, i: Progres.Imbunatatire
    var body: some View {
        Button {
            switch i {
            case .parte(let f, let q, _): joc.ridicaParte(Facilitate.toate[f], q)
            case .putere(let q, _, _): joc.putere(q)
            case .lumeNoua: joc.deschideLumea()
            case .rebirth: joc.ecran = .insigne
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: semn).font(.lux(16)).foregroundStyle(Lux.aur).frame(width: 24)
                VStack(alignment: .leading, spacing: 0) { Text(nume).font(.lux(14)).lineLimit(1).minimumScaleFactor(0.93); Text(detaliu).font(.lux(13, .medium)).foregroundStyle(Lux.stins).lineLimit(1) }
                Spacer(minLength: 2); pret
            }.padding(.horizontal, 10).frame(minHeight: 48)
        }.buttonStyle(ButonDiscret(raza: 18))
    }
    private var semn: String { switch i { case .parte: "hammer.fill"; case .putere: "bolt.fill"; case .lumeNoua: "globe.europe.africa.fill"; case .rebirth: "sparkles" } }
    private var nume: String { switch i { case .parte(let f, let q, _): Facilitate.toate[f].parti[q]; case .putere(let q, _, _): q.nume; case .lumeNoua(let l, _): l.nume; case .rebirth: "Rebirth" } }
    private var detaliu: String {
        switch i {
        case .parte(let f, let q, _): let n = joc.p.cladiri[f][q], d = Economie.durataParte(Facilitate.toate[f], nivel: n); return "nivel \(n + 1)" + (d > 0 ? " · \(durata(d))" : "")
        case .putere(let q, _, _): let n = joc.p.niveluri[q.rawValue]; return "nivel \(n + 1)"
        case .lumeNoua: return "lume nouă!"
        case .rebirth: return "aur x\(joc.p.prestigiu + 2)"
        }
    }
    @ViewBuilder private var pret: some View {
        switch i {
        case .parte(_, _, let c): Pret(fel: .aur, n: c, m: 13)
        case .putere(_, let c, let f): VStack(alignment: .trailing, spacing: 1) { Pret(fel: .aur, n: c, m: 13); Pret(fel: .fragment, n: f, m: 13) }
        case .lumeNoua(_, let d), .rebirth(let d): Pret(fel: .diamant, n: d, m: 13)
        }
    }
}
struct RandMisiune: View {
    let m: Misiune
    var body: some View {
        Cartonas {
            VStack(alignment: .leading, spacing: 6) {
                HStack { Text(m.text).font(.lux(14)).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 4); if m.gata { Image(systemName: "checkmark.circle.fill").foregroundStyle(Lux.gata).font(.lux(16)) } else { Text("\(numar(m.progres))/\(numar(m.tinta))").font(.lux(13, .medium)).monospacedDigit().foregroundStyle(Lux.stins).fixedSize() } }
                Bara(f: Double(m.progres) / Double(m.tinta))
            }
        }
    }
}
