import Foundation
import Regie
import RunnerCore

/// Citește modelele dintr-un folder.
func catalog(_ dosar: String, _ c: [Resurse.Cerere]) -> Catalog {
    Resurse.catalog(c) { n in FileManager.default.contents(atPath: "\(dosar)/\(n).zm").flatMap(ModelZM.init) }
}

/// Un cadru în JSON, pentru `unelte/previz/cadre.mjs`.
func json(_ c: Cadru, _ k: Catalog, asp: Float) -> String {
    func l(_ a: [Float]) -> String { "[" + a.map { String(format: "%.5g", $0) }.joined(separator: ",") + "]" }
    func c4(_ v: V3, _ w: Float) -> String { l([v.x, v.y, v.z, w]) }
    var d: [String] = []
    func ordine(_ s: Strat) -> Int { switch s { case .cer: 0; case .drum: 1; case .groapa: 2; case .obisnuit: 3; case .transparent: 4 } }
    for i in c.instante.sorted(by: { ordine(k.intrari[$0.model].strat) < ordine(k.intrari[$1.model].strat) }) {
        let e = k.intrari[i.model], f = [Strat.cer: 2, .drum: 0, .groapa: 3, .obisnuit: 0, .transparent: 1][e.strat]!
        d.append("{\"m\":\"\(e.nume)\",\"fel\":\(f),\"M\":\(l(i.loc.matrice()))}")
    }
    for g in c.grupuri where g.vizibil && g.model >= 0 {
        let e = k.intrari[g.model]
        d.append("{\"m\":\"\(e.nume)\",\"fel\":\(e.strat == .transparent ? 1 : 0),\"rim\":\(e.personaj ? c.atmosfera.conturPersonaj : c.atmosfera.contur),\"contrast\":\(e.personaj ? c.atmosfera.contrast : 0),\"oase\":\(l(zip(g.oase, e.model.oase).flatMap { $0.matrice(pivot: $1) }))}")
    }
    let a = c.atmosfera
    let u = "{\"curba\":\(l([a.curba.x, a.curba.y, 0, a.ceataDeLa])),\"ceata\":\(c4(a.ceata, 1 / (a.ceataPanaLa - a.ceataDeLa))),\"soare\":\(c4(a.directieSoare, 0)),\"sus\":\(c4(a.sus, 1)),\"jos\":\(c4(a.jos, 1)),\"culSoare\":\(c4(a.soare, a.luciu)),\"rim\":\(a.contur)}"
    return "{\"ochi\":\(l([c.ochi.x, c.ochi.y, c.ochi.z])),\"tinta\":\(l([c.tinta.x, c.tinta.y, c.tinta.z])),\"ruliu\":\(c.ruliu),\"unghi\":\(c.unghi),\"u\":\(u),\"fundal\":\(l([a.ceata.x, a.ceata.y, a.ceata.z])),\"desene\":[\(d.joined(separator: ","))]}"
}

