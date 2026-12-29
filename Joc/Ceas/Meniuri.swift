import Regie
import RunnerCore
import SwiftUI
import WatchKit

/// Ecranul de pornire: personajul, banii, următorul obiectiv și butonul mare.
struct Acasa: View {
    let joc: Joc
    var body: some View {
        let p = joc.p, deConstruit = p.sePoateConstrui
        ZStack {
            UmbraSus()
            VStack(alignment: .leading, spacing: 3) {
                Capsula(p: p)
                Text(p.lume.nume).font(.lux(13)).foregroundStyle(.white).umbraText().padding(.leading, 10)
            }.padding(.leading, 18).padding(.top, 13).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            VStack(spacing: 7) {
                Obiectiv(p: p)
                HStack(spacing: 8) {
                    RotundLux(semn: "hammer.fill", bulina: deConstruit, nume: "Construiește") { joc.apasa(); joc.ecran = .cladiri }
                    Button { joc.start(.normal) } label: { Text("Aleargă").font(.lux(19, .bold)).lineLimit(1).minimumScaleFactor(0.8).padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(ButonAuriu()).principal()
                    RotundLux(semn: "square.grid.2x2.fill", bulina: !deConstruit && Meniu.areNoutati(p), nume: "Meniu") { joc.apasa(); joc.ecran = .meniu }
                }
            }.padding(.horizontal, 14).padding(.bottom, 14).frame(maxHeight: .infinity, alignment: .bottom)
        }.ignoresSafeArea().onAppear { joc.privire = .acasa }
    }
}
/// Un rând mic: ce poți face acum sau cât îți lipsește până la pasul următor.
struct Obiectiv: View {
    let p: Progres
    var body: some View {
        let x = date
        if let x {
            HStack(spacing: 5) {
                Text(x.text).font(.lux(13, .medium)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.85)
                Spacer(minLength: 2)
                Pret(fel: x.diamante ? .diamant : .aur, n: x.n, m: 13, culoare: x.gata ? Lux.gata : nil)
            }.padding(.horizontal, 11).frame(height: 25).background(Capsule().fill(Lux.panou.opacity(0.9)).overlay(Capsule().strokeBorder(Lux.contur, lineWidth: 1)))
        }
    }
    private var date: (text: String, n: Int, diamante: Bool, gata: Bool)? {
        for i in p.posibileAcum {
            switch i {
            case .parte(let f, let q, let c): return (Facilitate.toate[f].parti[q], c, false, true)
            case .lumeNoua(let l, let d): return (l.nume, d, true, true)
            case .rebirth(let d): return ("Rebirth", d, true, true)
            case .putere: continue
            }
        }
        return p.urmatoareaTinta.map { ("\($0.nume): mai ai", $0.lipsa, $0.diamante, false) }
    }
}
extension Progres {
    var sePoateConstrui: Bool { posibileAcum.contains { switch $0 { case .parte, .lumeNoua, .rebirth: true; default: false } } }
}

struct Meniu: View {
    let joc: Joc
    static func cufarGata(_ p: Progres) -> Bool { [Cufar.gratuit, .zilnic, .diamant].contains { p.poateDeschide($0, acum: Magazin.acum, zi: Magazin.zi) } }
    static func putereGata(_ p: Progres) -> Bool { p.posibileAcum.contains { if case .putere = $0 { true } else { false } } }
    static func areNoutati(_ p: Progres) -> Bool { cufarGata(p) || putereGata(p) }
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Meniu", inapoi: .acasa, bani: []) {
            // starea de pe plăci se schimbă singură: „în 3 h” ajunge la „Gata”
            TimelineView(.periodic(from: .now, by: 20)) { _ in
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 7), GridItem(.flexible())], spacing: 7) {
                    Placa("Construiește", "hammer.fill", .cladiri, p.sePoateConstrui, santier(p) ?? "\(Int(p.gata(p.lume) * 100))%")
                    Placa("Cufere", "shippingbox.fill", .cufere, Self.cufarGata(p), "în \(durata(max(1, p.urmatorulGratuit - Magazin.acum)))")
                    Placa("Misiuni", "checklist", .misiuni, false, "\(p.misiuni.filter(\.gata).count)/\(p.misiuni.count)")
                    Placa("Power-up", "bolt.fill", .puteri, Self.putereGata(p), "\(p.niveluri.reduce(0, +) - p.niveluri[Putere.scorDublu.rawValue])/40")
                    Placa("Personaje", "figure.run", .personaje, false, "\(p.personaje)/10")
                    Placa("Lumi", "globe.europe.africa.fill", .lumi, p.costLumeUrmatoare.map { $0 <= p.diamante } ?? false, "\(p.lumi)/10")
                    Placa("Provocări", "flag.checkered", .provocari, p.ziProvocare != Magazin.zi, "mâine")
                    Placa("Rebirth", "sparkles", .insigne, p.costRebirth.map { $0 <= p.diamante } ?? false, "x\(p.prestigiu + 1)")
                }
            }
            Button { joc.apasa(); joc.ecran = .setari } label: { Label("Setări", systemImage: "gearshape.fill").font(.lux(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(ButonDiscret(raza: 18))
        }
    }
    /// Cât mai durează până se termină prima lucrare.
    private func santier(_ p: Progres) -> String? {
        let t = p.santiere.joined().filter { $0 > Magazin.acum }.min()
        return t.map { "în \(durata($0 - Magazin.acum))" }
    }
    private func Placa(_ t: String, _ s: String, _ e: Ecran, _ gata: Bool, _ stare: String) -> some View {
        Button { joc.apasa(); joc.ecran = e } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 2) { Image(systemName: s).font(.lux(18)).frame(height: 22); Spacer(minLength: 2); Text(gata ? "Gata" : stare).font(.lux(13, gata ? .bold : .medium)).monospacedDigit().foregroundStyle(gata ? Lux.gata : Lux.stins).lineLimit(1) }
                Text(t).font(.lux(13)).lineLimit(1).fixedSize()
            }.padding(.horizontal, 7).frame(maxWidth: .infinity, alignment: .leading).frame(height: 64)
        }.buttonStyle(ButonDiscret(raza: 18)).accessibilityLabel("\(t), \(gata ? "gata" : stare)")
    }
}

