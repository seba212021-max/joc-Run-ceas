import RunnerCore
import SwiftUI
import WatchKit

/// Ecranul de pornire: personajul, banii, următorul obiectiv și butonul mare.
struct Acasa: View {
    let joc: Joc
    var body: some View {
        let p = joc.p, deConstruit = p.sePoateConstrui
        ZStack {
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
struct Rotund: View {
    let semn: String, culori: [Color], bulina: Bool, nume: String, f: () -> Void
    @Environment(\.jocul) private var joc
    var body: some View {
        Button { joc?.apasa(); f() } label: { Image(systemName: semn).font(.joc(18)).frame(width: 46, height: 46) }.buttonStyle(Apasat(culori: culori, raza: 23))
            .overlay(alignment: .topTrailing) { if bulina { Circle().fill(.red).overlay(Circle().strokeBorder(.white, lineWidth: 1.5)).frame(width: 13, height: 13) } }.accessibilityLabel(nume)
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
        Pagina(joc: joc, titlu: "Meniu", inapoi: .acasa) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                Placa("Construiește", "hammer.fill", Cul.portocaliu, .cladiri, p.sePoateConstrui); Placa("Personaje", "figure.run", Cul.albastru, .personaje, false)
                Placa("Lumi", "globe.europe.africa.fill", Cul.verde, .lumi, p.costLumeUrmatoare.map { $0 <= p.diamante } ?? false); Placa("Power-up", "bolt.fill", Cul.cyan, .puteri, Self.putereGata(p))
                Placa("Cufere", "shippingbox.fill", Cul.portocaliu, .cufere, Self.cufarGata(p)); Placa("Misiuni", "checklist", Cul.mov, .misiuni, false)
                Placa("Provocări", "flag.checkered", Cul.rosu, .provocari, p.ziProvocare != Magazin.zi && p.curse > 0); Placa("Rebirth", "sparkles", Cul.mov, .insigne, p.costRebirth.map { $0 <= p.diamante } ?? false)
            }
            Button { joc.apasa(); joc.ecran = .setari } label: { Label("Setări", systemImage: "gearshape.fill").font(.joc(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: Cul.gri))
        }
    }
    private func Placa(_ t: String, _ s: String, _ c: [Color], _ e: Ecran, _ bulina: Bool) -> some View {
        Button { joc.apasa(); joc.ecran = e } label: { VStack(spacing: 3) { Image(systemName: s).font(.joc(21)).frame(height: 25); Text(t).font(.joc(13)).lineLimit(1).minimumScaleFactor(0.7) }.padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: 62) }.buttonStyle(Apasat(culori: c))
            .overlay(alignment: .topTrailing) { if bulina { Circle().fill(.red).overlay(Circle().strokeBorder(.white, lineWidth: 1.5)).frame(width: 13, height: 13).offset(x: 2, y: -2) } }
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
            if fs.count > 1 {
                HStack { Sageata("chevron.left", ales > 0) { muta(ales - 1) }; Spacer(); Sageata("chevron.right", ales < fs.count - 1) { muta(ales + 1) } }.padding(.horizontal, 2).padding(.top, 74).frame(maxHeight: .infinity, alignment: .top)
            }
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 0) {
                    Inapoi(joc: joc, la: .acasa).padding(.top, -9)
                    VStack(alignment: .leading, spacing: 4) { Text(f.nume).font(.lux(14, .bold)).foregroundStyle(.white).umbraText().lineLimit(1).minimumScaleFactor(0.93).padding(.leading, 5).frame(width: 107, height: 26, alignment: .leading); Capsula(p: p) }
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
    private func Sageata(_ s: String, _ da: Bool, _ f: @escaping () -> Void) -> some View { Button(action: f) { Image(systemName: s).font(.joc(17, .black)).foregroundStyle(.white.opacity(da ? 1 : 0.2)).umbraText().frame(width: 44, height: 44).contentShape(Rectangle()) }.buttonStyle(.plain).disabled(!da).padding(.vertical, -4) }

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

/// Personajele: se văd în 3D, coroana trece de la unul la altul.
struct Personaje: View {
    let joc: Joc
    @State private var i = 0
    @State private var c = 0
    @State private var roata = 0.0
    @FocusState private var focus: Bool
    var body: some View {
        let p = joc.p, x = Personaj.toate[i], liber = i < p.personaje, are = liber && p.costume[i][c], cost = Economie.costCostum[c]
        VStack(spacing: 0) {
            HStack(spacing: 2) { Inapoi(joc: joc, la: .meniu); Suma(fel: .diamant, n: p.diamante, m: 14).umbraText(); Spacer() }.padding(.leading, 7).padding(.top, 7)
            Spacer()
            HStack { Sag("chevron.left", i > 0) { muta(i - 1) }; Spacer(); Sag("chevron.right", i < 9) { muta(i + 1) } }.padding(.horizontal, 3)
            Spacer()
            VStack(spacing: 4) {
                Text("\(x.nume), \(x.descriere)").font(.joc(14)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.6)
                Text(Avantaj(rawValue: i)!.text).font(.joc(12, .bold)).foregroundStyle(Cul.aur).lineLimit(1).minimumScaleFactor(0.7)
                if liber {
                    HStack(spacing: 5) {
                        ForEach(0..<4, id: \.self) { k in
                            Button { joc.apasa(); c = k; arata() } label: { ZStack { Circle().fill(LinearGradient(colors: k == 3 ? Cul.portocaliu : [Cul.albastru, Cul.verde, Cul.mov][k], startPoint: .top, endPoint: .bottom)).frame(width: 26, height: 26); if k == c { Circle().strokeBorder(.white, lineWidth: 2.5).frame(width: 32, height: 32) }; if !p.costume[i][k] { Image(systemName: "lock.fill").font(.joc(12)).foregroundStyle(.white) } }.frame(width: 44, height: 36).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel(Personaj.costume[i][k])
                        }
                    }
                    if are, p.personaj == i, p.costumAles[i] == c { Label(Personaj.costume[i][c], systemImage: "checkmark.circle.fill").font(.joc(14)).foregroundStyle(.green).frame(height: 30) } else {
                        let blocat = c == 3 && !p.legendare
                        Button { joc.alege(personaj: i, costum: c) } label: { HStack(spacing: 5) { Text(blocat ? "După lumea 10" : are ? "Alege" : Personaj.costume[i][c]).font(.joc(15)).lineLimit(1).minimumScaleFactor(0.65); if !are, !blocat { Suma(fel: .diamant, n: cost, m: 14, lipsa: p.diamante < cost) } }.padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: are || (!blocat && p.diamante >= cost) ? Cul.verde : Cul.gri)).disabled(blocat).principal()
                    }
                } else { Label("Vine cu \(Lume(rawValue: i)!.nume)", systemImage: "lock.fill").font(.joc(13)).foregroundStyle(.white.opacity(0.85)).lineLimit(1).minimumScaleFactor(0.7).frame(height: 44) }
            }.padding(.horizontal, 12).padding(.top, 7).padding(.bottom, 12).frame(maxWidth: .infinity).background(UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20).fill(Cul.noapte.opacity(0.93)).ignoresSafeArea())
        }
        .contentShape(Rectangle()).ignoresSafeArea()
        .focusable().focused($focus).digitalCrownRotation($roata, from: 0, through: 9, by: 1, sensitivity: .low, isContinuous: false)
        .onChange(of: roata) { _, v in let n = Int(v.rounded()); if n != i { muta(n) } }
        .gesture(DragGesture(minimumDistance: 14).onEnded { g in if abs(g.translation.width) > abs(g.translation.height) { muta(i + (g.translation.width < 0 ? 1 : -1)) } })
        .onAppear { focus = true; i = p.personaj; c = p.costumAles[i]; roata = Double(i); joc.privire = .personaj }
    }
    private func arata() { joc.privit = (i, c); joc.privire = .personaj }
    private func muta(_ n: Int) { guard (0..<10).contains(n) else { return }; joc.apasa(); i = n; c = joc.p.costumAles[n]; roata = Double(n); arata() }
    private func Sag(_ s: String, _ da: Bool, _ f: @escaping () -> Void) -> some View { Button(action: f) { Image(systemName: s).font(.joc(22, .black)).foregroundStyle(.white.opacity(da ? 1 : 0.2)).umbraText().frame(width: 44, height: 50).contentShape(Rectangle()) }.buttonStyle(.plain).disabled(!da) }
}

struct Lumi: View {
    let joc: Joc
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Lumi") {
            if let c = p.costLumeUrmatoare { LumeaUrmatoare(joc: joc, cost: c).clipShape(RoundedRectangle(cornerRadius: 18)) }
            ForEach(Lume.allCases, id: \.self) { l in
                let liber = l.rawValue < p.lumi, f = Facilitate.din(l)
                Button { if liber { joc.alege(lume: l); joc.ecran = .acasa } else { joc.refuza() } } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack { Text("\(l.rawValue + 1). \(l.nume)").font(.joc(15)).lineLimit(1).minimumScaleFactor(0.65); Spacer(); Image(systemName: !liber ? "lock.fill" : p.lume == l ? "checkmark.circle.fill" : "chevron.right").font(.joc(14)) }
                        if liber { Bara(f: p.gata(l)) }
                        Text(liber ? "\(Int(p.gata(l) * 100))% construit · aur x\(String(format: "%.1f", p.inmultireAur(l)).replacingOccurrences(of: ".", with: ","))" : "\(f.count) \(f.count == 1 ? "facilitate" : "facilități") · \(Personaj.toate[l.rawValue].nume)").font(.joc(12, .bold)).opacity(0.85)
                    }.padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity, alignment: .leading)
                }.buttonStyle(Apasat(culori: !liber ? Cul.gri : p.lume == l ? Cul.verde : Cul.albastru, raza: 15, adanc: 3))
            }
        }
    }
}