/// cadre <modele> <lume> <personaj> <costum> <samanta> <mod> <la secundele…>
func cadre(_ a: [String]) {
    let lume = Lume(rawValue: Int(a[1])!)!, p = Int(a[2])!, cst = Int(a[3])!
    let k = catalog(a[0], Resurse.cursa(lume: lume, personaj: p, costum: cst))
    var pr = Pregatire(samanta: UInt64(a[4])!, lume: lume)
    if a[5] == "test" { pr.mod = .test }; if a[5] == "tutorial" { pr.mod = .tutorial }
    let partida = Partida(Cursa(pr), catalog: k, personaj: p, costum: cst)
    partida.bot = .perfect(1)
    // „12.5” = o clipă; „e:hotApare+1.2” = la 1,2 s după un eveniment
    var clipe: [Double] = [], ev: [(String, Double)] = []
    for x in a.dropFirst(6) { if x.hasPrefix("e:") { let q = x.dropFirst(2).split(separator: "+"); ev.append((String(q[0]), q.count > 1 ? Double(q[1])! : 0)) } else { clipe.append(Double(x)!) } }
    clipe.sort()
    var t = 0.0, iesire: [String] = [], maxT = 0, maxD = 0
    while t < 420, !clipe.isEmpty || !ev.isEmpty {
        partida.pas(1.0 / 60); t += 1.0 / 60
        maxT = max(maxT, partida.triunghiuri); maxD = max(maxD, partida.cadru.instante.count + partida.cadru.grupuri.filter(\.vizibil).count)
        for e in partida.semnale { let n = "\(e)"; if let i = ev.firstIndex(where: { n.lowercased().contains($0.0) }) { clipe.append(t + ev[i].1); clipe.sort(); ev.remove(at: i) } }
        if let c = clipe.first, t >= c { clipe.removeFirst(); iesire.append(json(partida.cadru, k, asp: 416 / 496)); FileHandle.standardError.write(Data(String(format: "t %.1f  s %.0f m  %d triunghiuri  %d desene\n", t, partida.cursa.distanta, partida.triunghiuri, partida.cadru.instante.count + partida.cadru.grupuri.filter(\.vizibil).count).utf8)) }
        if partida.cursa.faza == .lovit { FileHandle.standardError.write(Data("lovit la \(t)\n".utf8)); if clipe.isEmpty { break } }
    }
    FileHandle.standardError.write(Data("maxim: \(maxT) triunghiuri, \(maxD) desene, peste: \(partida.peste)\n".utf8))
    print("[" + iesire.joined(separator: ",\n") + "]")
}

/// buget <modele> [secunde]: cât se desenează într-o cursă lungă cu botul, pentru fiecare lume care are modele și fiecare treaptă de calitate.
func buget(_ a: [String]) {
    let sec = a.count > 1 ? Double(a[1])! : 240
    var bine = true
    for l in Lume.allCases where FileManager.default.fileExists(atPath: "\(a[0])/l\(l.rawValue)_cer.zm") {
        let k = catalog(a[0], Resurse.cursa(lume: l, personaj: l.rawValue, costum: 0))
        for q in 0...2 {
            var pr = Pregatire(samanta: 9, lume: l); pr.mod = .test
            let p = Partida(Cursa(pr), catalog: k, personaj: l.rawValue, costum: 0); p.bot = .perfect(1); p.calitate = q
            var t = [Int](), d = 0, varf = 0; var s = 0.0, lista = ""
            while s < sec { if Int(s * 60) % 5400 == 2400 { for q in Putere.allCases where q != .avion { p.cursa.daPutere(q) } }      // la 90 s, toate puterile deodată
                p.pas(1.0 / 60); s += 1.0 / 60; t.append(p.triunghiuri)
                if p.triunghiuri > varf, a.count > 2 {
                    varf = p.triunghiuri
                    var n: [String: (Int, Int)] = [:]
                    for i in p.cadru.instante { let e = k.intrari[i.model]; n[e.nume, default: (0, 0)].0 += 1; n[e.nume]!.1 += e.model.triunghiuri }
                    for g in p.cadru.grupuri where g.vizibil { let e = k.intrari[g.model]; n[e.nume] = (1, e.model.triunghiuri) }
                    lista = n.sorted { $0.value.1 > $1.value.1 }.map { "\($0.key)×\($0.value.0)=\($0.value.1)" }.joined(separator: " ")
                }
                d = max(d, p.cadru.instante.count + p.cadru.grupuri.filter(\.vizibil).count) }
            t.sort()
            let ok = t.last! <= 20_000 && d <= 50 && p.peste == 0; bine = bine && ok
            print("\(ok ? "✓" : "✗") \(l.nume), treapta \(q): medie \(t.reduce(0, +) / t.count), 99% \(t[t.count * 99 / 100]), maxim \(t.last!) triunghiuri, \(d) desene, peste \(p.peste)")
            if a.count > 2 { print("   ", lista) }
        }
    }
    exit(bine ? 0 : 1)
}