/// Construcția: clădirea se vede sus, iar jos alegi partea. Coroana trece de la o parte la alta.
struct Cladiri: View {
    let joc: Joc
    @State private var ales = 0
    @State private var parte = 0
    @State private var roata = 0.0
    @FocusState private var focus: Bool
    private var lume: Lume { joc.lumePrivita ?? joc.p.lume }
    var body: some View {
        let p = joc.p, fs = Facilitate.din(lume), f = fs[min(ales, fs.count - 1)], q = min(parte, f.parti.count - 1)
        ZStack {
            UmbraSus()
            if fs.count > 1 {
                HStack { Sageata("chevron.left", ales > 0) { muta(ales - 1) }; Spacer(); Sageata("chevron.right", ales < fs.count - 1) { muta(ales + 1) } }.padding(.horizontal, 2).padding(.top, 74).frame(maxHeight: .infinity, alignment: .top)
            }
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    Inapoi(joc: joc, la: .acasa).padding(.top, -9)
                    VStack(alignment: .leading, spacing: 4) { Text(f.nume).font(.lux(13, .bold)).foregroundStyle(.white).umbraText().lineLimit(2).lineSpacing(-1).fixedSize(horizontal: false, vertical: true).frame(width: 90, alignment: .leading).frame(minHeight: 26).padding(.leading, 4); Capsula(p: p) }
                    Spacer(minLength: 0)
                }.padding(.leading, 6).padding(.top, 13)
                Spacer()
                if let c = p.costLumeUrmatoare, lume.rawValue == p.lumi - 1 { LumeaUrmatoare(joc: joc, cost: c) } else { panou(p, f, q) }
            }
        }
        .contentShape(Rectangle())
        .focusable().focused($focus).digitalCrownRotation($roata, from: 0, through: Double(f.parti.count - 1), by: 1, sensitivity: .low, isContinuous: false)
        .onChange(of: roata) { _, v in let n = Int(v.rounded()); if n != parte { parte = n; arata() } }
        .gesture(DragGesture(minimumDistance: 14).onEnded { g in if abs(g.translation.width) > abs(g.translation.height) { alege(parte + (g.translation.width < 0 ? 1 : -1), f) } })
        .ignoresSafeArea()
        .onAppear { focus = true; ales = Captura.facilitate ?? primaNeterminata(p, fs); parte = Captura.parte ?? ceaMaiIeftina(p, fs[ales]); roata = Double(parte); arata() }
    }
    private func primaNeterminata(_ p: Progres, _ f: [Facilitate]) -> Int { f.firstIndex { !p.terminata($0) } ?? 0 }
    private func ceaMaiIeftina(_ p: Progres, _ f: Facilitate) -> Int { f.parti.indices.compactMap { i in p.costParte(f, i).map { (i, $0) } }.min { $0.1 < $1.1 }?.0 ?? 0 }
    private func arata() { joc.privire = Facilitate.din(lume).count > ales ? .parte(ales, parte) : .facilitate(0) }
    private func muta(_ i: Int) { joc.apasa(); ales = i; parte = 0; roata = 0; joc.privire = .facilitate(i) }
    private func alege(_ i: Int, _ f: Facilitate) { guard f.parti.indices.contains(i) else { return }; joc.apasa(); parte = i; roata = Double(i); arata() }
    private func Sageata(_ s: String, _ da: Bool, _ f: @escaping () -> Void) -> some View { Button(action: f) { Image(systemName: s).font(.lux(17, .bold)).foregroundStyle(.white.opacity(da ? 1 : 0.2)).umbraText().frame(width: 44, height: 44).contentShape(Rectangle()) }.buttonStyle(.plain).disabled(!da).padding(.vertical, -4) }

    private func panou(_ p: Progres, _ f: Facilitate, _ q: Int) -> some View {
        let n = p.cladiri[f.id][q]
        return VStack(spacing: 4) {
            HStack(spacing: 0) {
                Sageata("chevron.left", q > 0) { alege(q - 1, f) }
                VStack(spacing: 4) { Text(f.parti[q]).font(.lux(15, .bold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.87); TrepteLux(n: n).frame(width: 84) }.frame(maxWidth: .infinity)
                Sageata("chevron.right", q < f.parti.count - 1) { alege(q + 1, f) }
            }
            if p.seLucreaza(f, q) {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    let rest = max(0, p.santiere[f.id][q] - Magazin.acum)
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 0) { Text("Se lucrează").font(.lux(13, .medium)).foregroundStyle(Lux.stins); Text(rest > 0 ? durata(rest) : "gata!").font(.lux(16, .bold)).monospacedDigit().foregroundStyle(rest > 0 ? Lux.text : Lux.gata) }.frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 4)
                        Button { joc.grabeste(f, q) } label: { HStack(spacing: 5) { Text("Acum").font(.lux(15)); Pret(fel: .diamant, n: Economie.costGrabire(secunde: rest), culoare: Lux.peAuriu) }.frame(width: 100, height: 44) }.buttonStyle(ButonAuriu(raza: 22)).principal()
                    }
                }
            } else if let c = p.costParte(f, q), let d = p.costPremium(f, q) {
                let t = Economie.durataParte(f, nivel: n), are = p.aur >= c, areD = p.diamante >= d
                HStack(spacing: 7) {
                    // un singur buton auriu: aurul dacă ajunge, altfel diamantele
                    let auriu = VStack(spacing: -1) { Pret(fel: .aur, n: c, m: 16, lipsa: !are, culoare: are ? Lux.peAuriu : nil); if t > 0 { Text(durata(t)).font(.lux(13, .medium)).opacity(0.75) } }.frame(maxWidth: .infinity).frame(height: 44)
                    let peLoc = VStack(spacing: -1) { Pret(fel: .diamant, n: d, lipsa: !areD, culoare: !are && areD ? Lux.peAuriu : nil); Text("pe loc").font(.lux(13, .medium)).opacity(0.75) }.frame(width: 68, height: 44)
                    if are { Button { joc.ridicaParte(f, q) } label: { auriu }.buttonStyle(ButonAuriu(raza: 22)).principal().accessibilityLabel("Construiește pentru \(c) aur") } else { Button { joc.ridicaParte(f, q) } label: { auriu }.buttonStyle(ButonDiscret(raza: 22)).accessibilityLabel("Îți lipsesc \(c - p.aur) aur") }
                    if !are, areD { Button { joc.ridicaPremium(f, q) } label: { peLoc }.buttonStyle(ButonAuriu(raza: 22)).principal().accessibilityLabel("Construiește pe loc pentru \(d) diamante") } else { Button { joc.ridicaPremium(f, q) } label: { peLoc }.buttonStyle(ButonDiscret(raza: 22)).accessibilityLabel("Construiește pe loc pentru \(d) diamante") }
                }
            } else if let b = p.asteapta(f, q) {
                Button { alege(b, f) } label: { Text("Mai întâi: \(f.parti[b])").font(.lux(14)).lineLimit(1).minimumScaleFactor(0.9).padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(ButonDiscret(raza: 22)).principal()
            } else { Label("La maximum", systemImage: "checkmark.seal.fill").font(.lux(15)).foregroundStyle(Lux.gata).frame(height: 44) }
        }
        .padding(.horizontal, 12).padding(.top, 3).padding(.bottom, 12).background(FundPanou())
    }
}
/// Fundalul panourilor de jos: opac, cu un contur fin sus.
struct FundPanou: View {
    var body: some View { UnevenRoundedRectangle(topLeadingRadius: 22, topTrailingRadius: 22, style: .continuous).fill(Lux.panou).overlay(alignment: .top) { UnevenRoundedRectangle(topLeadingRadius: 22, topTrailingRadius: 22, style: .continuous).strokeBorder(Lux.contur, lineWidth: 1) }.ignoresSafeArea() }
}
/// Totul e la maximum: se poate trece în lumea următoare.
struct LumeaUrmatoare: View {
    let joc: Joc, cost: Int
    var body: some View {
        let l = Lume(rawValue: joc.p.lumi)!, are = joc.p.diamante >= cost
        let eticheta = HStack(spacing: 8) { Text(l.nume).font(.lux(16, .bold)).lineLimit(1).minimumScaleFactor(0.82); Pret(fel: .diamant, n: cost, m: 15, lipsa: !are, culoare: are ? Lux.peAuriu : nil) }.padding(.horizontal, 10).frame(maxWidth: .infinity).frame(height: 44)
        VStack(spacing: 5) {
            Text(are ? "Totul e gata. Mergi mai departe:" : "Mai ai nevoie de \(cost - joc.p.diamante) diamante").font(.lux(13, .medium)).foregroundStyle(are ? Lux.gata : Lux.stins).lineLimit(1).minimumScaleFactor(0.95)
            if are { Button { joc.deschideLumea() } label: { eticheta }.buttonStyle(ButonAuriu(raza: 22)).principal() } else { Button { joc.deschideLumea() } label: { eticheta }.buttonStyle(ButonDiscret(raza: 22)) }
        }.padding(.horizontal, 12).padding(.top, 9).padding(.bottom, 12).frame(maxWidth: .infinity).background(FundPanou())
    }
}