struct Puteri: View {
    let joc: Joc
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Power-up") {
            Suma(fel: .fragment, n: p.fragmente, m: 14)
            ForEach(Putere.allCases, id: \.self) { q in
                let n = p.niveluri[q.rawValue], d = Reglaje.durata(q, nivel: n), c = Economie.costPutere(q, nivel: n), da = c.map { p.aur >= $0.aur && p.fragmente >= $0.fragmente } ?? false
                Cartonas {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack { Text(q.nume).font(.joc(16)).foregroundStyle(.white); Spacer(); Text("\(secunde(d)) s").font(.joc(14)).foregroundStyle(Cul.aur) }
                        Text(Self.ce[q.rawValue]).font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
                        if let c {
                            Trepte(n: n, din: 10)
                            Button { joc.putere(q) } label: { HStack(spacing: 8) { Suma(fel: .aur, n: c.aur, m: 14, lipsa: p.aur < c.aur); Suma(fel: .fragment, n: c.fragmente, m: 14, lipsa: p.fragmente < c.fragmente) }.frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: da ? Cul.verde : Cul.gri, adanc: 3))
                            Text("Următorul nivel: \(secunde(Reglaje.durata(q, nivel: n + 1))) s").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8))
                        } else { Label(q == .scorDublu ? "Durată fixă" : "La maximum", systemImage: "checkmark.seal.fill").font(.joc(13)).foregroundStyle(.green) }
                    }
                }
            }
            Text("Fragmentele se găsesc în cufere.").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.7))
        }
    }
    private func secunde(_ d: Double) -> String { String(format: d == d.rounded() ? "%.0f" : "%.1f", d).replacingOccurrences(of: ".", with: ",") }
    static let ce = ["Trage aurul de pe toate benzile", "Te salvează de un impact", "Aurul valorează dublu", "Zbori peste tot și strângi aur din cer", "Scorul crește de două ori mai repede"]
}