/// vitrina <modele> <lume> <personaj> <costum> <nivel|n0,n1,…> <priviri…>: cadre din scena meniurilor. Privire: acasa, personaj, f<i> sau f<i>p<j>; „+” la final = tocmai construit, „!” = în lucru.
func vitrina(_ a: [String]) {
    var p = Progres(); p.lumi = 10; p.lume = Lume(rawValue: Int(a[1])!)!; p.personaj = Int(a[2])!; p.costumAles[p.personaj] = Int(a[3])!
    let n = a[4].split(separator: ",").map { Int($0)! }, f = Facilitate.din(p.lume)
    for x in f { for q in x.parti.indices { p.cladiri[x.id][q] = n[q % n.count] } }
    var iesire: [String] = []
    for q in a.dropFirst(5) {
        var t = q; let nou = t.hasSuffix("+"), lucru = t.hasSuffix("!"); if nou || lucru { t.removeLast() }
        var v = Vitrina.Privire.acasa; let c = t.dropFirst().split(separator: "p").map { Int($0) ?? 0 }
        if t == "personaj" { v = .personaj } else if t.hasPrefix("f") { v = c.count > 1 ? .parte(c[0], c[1]) : .facilitate(c[0]) }
        var r = p; if lucru { r.santiere[f[c[0]].id][c.count > 1 ? c[1] : 0] = 1 }
        let s = Vitrina.Stare(r), k = catalog(a[0], Vitrina.necesare(s)), w = Vitrina(s, catalog: k); w.privire = v
        for _ in 0..<240 { w.pas(1.0 / 60) }
        if nou { w.construit(c[0], c.count > 1 ? c[1] : 0); for _ in 0..<26 { w.pas(1.0 / 60) } }
        let tri = w.cadru.instante.reduce(0) { $0 + k.intrari[$1.model].model.triunghiuri } + w.cadru.grupuri.filter(\.vizibil).reduce(0) { $0 + k.intrari[$1.model].model.triunghiuri }
        FileHandle.standardError.write(Data("\(q): \(tri) triunghiuri, \(w.cadru.instante.count) piese\n".utf8))
        iesire.append(json(w.cadru, k, asp: 416 / 496))
    }
    print("[" + iesire.joined(separator: ",\n") + "]")
}

/// alocari <modele>: câte cereri de memorie face cursa după primul minut. Se pornește din unelte/alocari.sh, care numără.
func alocari(_ a: [String]) {
    typealias Numar = @convention(c) () -> Int
    #if os(Linux)
    guard let s = dlsym(nil, "alocari_pana_acum") else { print("Pornește cu unelte/alocari.sh"); exit(2) }
    let numar = unsafeBitCast(s, to: Numar.self)
    if a.count > 1, let u = dlsym(nil, "alocari_urmareste") { urmareste = unsafeBitCast(u, to: (@convention(c) (Int32) -> Void).self) }
    var bine = true
    for l in Lume.allCases {
        var pr = Pregatire(samanta: 9, lume: l); pr.mod = .test
        let p = Partida(Cursa(pr), catalog: catalog(a[0], Resurse.cursa(lume: l, personaj: l.rawValue, costum: 0)), personaj: l.rawValue, costum: 0); var b = Bot.perfect(1), aleBotului = 0
        // botul caută drumul cu solverul și cere memorie; el nu există într-o cursă obișnuită, deci se scade
        func cadru() { let x = numar(); b.pas(p.cursa); aleBotului += numar() - x; p.pas(1.0 / 60) }
        for _ in 0..<3600 { cadru() }; aleBotului = 0
        if a.count > 1 { urmareste?(Int32(a[1])!) }
        let n = numar(); for _ in 0..<18_000 { cadru() }; let k = numar() - n - aleBotului
        urmareste?(0); bine = bine && k == 0
        print("\(k == 0 ? "✓" : "✗") \(l.nume): \(k) alocări în 18000 de cadre" + (p.cursa.faza == .alearga ? "" : " (cursa s-a oprit)"))
    }
    exit(bine ? 0 : 1)
    #endif
}
nonisolated(unsafe) var urmareste: (@convention(c) (Int32) -> Void)?