/// Personajele: se văd întregi în 3D, iar jos alegi costumul. Costumul se probează pe loc, înainte de cumpărare.
struct Personaje: View {
    let joc: Joc
    @State private var i = 0
    @State private var c = 0
    @State private var roata = 0.0
    @FocusState private var focus: Bool
    var body: some View {
        let p = joc.p, x = Personaj.toate[i], liber = i < p.personaje, are = liber && p.costume[i][c]
        ZStack {
            HStack { Sag("chevron.left", i > 0, 22) { muta(i - 1) }; Spacer(); Sag("chevron.right", i < 9, 22) { muta(i + 1) } }.padding(.horizontal, 2).padding(.top, 82).frame(maxHeight: .infinity, alignment: .top)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 7) { Inapoi(joc: joc, la: .meniu); Text(x.nume).font(.lux(17, .bold)).foregroundStyle(.white).umbraText(); Pret(fel: .diamant, n: p.diamante, m: 13).umbraText() }
                Text(Avantaj(rawValue: i)!.text).font(.lux(13, .medium)).foregroundStyle(.white).umbraText().lineLimit(1).minimumScaleFactor(0.9).frame(maxWidth: .infinity)
            }.padding(.leading, 6).padding(.trailing, 6).padding(.top, 4).frame(maxHeight: .infinity, alignment: .top)
            VStack(spacing: 4) {
                HStack(spacing: 0) {
                    Sag("chevron.left", c > 0, 17) { probeaza(c - 1) }
                    VStack(spacing: 5) {
                        Text(Personaj.costume[i][c]).font(.lux(15, .bold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.87)
                        HStack(spacing: 5) { ForEach(0..<4, id: \.self) { k in Capsule().fill(p.costume[i][k] && liber ? Lux.aur : .white.opacity(k == c ? 0.9 : 0.25)).frame(width: k == c ? 16 : 6, height: 5) } }
                    }.frame(maxWidth: .infinity)
                    Sag("chevron.right", c < 3, 17) { probeaza(c + 1) }
                }
                actiune(p, liber, are)
            }.padding(.horizontal, 12).padding(.top, 3).padding(.bottom, 12).background(FundPanou()).frame(maxHeight: .infinity, alignment: .bottom)
        }
        .contentShape(Rectangle()).ignoresSafeArea()
        .focusable().focused($focus).digitalCrownRotation($roata, from: 0, through: 9, by: 1, sensitivity: .low, isContinuous: false)
        .onChange(of: roata) { _, v in let n = Int(v.rounded()); if n != i { muta(n) } }
        .gesture(DragGesture(minimumDistance: 14).onEnded { g in if abs(g.translation.width) > abs(g.translation.height) { muta(i + (g.translation.width < 0 ? 1 : -1)) } })
        .onAppear { focus = true; i = p.personaj; c = Captura.proba ?? p.costumAles[i]; roata = Double(i); if Captura.proba == nil { joc.privire = .personaj } else { arata() } }
    }
    @ViewBuilder private func actiune(_ p: Progres, _ liber: Bool, _ are: Bool) -> some View {
        let cost = Economie.costCostum[c], blocat = c == 3 && !p.legendare
        if !liber { Label("Vine cu \(Lume(rawValue: i)!.nume)", systemImage: "lock.fill").font(.lux(14)).foregroundStyle(Lux.stins).lineLimit(1).minimumScaleFactor(0.93).frame(height: 44) }
        else if are, p.personaj == i, p.costumAles[i] == c { Label("Îl porți", systemImage: "checkmark.circle.fill").font(.lux(15)).foregroundStyle(Lux.gata).frame(height: 44) }
        else if are { Button { joc.alege(personaj: i, costum: c) } label: { Text("Alege").font(.lux(16, .bold)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(ButonAuriu(raza: 22)).principal() }
        else if blocat { Label("După lumea 10", systemImage: "lock.fill").font(.lux(14)).foregroundStyle(Lux.stins).frame(height: 44) }
        else {
            let ajunge = p.diamante >= cost
            Button { joc.alege(personaj: i, costum: c) } label: { HStack(spacing: 7) { Text("Cumpără").font(.lux(16, .bold)); Pret(fel: .diamant, n: cost, m: 15, lipsa: !ajunge, culoare: ajunge ? Lux.peAuriu : nil) }.frame(maxWidth: .infinity).frame(height: 44) }.buton(auriu: ajunge)
        }
    }
    private func arata() { joc.privit = (i, c); joc.privire = .personaj }
    private func probeaza(_ k: Int) { joc.apasa(); c = k; arata() }
    private func muta(_ n: Int) { guard (0..<10).contains(n) else { return }; joc.apasa(); i = n; c = joc.p.costumAles[n]; roata = Double(n); arata() }
    private func Sag(_ s: String, _ da: Bool, _ m: CGFloat, _ f: @escaping () -> Void) -> some View { Button(action: f) { Image(systemName: s).font(.lux(m, .bold)).foregroundStyle(.white.opacity(da ? 1 : 0.2)).umbraText().frame(width: 44, height: 44).contentShape(Rectangle()) }.buttonStyle(.plain).disabled(!da).padding(.vertical, -4) }
}

/// Lumea curentă are contur auriu, cele deschise arată cât sunt construite, cele blocate sunt stinse.
struct Lumi: View {
    let joc: Joc
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Lumi", bani: []) {
            if let c = p.costLumeUrmatoare { LumeaUrmatoare(joc: joc, cost: c).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)) }
            ForEach(Lume.allCases, id: \.self) { l in
                let liber = l.rawValue < p.lumi, aici = p.lume == l, g = p.gata(l)
                Button { if liber { joc.alege(lume: l); joc.ecran = .acasa } else { joc.refuza() } } label: {
                    Cartonas(ales: aici) {
                        VStack(alignment: .leading, spacing: 6) {
                            if Grafica.pornite.contains(.diorame) { Image("lume_\(l.rawValue)").resizable().interpolation(.high).aspectRatio(368 / 148, contentMode: .fit).frame(maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous)) }
                            HStack(spacing: 5) {
                                Text(l.nume).font(.lux(15, .bold)).lineLimit(1).minimumScaleFactor(0.87); Spacer(minLength: 2)
                                if aici { Text("Aici").font(.lux(13, .bold)).foregroundStyle(Lux.aur) } else { Image(systemName: liber ? "chevron.right" : "lock.fill").font(.lux(13)).foregroundStyle(Lux.stins) }
                            }
                            if liber {
                                Bara(f: g)
                                HStack { Text(g >= 1 ? "Gata" : "\(Int(g * 100))%").foregroundStyle(g >= 1 ? Lux.gata : Lux.stins); Spacer(); Text("aur x\(String(format: "%.1f", p.inmultireAur(l)).replacingOccurrences(of: ".", with: ","))").foregroundStyle(Lux.stins) }.font(.lux(13, .medium))
                            }
                        }.foregroundStyle(Lux.text)
                    }.opacity(liber ? 1 : 0.5)
                }.buttonStyle(Apasare()).accessibilityLabel("\(l.nume), \(aici ? "lumea curentă" : liber ? "deschisă" : "blocată")")
            }
        }
    }
}