struct Cufere: View {
    let joc: Joc
    @State private var castig: Recompensa?
    var body: some View {
        let p = joc.p
        ZStack {
            Pagina(joc: joc, titlu: "Cufere") {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    VStack(spacing: 8) {
                        ForEach([Cufar.gratuit, .zilnic, .diamant], id: \.self) { c in
                            let da = p.poateDeschide(c, acum: Magazin.acum, zi: Magazin.zi)
                            Cartonas {
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack(spacing: 6) { Image(systemName: "shippingbox.fill").font(.joc(20)).foregroundStyle(c == .diamant ? Cul.diamant : c == .zilnic ? Cul.aur : Cul.cheie); Text(c.nume).font(.joc(15)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7) }
                                    Text(c.sanse).font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
                                    Button { castig = joc.deschide(c) } label: { eticheta(c, da, p).font(.joc(15)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: da ? Cul.verde : Cul.gri, adanc: 3))
                                }
                            }
                        }
                    }
                }
            }
            if let r = castig {
                VStack(spacing: 10) {
                    Image(systemName: "shippingbox.fill").font(.system(size: 54)).foregroundStyle(LinearGradient(colors: Cul.portocaliu, startPoint: .top, endPoint: .bottom))
                    Text("Ai găsit").font(.joc(18, .black)).foregroundStyle(.white)
                    VStack(alignment: .leading, spacing: 5) { if r.aur > 0 { Suma(fel: .aur, n: r.aur, m: 21, plus: true) }; if r.diamante > 0 { Suma(fel: .diamant, n: r.diamante, m: 21, plus: true) }; if r.chei > 0 { Suma(fel: .cheie, n: r.chei, m: 21, plus: true) }; if r.fragmente > 0 { Suma(fel: .fragment, n: r.fragmente, m: 21, plus: true) } }
                    Button { joc.apasa(); castig = nil } label: { Text("Super!").font(.joc(17)).frame(width: 130, height: 44) }.buttonStyle(Apasat(culori: Cul.verde)).principal()
                }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Cul.noapte.opacity(0.96).ignoresSafeArea()).transition(.scale(scale: 0.7).combined(with: .opacity))
            }
        }.animation(.spring(duration: 0.3), value: castig)
    }
    @ViewBuilder private func eticheta(_ c: Cufar, _ da: Bool, _ p: Progres) -> some View {
        switch c {
        case .diamant: Suma(fel: .cheie, n: Cufar.cheiPentruDiamant, m: 16, lipsa: !da)
        case .gratuit: Text(da ? "Deschide" : "în \(durata(p.urmatorulGratuit - Magazin.acum))")
        default: Text(da ? "Deschide" : "Revino mâine")
        }
    }
}

