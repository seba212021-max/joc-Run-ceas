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
            case .numara(let n): Text("\(n)").font(.joc(92, .black)).foregroundStyle(.white).umbraText().id(n).transition(.scale(scale: 1.7).combined(with: .opacity)).allowsHitTesting(false)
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
    struct Aur: View { let a: Afisaj; var body: some View { HStack(spacing: 3) { Pictograma(fel: .aur, m: 12); Text(numar(a.aur)).font(.lux(14)).monospacedDigit().foregroundStyle(Lux.aur) } } }
    struct Sef: View { let a: Afisaj; var body: some View { if let v = a.sef { HStack(spacing: 2) { ForEach(0..<3, id: \.self) { Image(systemName: $0 < v ? "heart.fill" : "heart").font(.lux(13)).foregroundStyle(Lux.pericol) } } } } }
}

/// Un cerc de timp pentru fiecare power-up pornit: trei în stânga, lângă personaj, restul în dreapta.
private struct Puterile: View {
    let a: Afisaj
    static let semn = ["bolt.horizontal.circle", "shield.fill", "2.circle.fill", "airplane", "star.fill"], cul: [Color] = [Color(red: 1, green: 0.35, blue: 0.4), Color(red: 0.4, green: 0.8, blue: 1), Lux.aur, Color(red: 1, green: 0.65, blue: 0.3), Color(red: 0.75, green: 0.55, blue: 1)]
    var body: some View {
        let l = (0..<5).filter { a.puteri[$0] > 0 }
        HStack(alignment: .top) { coloana(Array(l.prefix(3))); Spacer(); coloana(Array(l.dropFirst(3))) }
            .padding(.horizontal, 11).padding(.top, 144).frame(maxHeight: .infinity, alignment: .top).allowsHitTesting(false)
    }
    private func coloana(_ l: [Int]) -> some View {
        VStack(spacing: 4) {
            ForEach(l, id: \.self) { i in
                ZStack {
                    Circle().fill(.black.opacity(0.55)); Circle().stroke(.white.opacity(0.16), lineWidth: 2.5)
                    Circle().trim(from: 0, to: a.puteri[i]).stroke(a.peTerminate[i] ? .white : Self.cul[i], style: StrokeStyle(lineWidth: 2.5, lineCap: .round)).rotationEffect(.degrees(-90))
                    if i == 0 { Text("U").font(.lux(14, .bold)).rotationEffect(.degrees(180)).foregroundStyle(Self.cul[i]) } else if i == 2 { Text("x2").font(.lux(13, .bold)).foregroundStyle(Self.cul[i]) } else { Image(systemName: Self.semn[i]).font(.lux(13)).foregroundStyle(Self.cul[i]) }
                }.frame(width: 28, height: 28).scaleEffect(a.peTerminate[i] ? 1.15 : 1)
            }
        }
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

private struct Pauza: View {
    let joc: Joc
    var body: some View {
        VStack(spacing: 7) {
            Text("Pauză").font(.joc(24, .black)).foregroundStyle(.white)
            HStack(spacing: 10) { Text("\(numar(joc.afisaj.metri)) m").font(.joc(14)).foregroundStyle(.white); Suma(fel: .aur, n: joc.afisaj.aur, m: 14) }
            Button { joc.reia() } label: { Label("Continuă", systemImage: "play.fill").font(.joc(18)).frame(maxWidth: .infinity).frame(height: 48) }.buttonStyle(Apasat(culori: Cul.verde)).principal()
            Button { joc.apasa(); joc.paraseste() } label: { Label("Termină cursa", systemImage: "house.fill").font(.joc(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: Cul.mov))
        }.padding(.horizontal, 16).frame(maxWidth: .infinity, maxHeight: .infinity).background(Cul.noapte.opacity(0.72).ignoresSafeArea())
    }
}

/// Oferta de a continua cu chei; dispare singură după 5 secunde.
private struct Continua: View {
    let joc: Joc, cost: Int
    @State private var rest = 1.0
    var body: some View {
        VStack(spacing: 7) {
            Text("Mai alergi?").font(.joc(21, .black)).foregroundStyle(.white)
            HStack(spacing: 10) { Text("\(numar(joc.afisaj.metri)) m").font(.joc(14)).foregroundStyle(.white); Suma(fel: .aur, n: joc.afisaj.aur, m: 14) }
            Button { joc.continua() } label: {
                HStack(spacing: 6) { Text("Continuă").font(.joc(18)); if cost > 0 { Suma(fel: .cheie, n: cost, m: 17) } else { Text("gratis").font(.joc(14)) } }.frame(maxWidth: .infinity).frame(height: 50)
            }.buttonStyle(Apasat(culori: Cul.verde)).principal()
            Bara(f: rest, culori: Cul.portocaliu, h: 6).padding(.horizontal, 6)
            Text("Ai \(joc.p.chei) chei").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.75))
            Button { joc.renunta() } label: { Text("Vezi ce ai strâns").font(.joc(14)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: Cul.mov))
        }.padding(.horizontal, 16).frame(maxWidth: .infinity, maxHeight: .infinity).background(Cul.noapte.opacity(0.66).ignoresSafeArea())
        .task { withAnimation(.linear(duration: 5)) { rest = 0 }; try? await Task.sleep(for: .seconds(5)); if !Task.isCancelled, case .lovit = joc.faza, !Captura.activa { joc.renunta() } }
    }
}

/// Finalul: tot ce ai adunat și ce poți îmbunătăți pe loc. „Din nou” rămâne mereu la îndemână.
struct EcranRezumat: View {
    let joc: Joc
    @FocusState private var focus: Bool
    var body: some View {
        let r = joc.rezumat, p = joc.p, posibile = p.posibileAcum
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 7) {
                    VStack(spacing: 0) {
                        Text(r.record ? "RECORD NOU!" : r.provocareReusita ? "Provocare reușită!" : r.metri == 0 ? "Bravo, știi să alergi!" : "Ce ai adunat").font(.joc(r.record ? 20 : 17, .black)).foregroundStyle(r.record ? Cul.aur : .white).multilineTextAlignment(.center)
                        if r.metri > 0 { Text("\(numar(r.metri)) m  ·  \(numar(r.scor)) puncte").font(.joc(13, .bold)).foregroundStyle(.white.opacity(0.85)) }
                        if r.medalie > 0 { HStack(spacing: 3) { ForEach(0..<r.medalie, id: \.self) { _ in Image(systemName: "medal.fill").foregroundStyle(Cul.aur) } }.font(.joc(15)) }
                    }.padding(.top, 30)
                    Cartonas {
                        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], alignment: .leading, spacing: 5) {
                            Suma(fel: .aur, n: r.aur, m: 17, plus: true)
                            if r.diamante > 0 { Suma(fel: .diamant, n: r.diamante, m: 17, plus: true) }
                            if r.chei > 0 { Suma(fel: .cheie, n: r.chei, m: 17, plus: true) }
                        }
                        ForEach(Array(r.cufere.enumerated()), id: \.offset) { _, c in Label { Premiu(r: c) } icon: { Image(systemName: "shippingbox.fill").foregroundStyle(Cul.cheie) }.font(.joc(12)).padding(.top, 3) }
                        if r.setTerminat { Label("Misiuni gata! Scor x\(1 + p.seturi)", systemImage: "checkmark.seal.fill").font(.joc(12)).foregroundStyle(.green).padding(.top, 3) }
                    }
                    HStack { Text(posibile.isEmpty ? "Următorul pas" : "Poți îmbunătăți").font(.joc(14)).foregroundStyle(.white); Spacer(); Suma(fel: .aur, n: p.aur, m: 13) }.padding(.horizontal, 3)
                    ForEach(posibile.prefix(6)) { RandImbunatatire(joc: joc, i: $0) }
                    if posibile.isEmpty, let t = p.urmatoareaTinta {
                        Cartonas { HStack(spacing: 4) { Text(t.nume).font(.joc(14)).foregroundStyle(.white).lineLimit(2); Spacer(); VStack(alignment: .trailing, spacing: 0) { Text("mai ai nevoie de").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.7)); Suma(fel: t.diamante ? .diamant : .aur, n: t.lipsa, m: 14) } } }
                    } else if posibile.isEmpty { Cartonas { Text("Se lucrează la clădiri. Aleargă între timp!").font(.joc(13)).foregroundStyle(.white) } }
                    ForEach(Array(p.misiuni.enumerated()), id: \.offset) { _, m in RandMisiune(m: m) }
                }.padding(.horizontal, 10).padding(.bottom, 8)
            }.defaultScrollAnchor(Captura.jos ? .bottom : .top).focusable().focused($focus).onAppear { focus = true }
            HStack(spacing: 8) {
                Button { joc.apasa(); joc.inapoiAcasa() } label: { Image(systemName: "house.fill").font(.joc(18)).frame(width: 48, height: 46) }.buttonStyle(Apasat(culori: Cul.mov)).accessibilityLabel("Acasă")
                Button { joc.dinNou() } label: { Label("Din nou", systemImage: "arrow.clockwise").font(.joc(18)).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(Apasat(culori: Cul.verde)).principal()
            }.padding(.horizontal, 16).padding(.top, 5).padding(.bottom, 12).background(Cul.noapte.ignoresSafeArea())
        }.background(Cul.noapte.opacity(0.80).ignoresSafeArea()).ignoresSafeArea(edges: .bottom)
    }
}
struct Premiu: View {
    let r: Recompensa; var m: CGFloat = 13
    var body: some View { HStack(spacing: 6) { if r.aur > 0 { Suma(fel: .aur, n: r.aur, m: m) }; if r.diamante > 0 { Suma(fel: .diamant, n: r.diamante, m: m) }; if r.chei > 0 { Suma(fel: .cheie, n: r.chei, m: m) }; if r.fragmente > 0 { Suma(fel: .fragment, n: r.fragmente, m: m) } } }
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
                Image(systemName: semn).font(.joc(17)).frame(width: 24)
                VStack(alignment: .leading, spacing: 0) { Text(nume).font(.joc(14)).lineLimit(1).minimumScaleFactor(0.7); Text(detaliu).font(.joc(12, .bold)).opacity(0.85).lineLimit(1).minimumScaleFactor(0.7) }
                Spacer(minLength: 2); pret
            }.padding(.horizontal, 9).frame(minHeight: 46)
        }.buttonStyle(Apasat(culori: culori, raza: 14, adanc: 3))
    }
    private var semn: String { switch i { case .parte: "hammer.fill"; case .putere: "bolt.fill"; case .lumeNoua: "globe.europe.africa.fill"; case .rebirth: "sparkles" } }
    private var culori: [Color] { switch i { case .parte: Cul.portocaliu; case .putere: Cul.albastru; default: Cul.mov } }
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
        case .parte(_, _, let c): Suma(fel: .aur, n: c, m: 13)
        case .putere(_, let c, let f): VStack(alignment: .trailing, spacing: 1) { Suma(fel: .aur, n: c, m: 12); Suma(fel: .fragment, n: f, m: 12) }
        case .lumeNoua(_, let d), .rebirth(let d): Suma(fel: .diamant, n: d, m: 13)
        }
    }
}
struct RandMisiune: View {
    let m: Misiune
    var body: some View {
        Cartonas {
            VStack(alignment: .leading, spacing: 4) {
                HStack { Text(m.text).font(.joc(13)).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true); Spacer(); if m.gata { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green).font(.joc(15)) } else { Text("\(numar(m.progres))/\(numar(m.tinta))").font(.joc(12)).foregroundStyle(.white.opacity(0.8)).fixedSize() } }
                Bara(f: Double(m.progres) / Double(m.tinta))
            }
        }
    }
}