struct Puteri: View {
    let joc: Joc
    @State private var deschis: Putere?
    var body: some View {
        let p = joc.p, prima = Putere.allCases.first { gata($0, p) }
        Pagina(joc: joc, titlu: "Power-up", bani: [.aur, .fragment]) {
            ForEach(Putere.allCases, id: \.self) { q in
                let n = p.niveluri[q.rawValue], d = Reglaje.durata(q, nivel: n), c = Economie.costPutere(q, nivel: n)
                Cartonas {
                    VStack(alignment: .leading, spacing: 7) {
                        TitluDetalii(titlu: q.nume, deschis: deschis == q) { joc.apasa(); deschis = deschis == q ? nil : q } langa: { if Grafica.pornite.contains(.pictograme) { Desen(q.desen, 30) } }
                        if deschis == q { Nota(Self.ce[q.rawValue] + ". Ține \(secunde(d)) s" + (c == nil ? "." : ", apoi \(secunde(Reglaje.durata(q, nivel: n + 1))) s. Fragmentele se găsesc în cufere.")) }
                        if let c {
                            TrepteLux(n: n, din: 10)
                            let auriu = q == prima
                            Button { joc.putere(q) } label: { HStack(spacing: 10) { Pret(fel: .aur, n: c.aur, m: 15, lipsa: p.aur < c.aur, culoare: auriu ? Lux.peAuriu : nil); Pret(fel: .fragment, n: c.fragmente, m: 15, lipsa: p.fragmente < c.fragmente, culoare: auriu ? Lux.peAuriu : nil) }.frame(maxWidth: .infinity).frame(height: 44) }.buton(auriu: auriu).accessibilityLabel("Îmbunătățește \(q.nume)")
                        } else { Text(q == .scorDublu ? "Ține mereu \(secunde(d)) s" : "La maximum").font(.lux(13)).foregroundStyle(q == .scorDublu ? Lux.stins : Lux.gata) }
                    }
                }
            }
        }
    }
    private func gata(_ q: Putere, _ p: Progres) -> Bool { Economie.costPutere(q, nivel: p.niveluri[q.rawValue]).map { p.aur >= $0.aur && p.fragmente >= $0.fragmente } ?? false }
    private func secunde(_ d: Double) -> String { String(format: d == d.rounded() ? "%.0f" : "%.1f", d).replacingOccurrences(of: ".", with: ",") }
    static let ce = ["Trage aurul de pe toate benzile", "Te salvează de un impact", "Aurul valorează dublu", "Zbori peste tot și strângi aur din cer", "Scorul crește de două ori mai repede"]
}