struct Misiuni: View {
    let joc: Joc
    var body: some View {
        let p = joc.p
        Pagina(joc: joc, titlu: "Misiuni", bani: false) {
            Text("Scor x\(String(format: "%.2f", p.multiplicator).replacingOccurrences(of: ".", with: ","))").font(.joc(20, .black)).foregroundStyle(Cul.aur)
            ForEach(Array(p.misiuni.enumerated()), id: \.offset) { _, m in RandMisiune(m: m) }
            Text(p.seturi + 1 < Economie.multiplicatorMaxim ? "Toate trei gata: +1 la scor, aur, diamante și o cheie." : "Toate trei gata: aur, diamante și o cheie.").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
            Cartonas { VStack(alignment: .leading, spacing: 3) { Text("Recorduri").font(.joc(14)).foregroundStyle(.white); Text("\(numar(p.recordScor)) puncte\n\(numar(p.recordMetri)) m într-o cursă\n\(numar(p.curse)) curse, \(numar(p.total[Contor.metri.rawValue])) m în total\n\(p.total[Contor.sefi.rawValue]) șefi învinși").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.85)) } }
        }
    }
}

struct Provocari: View {
    let joc: Joc
    var body: some View {
        let p = joc.p, facut = p.ziProvocare == Magazin.zi, m = p.recordContratimp[p.lume.rawValue]
        Pagina(joc: joc, titlu: "Provocări", bani: false) {
            Cartonas {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Provocarea zilei").font(.joc(16)).foregroundStyle(.white)
                    Text("Același traseu toată ziua. Ajungi la \(Progres.tintaProvocare) m?").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
                    if facut { Label("Premiul de azi e luat", systemImage: "checkmark.seal.fill").font(.joc(12)).foregroundStyle(.green) } else { Premiu(r: Recompensa(aur: Int(200 * p.inmultireAur(p.lume)), diamante: 4, chei: 1)) }
                    Button { joc.start(.zilnic) } label: { Text("Aleargă").font(.joc(16)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: Cul.portocaliu, adanc: 3)).principal()
                }
            }
            Cartonas {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Contra cronometru").font(.joc(16)).foregroundStyle(.white)
                    Text("90 de secunde în \(p.lume.nume). Cât de departe ajungi?").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 6) { ForEach(0..<3, id: \.self) { i in VStack(spacing: 0) { Image(systemName: m >= Progres.medalii[i] ? "medal.fill" : "medal").foregroundStyle([Color(red: 0.85, green: 0.55, blue: 0.3), Color(white: 0.85), Cul.aur][i]).font(.joc(19)); Text("\(Progres.medalii[i]) m").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.8)) }.frame(maxWidth: .infinity) } }
                    if m > 0 { Text("Record: \(m) m").font(.joc(12)).foregroundStyle(Cul.aur) }
                    Button { joc.start(.contratimp) } label: { Text("Start").font(.joc(16)).frame(maxWidth: .infinity).frame(height: 44) }.buttonStyle(Apasat(culori: Cul.rosu, adanc: 3))
                }
            }
        }
    }
}