/// Ce a ieșit din cufăr: se scutură o clipă, se deschide, apoi apar premiile. Imagini gata randate, fără efecte pe fiecare cadru.
struct CufarDeschis: View {
    let r: Recompensa, c: Cufar, gata: () -> Void
    @State private var deschis = false
    @State private var scutura = false
    @Environment(\.accessibilityReduceMotion) private var linistit
    private var animat: Bool { Grafica.pornite.contains(.cufar) }
    var body: some View {
        VStack(spacing: 7) {
            ZStack {
                if animat { Circle().fill(RadialGradient(colors: [Lux.aur.opacity(0.55), .clear], center: .center, startRadius: 4, endRadius: 66)).frame(width: 132, height: 132).scaleEffect(deschis ? 1 : 0.2).opacity(deschis ? 1 : 0).padding(-24) }
                if Grafica.pornite.contains(.pictograme) {
                    Desen(c.desen + "_deschis", 84).opacity(deschis ? 1 : 0).scaleEffect(deschis ? 1 : 0.8)
                    Desen(c.desen, 74).rotationEffect(.degrees(scutura ? 5 : -5), anchor: .bottom).opacity(deschis ? 0 : 1)
                } else { Image(systemName: "shippingbox.fill").font(.system(size: 54)).foregroundStyle(Lux.auriu) }
            }.frame(height: 80)
            Group {
                Text("Ai găsit").font(.lux(17, .bold)).foregroundStyle(.white)
                // aurul singur, restul pe un rând: încap toate patru premiile și butonul
                if r.aur > 0 { Pret(fel: .aur, n: r.aur, m: 23, plus: true) }
                if r.diamante + r.chei + r.fragmente > 0 {
                    HStack(spacing: 10) { if r.diamante > 0 { Pret(fel: .diamant, n: r.diamante, m: 17, plus: true) }; if r.chei > 0 { Pret(fel: .cheie, n: r.chei, m: 17, plus: true) }; if r.fragmente > 0 { Pret(fel: .fragment, n: r.fragmente, m: 17, plus: true) } }
                }
            }.opacity(deschis ? 1 : 0).offset(y: deschis ? 0 : 10)
            Button(action: gata) { Text("Super!").font(.lux(16, .bold)).frame(width: 140, height: 44) }.buttonStyle(ButonAuriu()).principal().padding(.top, 3)
        }.padding(.top, 8).padding(.bottom, 12).frame(maxWidth: .infinity, maxHeight: .infinity).background(Lux.fundal).ignoresSafeArea()
        .task {
            guard animat, !linistit else { deschis = true; return }
            withAnimation(.easeInOut(duration: 0.09).repeatCount(5, autoreverses: true)) { scutura = true }
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation(.spring(duration: 0.4, bounce: 0.4)) { deschis = true }
        }
    }
}
struct Cufere: View {
    let joc: Joc
    @State private var castig: (Recompensa, Cufar)?
    @State private var deschis: Cufar?
    var body: some View {
        let p = joc.p
        ZStack {
            Pagina(joc: joc, titlu: "Cufere", bani: [.diamant, .cheie]) {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    let toate = [Cufar.gratuit, .zilnic, .diamant], primul = toate.first { p.poateDeschide($0, acum: Magazin.acum, zi: Magazin.zi) }
                    VStack(spacing: 8) {
                        ForEach(toate, id: \.self) { c in
                            let da = p.poateDeschide(c, acum: Magazin.acum, zi: Magazin.zi)
                            Cartonas {
                                VStack(alignment: .leading, spacing: 7) {
                                    TitluDetalii(titlu: c.nume, deschis: deschis == c) { joc.apasa(); deschis = deschis == c ? nil : c } langa: { if Grafica.pornite.contains(.pictograme) { Desen(c.desen, 32) } else { Image(systemName: "shippingbox.fill").font(.lux(17)).foregroundStyle(c == .diamant ? Lux.diamant : Lux.aur) } }
                                    if deschis == c { Nota(c.sanse) }
                                    Button { castig = joc.deschide(c).map { ($0, c) } } label: { eticheta(c, da, p, c == primul).font(.lux(15, .bold)).frame(maxWidth: .infinity).frame(height: 44) }.buton(auriu: c == primul)
                                }
                            }
                        }
                    }
                }
            }
            if let (r, c) = castig {
                CufarDeschis(r: r, c: c) { joc.apasa(); castig = nil }.transition(.scale(scale: 0.7).combined(with: .opacity))
            }
        }.animation(.spring(duration: 0.3), value: castig?.0)
        .task { while Captura.cufar > 0, !Task.isCancelled { castig = (Recompensa(aur: 48_600, diamante: 12, chei: 1, fragmente: 14), .zilnic); if Captura.cufar == 2 { return }; try? await Task.sleep(for: .seconds(2)); castig = nil; try? await Task.sleep(for: .seconds(0.6)) } }
    }
    @ViewBuilder private func eticheta(_ c: Cufar, _ da: Bool, _ p: Progres, _ auriu: Bool) -> some View {
        switch c {
        case .diamant: HStack(spacing: 7) { Text("Deschide"); Pret(fel: .cheie, n: Cufar.cheiPentruDiamant, m: 15, lipsa: !da, culoare: auriu ? Lux.peAuriu : nil) }
        case .gratuit: Text(da ? "Deschide" : "în \(durata(p.urmatorulGratuit - Magazin.acum))").monospacedDigit()
        default: Text(da ? "Deschide" : "Revino mâine")
        }
    }
}

struct Misiuni: View {
    let joc: Joc
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Misiuni", bani: []) {
            ForEach(Array(p.misiuni.enumerated()), id: \.offset) { _, m in RandMisiune(m: m) }
            Nota(p.seturi + 1 < Economie.multiplicatorMaxim ? "Toate trei gata: +1 la scor, aur, diamante și o cheie." : "Toate trei gata: aur, diamante și o cheie.").multilineTextAlignment(.center)
            Cartonas {
                VStack(spacing: 5) {
                    Rand("Înmulțitor", "x\(String(format: "%.2f", p.multiplicator).replacingOccurrences(of: ".", with: ","))", Lux.aur)
                    Rand("Record", "\(numar(p.recordScor))"); Rand("Cea mai lungă", "\(numar(p.recordMetri)) m"); Rand("Curse", numar(p.curse)); Rand("În total", "\(numar(p.total[Contor.metri.rawValue])) m"); Rand("Șefi învinși", numar(p.total[Contor.sefi.rawValue]))
                }
            }
        }
    }
    private func Rand(_ a: String, _ b: String, _ c: Color = Lux.text) -> some View { HStack { Text(a).font(.lux(13, .medium)).foregroundStyle(Lux.stins); Spacer(minLength: 2); Text(b).font(.lux(14, .bold)).monospacedDigit().foregroundStyle(c) }.lineLimit(1) }
}