/// Insigna de rebirth, desenată din forma, culoarea și stelele ei.
struct DesenInsigna: View {
    let i: Insigna; var m: CGFloat = 54
    static let forme = ["shield.fill", "hexagon.fill", "seal.fill", "octagon.fill", "diamond.fill", "circle.fill"], semne = ["pawprint.fill", "leaf.fill", "crown.fill", "heart.fill", "bolt.fill", "star.fill"]
    var body: some View {
        let c = Color(hue: Double(i.culoare) / 12, saturation: 0.75, brightness: 0.95)
        VStack(spacing: 1) {
            ZStack { Image(systemName: Self.forme[i.forma]).font(.system(size: m)).foregroundStyle(LinearGradient(colors: [.white, c, c.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing)); Image(systemName: Self.semne[(i.forma + i.culoare) % 6]).font(.system(size: m * 0.38, weight: .black)).foregroundStyle(.white).shadow(radius: 1) }.frame(width: m * 1.15, height: m * 1.1)
            HStack(spacing: 1) { ForEach(0..<min(5, i.stele), id: \.self) { _ in Image(systemName: "star.fill").font(.system(size: m * 0.16)).foregroundStyle(Cul.aur) } }
        }
    }
}
struct Insigne: View {
    let joc: Joc
    @State private var sigur = false
    var body: some View {
        let p = joc.p, urm = Insigna(p.prestigiu + 1)
        Pagina(joc: joc, titlu: "Rebirth") {
            Cartonas {
                VStack(spacing: 5) {
                    HStack(spacing: 8) { DesenInsigna(i: urm, m: 46).opacity(0.9); VStack(alignment: .leading, spacing: 2) { Text(urm.nume).font(.joc(14)).foregroundStyle(.white); Text("Aur x\(p.prestigiu + 2)").font(.joc(20, .black)).foregroundStyle(Cul.aur); Text("acum x\(p.prestigiu + 1)").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.75)) }; Spacer() }
                    Text("O iei de la prima lume, cu mai mult aur pentru totdeauna. Păstrezi personajele, costumele, power-up-urile, diamantele rămase și misiunile.").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.85)).fixedSize(horizontal: false, vertical: true)
                    if let c = p.costRebirth {
                        Button { if sigur { joc.rebirth(); sigur = false } else { joc.apasa(); sigur = true } } label: { HStack { Text(sigur ? "Sigur? Apasă iar" : "Rebirth").font(.joc(16)); Suma(fel: .diamant, n: c, m: 15, lipsa: p.diamante < c) }.frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(Apasat(culori: p.diamante >= c ? (sigur ? Cul.rosu : Cul.mov) : Cul.gri))
                    } else { Label("Construiește totul în cele 10 lumi. Costă \(Economie.costRebirth(p.prestigiu)) diamante.", systemImage: "lock.fill").font(.joc(12)).foregroundStyle(.white) }
                }
            }
            if p.prestigiu > 0 {
                Text("Insignele tale").font(.joc(15)).foregroundStyle(.white)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) { ForEach(Array(p.insigne.enumerated().reversed()), id: \.offset) { _, i in VStack(spacing: 2) { DesenInsigna(i: i, m: 40); Text(i.nume).font(.joc(12)).foregroundStyle(.white).multilineTextAlignment(.center) } } }
            }
        }
    }
}
struct InsignaPrimita: View {
    let joc: Joc, i: Insigna
    @State private var mare = false
    var body: some View {
        VStack(spacing: 6) {
            Text("REBIRTH!").font(.joc(24, .black)).foregroundStyle(Cul.aur)
            DesenInsigna(i: i, m: 78).scaleEffect(mare ? 1 : 0.2).rotationEffect(.degrees(mare ? 0 : -200))
            Text(i.nume).font(.joc(16)).foregroundStyle(.white)
            Text("De acum, aur x\(joc.p.prestigiu + 1)").font(.joc(14)).foregroundStyle(.white)
            Button { joc.inchideInsigna(); joc.ecran = .acasa } label: { Text("Mai departe").font(.joc(16)).frame(width: 150, height: 44) }.buttonStyle(Apasat(culori: Cul.verde)).principal()
        }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Cul.noapte.opacity(0.94).ignoresSafeArea()).onAppear { withAnimation(.spring(duration: 0.8, bounce: 0.45)) { mare = true } }
    }
}