struct Provocari: View {
    let joc: Joc
    @State private var deschis = -1
    var body: some View {
        let p = joc.p, facut = p.ziProvocare == Magazin.zi, m = p.recordContratimp[p.lume.rawValue]
        Pagina(joc: joc, titlu: "Provocări", bani: []) {
            Cartonas {
                VStack(alignment: .leading, spacing: 8) {
                    TitluDetalii(titlu: "Provocarea zilei", deschis: deschis == 0) { arata(0) } langa: { EmptyView() }
                    if deschis == 0 { Nota("Același traseu toată ziua. Premiul vine la \(Progres.tintaProvocare) m.") }
                    if facut { Label("Premiul de azi e luat", systemImage: "checkmark.circle.fill").font(.lux(13)).foregroundStyle(Lux.gata) } else { Premiu(r: Recompensa(aur: Int(200 * p.inmultireAur(p.lume)), diamante: 4, chei: 1), m: 15) }
                    Button { joc.start(.zilnic) } label: { Text("Aleargă \(Progres.tintaProvocare) m").font(.lux(16, .bold)).frame(maxWidth: .infinity).frame(height: 44) }.buton(auriu: !facut).principal()
                }
            }
            Cartonas {
                VStack(alignment: .leading, spacing: 8) {
                    TitluDetalii(titlu: "Contra timp", deschis: deschis == 1) { arata(1) } langa: { EmptyView() }
                    if deschis == 1 { Nota("90 de secunde în \(p.lume.nume). Cât de departe ajungi?" + (m > 0 ? " Recordul tău: \(numar(m)) m." : "")) }
                    HStack(spacing: 4) { ForEach(0..<3, id: \.self) { i in VStack(spacing: 2) { Image(systemName: m >= Progres.medalii[i] ? "medal.fill" : "medal").foregroundStyle(m >= Progres.medalii[i] ? [Color(red: 0.85, green: 0.55, blue: 0.3), Color(white: 0.85), Lux.aur][i] : Lux.stins).font(.lux(18)); Text("\(numar(Progres.medalii[i])) m").font(.lux(13, .medium)).foregroundStyle(Lux.stins).lineLimit(1) }.frame(maxWidth: .infinity) } }
                    Button { joc.start(.contratimp) } label: { Text("Aleargă 90 s").font(.lux(16, .bold)).frame(maxWidth: .infinity).frame(height: 44) }.buton(auriu: facut)
                }
            }
        }
    }
    private func arata(_ i: Int) { joc.apasa(); deschis = deschis == i ? -1 : i }
}

/// Insigna de rebirth, desenată din forma, culoarea și stelele ei.
struct DesenInsigna: View {
    let i: Insigna; var m: CGFloat = 54
    static let forme = ["shield.fill", "hexagon.fill", "seal.fill", "octagon.fill", "diamond.fill", "circle.fill"], semne = ["pawprint.fill", "leaf.fill", "crown.fill", "heart.fill", "bolt.fill", "star.fill"]
    var body: some View {
        let c = Color(hue: Double(i.culoare) / 12, saturation: 0.75, brightness: 0.95)
        VStack(spacing: 1) {
            ZStack { Image(systemName: Self.forme[i.forma]).font(.system(size: m)).foregroundStyle(LinearGradient(colors: [.white, c, c.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)); Image(systemName: Self.semne[(i.forma + i.culoare) % 6]).font(.system(size: m * 0.38, weight: .black)).foregroundStyle(.white).shadow(radius: 1) }.frame(width: m * 1.15, height: m * 1.1)
            HStack(spacing: 1) { ForEach(0..<min(5, i.stele), id: \.self) { _ in Image(systemName: "star.fill").font(.system(size: m * 0.16)).foregroundStyle(Lux.aur) } }
        }
    }
}
struct Insigne: View {
    let joc: Joc
    @State private var sigur = false
    @State private var deschis = false
    var body: some View {
        let p = joc.p, urm = Insigna(p.prestigiu + 1)
        Pagina(joc: joc, titlu: "Rebirth", bani: [.diamant]) {
            Cartonas {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 9) { DesenInsigna(i: urm, m: 38); VStack(alignment: .leading, spacing: 0) { Text("Aur x\(p.prestigiu + 2)").font(.lux(20, .bold)).foregroundStyle(Lux.aur); Text("acum x\(p.prestigiu + 1)").font(.lux(13, .medium)).foregroundStyle(Lux.stins) }; Spacer(minLength: 0) }
                    if let c = p.costRebirth {
                        let ajunge = p.diamante >= c, l = HStack(spacing: 7) { Text(sigur ? "Sigur? Apasă iar" : "Rebirth").font(.lux(16, .bold)); if !sigur { Pret(fel: .diamant, n: c, m: 15, lipsa: !ajunge, culoare: ajunge ? Lux.peAuriu : nil) } }.frame(maxWidth: .infinity).frame(height: 44)
                        if sigur { Button { joc.rebirth(); sigur = false } label: { l }.buttonStyle(ButonPericol()) } else { Button { if ajunge { joc.apasa(); sigur = true } else { joc.refuza() } } label: { l }.buton(auriu: ajunge) }
                    } else { Nota("Construiește totul în cele 10 lumi. Costă \(Economie.costRebirth(p.prestigiu)) de diamante.") }
                    TitluDetalii(titlu: "Ce se întâmplă", deschis: deschis) { joc.apasa(); deschis.toggle() } langa: { EmptyView() }
                    if deschis { Nota("O iei de la prima lume, cu mai mult aur pentru totdeauna. Păstrezi personajele, costumele, power-up-urile, diamantele rămase și misiunile. Primești insigna „\(urm.nume)”.") }
                }
            }
            if p.prestigiu > 0 {
                Text("Insignele tale").font(.lux(15, .bold)).foregroundStyle(.white).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 5).padding(.top, 3)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) { ForEach(Array(p.insigne.enumerated().reversed()), id: \.offset) { _, i in VStack(spacing: 3) { DesenInsigna(i: i, m: 40); Text(i.nume).font(.lux(13, .medium)).foregroundStyle(Lux.stins).multilineTextAlignment(.center) } } }
            }
        }
    }
}
struct InsignaPrimita: View {
    let joc: Joc, i: Insigna
    @State private var mare = false
    var body: some View {
        VStack(spacing: 5) {
            DesenInsigna(i: i, m: 62).scaleEffect(mare ? 1 : 0.2).rotationEffect(.degrees(mare ? 0 : -200))
            Text(i.nume).font(.lux(15)).foregroundStyle(Lux.stins)
            Text("Aur x\(joc.p.prestigiu + 1)").font(.lux(26, .bold)).foregroundStyle(Lux.aur)
            Button { joc.inchideInsigna(); joc.ecran = .acasa } label: { Text("Mai departe").font(.lux(16, .bold)).frame(width: 160, height: 44) }.buttonStyle(ButonAuriu()).principal().padding(.top, 3)
        }.padding(.top, 30).frame(maxWidth: .infinity, maxHeight: .infinity).background(Lux.fundal).ignoresSafeArea().onAppear { withAnimation(.spring(duration: 0.8, bounce: 0.45)) { mare = true } }
    }
}

struct Setari: View {
    let joc: Joc
    var body: some View {
        let s = joc.p.setari
        Pagina(joc: joc, titlu: "Setări", bani: []) {
            Comutator("Sunete", "speaker.wave.2.fill", s.sunet) { $0.sunet.toggle() }
            Comutator("Muzică", "music.note", s.muzica) { $0.muzica.toggle() }
            Comutator("Vibrații", "applewatch.radiowaves.left.and.right", s.vibratii) { $0.vibratii.toggle() }
            Comutator("Coroana schimbă banda", "digitalcrown.horizontal.arrow.clockwise.fill", s.coroana) { $0.coroana.toggle() }
            Button { joc.apasa(); joc.magazin.schimba { $0.setari.calitate = $0.setari.calitate.map { $0 == 2 ? nil : $0 + 1 } ?? 0 } } label: { Rand("Grafică", "sparkles.tv.fill") { Text(s.calitate.map { Self.trepte[$0] } ?? "Auto: \(Self.trepte[s.calitateMasurata ?? 1])").font(.lux(13)).foregroundStyle(Lux.aur) } }.buttonStyle(Apasare())
            Button { joc.apasa(); joc.ecran = .test } label: { Rand("Test performanță", "speedometer") { Sageata() } }.buttonStyle(Apasare())
            Button { joc.start(.tutorial) } label: { Rand("Reia tutorialul", "graduationcap.fill") { Sageata() } }.buttonStyle(Apasare())
            Cartonas { VStack(alignment: .leading, spacing: 3) { Text("Semnătura aplicației").font(.lux(14)).foregroundStyle(.white); Nota(Semnatura.text) } }
            Nota("Zori \(Semnatura.versiune)")
        }
    }
    static let trepte = ["Echilibrat", "Înalt", "Ultra"]
    private struct Sageata: View { var body: some View { Image(systemName: "chevron.right").font(.lux(13)).foregroundStyle(Lux.stins) } }
    private func Rand<V: View>(_ t: String, _ i: String, @ViewBuilder _ v: () -> V) -> some View {
        Cartonas { HStack(spacing: 7) { Image(systemName: i).font(.lux(15)).foregroundStyle(Lux.stins).frame(width: 22); Text(t).font(.lux(14)).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 2); v() }.frame(minHeight: 26) }
    }
    private func Comutator(_ t: String, _ i: String, _ pornit: Bool, _ f: @escaping (inout Progres.Setari) -> Void) -> some View {
        Button { joc.magazin.schimba { f(&$0.setari) }; joc.aplicaSetari(); joc.apasa() } label: { Rand(t, i) { Capsule().fill(pornit ? Lux.gata : .white.opacity(0.2)).frame(width: 36, height: 22).overlay(alignment: pornit ? .trailing : .leading) { Circle().fill(.white).padding(2) } } }.buttonStyle(Apasare()).accessibilityValue(pornit ? "pornit" : "oprit")
    }
}