struct Setari: View {
    let joc: Joc
    var body: some View {
        let s = joc.p.setari
        Pagina(joc: joc, titlu: "Setări", bani: false) {
            Comutator("Sunete", "speaker.wave.2.fill", s.sunet) { $0.sunet.toggle() }
            Comutator("Muzică", "music.note", s.muzica) { $0.muzica.toggle() }
            Comutator("Vibrații", "applewatch.radiowaves.left.and.right", s.vibratii) { $0.vibratii.toggle() }
            Comutator("Coroana schimbă banda", "digitalcrown.horizontal.arrow.clockwise.fill", s.coroana) { $0.coroana.toggle() }
            Button { joc.apasa(); joc.magazin.schimba { $0.setari.calitate = $0.setari.calitate.map { $0 == 2 ? nil : $0 + 1 } ?? 0 } } label: { Rand("Grafică", "sparkles.tv.fill") { Text(s.calitate.map { Self.trepte[$0] } ?? "Auto: \(Self.trepte[s.calitateMasurata ?? 1])").font(.joc(13)).foregroundStyle(Cul.aur) } }.buttonStyle(.plain)
            Button { joc.apasa(); joc.ecran = .test } label: { Rand("Test performanță", "speedometer") { Image(systemName: "chevron.right") } }.buttonStyle(.plain)
            Button { joc.start(.tutorial) } label: { Rand("Reia tutorialul", "graduationcap.fill") { Image(systemName: "chevron.right") } }.buttonStyle(.plain)
            Cartonas { VStack(alignment: .leading, spacing: 2) { Text("Semnătura aplicației").font(.joc(14)).foregroundStyle(.white); Text(Semnatura.text).font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.85)).fixedSize(horizontal: false, vertical: true) } }
            Text("Zori \(Semnatura.versiune)").font(.joc(12, .bold)).foregroundStyle(.white.opacity(0.6))
        }
    }
    static let trepte = ["Echilibrat", "Înalt", "Ultra"]
    private func Rand<V: View>(_ t: String, _ i: String, @ViewBuilder _ v: () -> V) -> some View {
        Cartonas { HStack(spacing: 7) { Image(systemName: i).font(.joc(15)).foregroundStyle(Cul.diamant).frame(width: 22); Text(t).font(.joc(14)).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 2); v().foregroundStyle(.white) }.frame(minHeight: 28) }
    }
    private func Comutator(_ t: String, _ i: String, _ pornit: Bool, _ f: @escaping (inout Progres.Setari) -> Void) -> some View {
        Button { joc.magazin.schimba { f(&$0.setari) }; joc.aplicaSetari(); joc.apasa() } label: { Rand(t, i) { Capsule().fill(pornit ? Color.green : Color(white: 0.35)).frame(width: 36, height: 22).overlay(alignment: pornit ? .trailing : .leading) { Circle().fill(.white).padding(2) } } }.buttonStyle(.plain).accessibilityValue(pornit ? "pornit" : "oprit")
    }
}
private struct CheieJoc: EnvironmentKey { static let defaultValue: Joc? = nil }
extension EnvironmentValues { var jocul: Joc? { get { self[CheieJoc.self] } set { self[CheieJoc.self] = newValue } } }
