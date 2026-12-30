import Foundation
import Observation
import Regie
import RunnerCore
import SwiftUI
import WatchKit

/// Cât din calitate se taie când ceasul e cald sau în Low Power Mode. Viteza, obstacolele și rezoluția nu se schimbă.
enum Termic {
    static var reducere: Int {
        let p = ProcessInfo.processInfo
        switch p.thermalState { case .critical: return 2; case .serious: return 1; default: return p.isLowPowerModeEnabled ? 1 : 0 }
    }
    static var nume: String { switch ProcessInfo.processInfo.thermalState { case .nominal: "normal"; case .fair: "slightly warm"; case .serious: "warm"; case .critical: "hot"; @unknown default: "unknown" } }
}

/// Raportul trimis pe iPhone în JSON.
struct Raport: Codable, Equatable {
    struct Cifre: Codable, Equatable { var secunde = 0.0, cadre = 0, fps = 0.0, unuLaSutaJos = 0.0, p95ms = 0.0, p99ms = 0.0, subt20msLaSuta = 0.0, peste50ms = 0, pierdute = 0, celMaiLungMs = 0.0
        init(_ m: Masuratoare) {
            func r(_ x: Double) -> Double { (x * 100).rounded() / 100 }
            secunde = r(m.durata); cadre = m.cadre; fps = r(m.fps); unuLaSutaJos = r(m.unuLaSutaJos); p95ms = r(m.percentila(0.95)); p99ms = r(m.percentila(0.99))
            subt20msLaSuta = r(m.cadre > 0 ? 100 * (1 - Double(m.peste20) / Double(m.cadre)) : 0); peste50ms = m.peste50; pierdute = m.pierdute; celMaiLungMs = r(m.celMaiLungMs)
        }
        var trecut: Bool { fps >= 59 && subt20msLaSuta >= 99 && peste50ms == 0 }
    }
    var data = "", versiune = "", ceas = "", watchOS = "", simulator = false, ecran = "", treapta = "", lume = ""
    var total: Cifre, ultimulMinut: Cifre
    var msProcesorPeCadru = 0.0, msProcesorToatePeCadru = 0.0, msProcesorMaxim = 0.0, triunghiuriMaxim = 0, deseneMaxim = 0, memorieMaximaMB = 0.0
    var temperaturaLaStart = "", temperaturaMaxima = "", lowPower = false, intreruperi = 0
    var trecut = false
    /// Numai la comparație: aceeași cursă, cu grafica schimbată din 12 în 12 secunde. Rapoartele vechi nu au câmpul.
    struct Varianta: Codable, Equatable { var nume = "", secunde = 0.0, fps = 0.0, unuLaSutaJos = 0.0, p99ms = 0.0, pierdute = 0, jocMs = 0.0, procesorMs = 0.0 }
    var comparatie: [Varianta]?
    /// Memoria la începutul măsurătorii și la sfârșitul ei, ca să se vadă dacă tot crește.
    var memorieInceputMB: Double?, memorieSfarsitMB: Double?
    /// Douăzeci de citiri ale memoriei, la distanțe egale; numai la măsurătorile din CI.
    var memorieInTimp: [Double]?
    /// Când a întârziat un cadru: secunda din măsurătoare, cât a durat, în ms, și, la plimbarea prin meniuri, a câta schimbare de ecran era. Cel mult 40.
    var intarzieri: [[Double]]?
}

/// Botul aleargă la viteza maximă, în lumea cea mai grea, iar jocul se măsoară singur.
@MainActor @Observable
final class TestPerformanta {
    enum Fel: Double { case scurt = 120, lung = 600, automat = 9, comparatie = 360 }
    /// Grafica veche, fiecare îmbunătățire singură, apoi toate. Cinci runde alternate a câte 12 s.
    nonisolated static let variante: [(String, Grafica)] = {
        let afisat = ["praf": "dust", "contur": "outline", "monede": "coins", "paleta": "palette"]
        var v: [(String, Grafica)] = [("old", [])]
        for (g, n) in Grafica.nume where Grafica.inCursa.contains(g) { v.append(("+ " + (afisat[n] ?? n), g)) }
        v.append(("all", Grafica.inCursa)); return v
    }()
    nonisolated static let felie = 12.0
    static var lume: Lume { Fisiere.model("l9_cer") != nil ? .statie : .cartier }
    let fel: Fel
    private(set) var trecut = 0.0
    private(set) var raport: Raport?
    private(set) var fps = 0.0
    @ObservationIgnored private weak var joc: Joc?
    @ObservationIgnored private var lucru: Task<Void, Never>?
    // de pe firul de randare, citite prin `cere`
    private struct Date2: Sendable { var total = Masuratoare(), minut = Masuratoare(), ms = 0.0, msMax = 0.0, n = 0, tri = 0, des = 0 }

    init(_ f: Fel) { fel = f }

    func porneste(_ j: Joc, treapta: Int? = nil, gata: @escaping @MainActor (Raport) -> Void) {
        joc = j; j.test = self
        let t = fel == .comparatie ? 2 : treapta ?? j.calitateAleasa, start = Termic.nume, sec = fel.rawValue
        j.start(.test)
        lucru = Task { [self] in
            // se așteaptă încărcarea și încălzirea shaderelor
            while j.faza != .alearga { try? await Task.sleep(for: .milliseconds(50)); if Task.isCancelled { return } }
            j.motor.cere { ($0.spectacol as? Partida)?.calitate = t }; j.antialias = t
            try? await Task.sleep(for: .seconds(1.5)); if Task.isCancelled { return }
            let c = Colector(), pornite = Grafica.pornite, nv = Self.variante.count; c.durataTinta = sec
            var felia = -1, procesorFelii = [Double](repeating: 0, count: nv), procesorFelie = Self.secundeProcesor
            // grafica aleasă se pune la loc oricum s-ar termina testul
            defer { if fel == .comparatie { j.motor.cere { _ in Grafica.pornite = pornite } } }
            j.motor.cere { $0.colector = c }
            let procesor = Self.secundeProcesor
            var mem = 0.0, cald = start, intreruperi = 0, ultim = 0, grad = ProcessInfo.processInfo.thermalState.rawValue
            while true {
                try? await Task.sleep(for: .milliseconds(500)); if Task.isCancelled { j.motor.cere { $0.colector = nil }; return }
                let d = await citeste(j, c)
                if fel == .comparatie, Int(d.total.durata / Self.felie) != felia, d.total.durata < sec {
                    let acum = Self.secundeProcesor; if felia >= 0 { procesorFelii[felia % nv] += acum - procesorFelie }; procesorFelie = acum
                    felia = Int(d.total.durata / Self.felie); let k = felia % nv, g = Self.variante[k].1
                    j.motor.cere { _ in Grafica.pornite = pornite.subtracting(.inCursa).union(g); c.trece(la: k) }
                }
                trecut = d.total.durata; fps = d.total.fps; mem = max(mem, Self.memorieMB)
                if ProcessInfo.processInfo.thermalState.rawValue > grad { grad = ProcessInfo.processInfo.thermalState.rawValue; cald = Termic.nume }
                if j.faza == .pauza { if ultim != -1 { intreruperi += 1; ultim = -1 } } else { ultim = 0 }
                if trecut >= sec {
                    j.motor.cere { $0.colector = nil }
                    let e = WKInterfaceDevice.current()
                    var r = Raport(total: .init(d.total), ultimulMinut: .init(d.minut))
                    r.data = Date().formatted(.iso8601); r.versiune = Semnatura.versiune; r.ceas = Self.model; r.watchOS = e.systemVersion
                    #if targetEnvironment(simulator)
                    r.simulator = true
                    #endif
                    r.ecran = "\(Int(e.screenBounds.width * e.screenScale))x\(Int(e.screenBounds.height * e.screenScale)) px"; r.treapta = Setari.trepte[t]; r.lume = Self.lume.nume
                    r.msProcesorPeCadru = (d.ms / Double(max(1, d.n)) * 1000).rounded() / 1000; r.msProcesorToatePeCadru = ((Self.secundeProcesor - procesor) * 1e6 / Double(max(1, d.n))).rounded() / 1000; r.msProcesorMaxim = (d.msMax * 100).rounded() / 100; r.triunghiuriMaxim = d.tri; r.deseneMaxim = d.des; r.memorieMaximaMB = (mem * 10).rounded() / 10
                    r.temperaturaLaStart = start; r.temperaturaMaxima = cald; r.lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled; r.intreruperi = intreruperi
                    r.trecut = r.total.trecut && r.ultimulMinut.trecut
                    r.intarzieri = await withCheckedContinuation { k in j.motor.cere { _ in k.resume(returning: c.lista) } }
                    if fel == .comparatie {
                        procesorFelii[felia % nv] += Self.secundeProcesor - procesorFelie
                        let parti = await withCheckedContinuation { k in j.motor.cere { _ in k.resume(returning: c.parti) } }
                        r.comparatie = zip(Self.variante, parti).enumerated().map { i, x in
                            let q = Raport.Cifre(x.1.m), n = Double(max(1, x.1.n))
                            return Raport.Varianta(nume: x.0.0, secunde: q.secunde, fps: q.fps, unuLaSutaJos: q.unuLaSutaJos, p99ms: q.p99ms, pierdute: q.pierdute, jocMs: (x.1.ms / n * 1000).rounded() / 1000, procesorMs: (procesorFelii[i] * 1e6 / Double(max(1, x.1.toate))).rounded() / 1000)
                        }
                    }
                    raport = r; gata(r); return
                }
            }
        }
    }
    func opreste() { lucru?.cancel(); joc?.test = nil }
    /// Măsoară ecranul care se vede, oricare ar fi el, și scrie cifrele în fișier. Numai pentru comparațiile din simulator.
    static func masoara(_ j: Joc, _ sec: Double) {
        Task {
            while j.incarca || (j.ecran == .cursa && j.faza != .alearga) { try? await Task.sleep(for: .milliseconds(100)) }
            try? await Task.sleep(for: .seconds(2.5))
            let c = Colector(); c.durataTinta = sec; let t0 = secundeProcesor; var mem = memorieMB; let mem0 = mem
            j.motor.cere { $0.colector = c }
            var serie: [Double] = []; let pasi = Int(sec * 2), din = max(1, pasi / 20)
            for i in 1...max(1, pasi) { try? await Task.sleep(for: .milliseconds(500)); let m = memorieMB; mem = max(mem, m); if i % din == 0 { serie.append((m * 10).rounded() / 10) } }
            let cpu = secundeProcesor - t0, mem1 = memorieMB, inTimp = serie
            j.motor.cere { m in
                m.colector = nil
                var r = Raport(total: .init(c.total), ultimulMinut: .init(c.minut)); let n = Double(max(1, c.n))
                r.msProcesorPeCadru = (c.ms / n * 1000).rounded() / 1000; r.msProcesorToatePeCadru = (cpu * 1e6 / n).rounded() / 1000; r.msProcesorMaxim = (c.msMax * 100).rounded() / 100
                r.triunghiuriMaxim = c.triunghiuri; r.deseneMaxim = c.desene; r.memorieMaximaMB = (mem * 10).rounded() / 10; r.memorieInceputMB = (mem0 * 10).rounded() / 10; r.memorieSfarsitMB = (mem1 * 10).rounded() / 10; r.memorieInTimp = inTimp; r.intarzieri = c.lista; r.simulator = true
                if let d = try? JSONEncoder().encode(r) { try? d.write(to: .documentsDirectory.appending(path: "raport.json")) }
            }
        }
    }

    private func citeste(_ j: Joc, _ c: Colector) async -> Date2 {
        await withCheckedContinuation { k in j.motor.cere { _ in k.resume(returning: Date2(total: c.total, minut: c.minut, ms: c.ms, msMax: c.msMax, n: c.n, tri: c.triunghiuri, des: c.desene)) } }
    }
    /// Tot timpul de procesor folosit de aplicație, pe toate firele.
    static var secundeProcesor: Double { var u = rusage(); getrusage(RUSAGE_SELF, &u); return Double(u.ru_utime.tv_sec + u.ru_stime.tv_sec) + Double(u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1e6 }
    static var memorieMB: Double {
        var i = task_vm_info_data_t(), n = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let r = withUnsafeMutablePointer(to: &i) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &n) } }
        return r == KERN_SUCCESS ? Double(i.phys_footprint) / 1_048_576 : 0
    }
    static var model: String { var n = utsname(); uname(&n); return withUnsafeBytes(of: &n.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) } }
}
/// Adună măsurătorile pe firul de randare, fără alocări.
final class Colector: @unchecked Sendable {
    var total = Masuratoare(), minut = Masuratoare(), ms = 0.0, msMax = 0.0, n = 0, triunghiuri = 0, desene = 0
    /// Pentru comparație: măsurători separate pe variante.
    struct Parte: Sendable { var m = Masuratoare(), ms = 0.0, n = 0, toate = 0 }
    private(set) var parti = [Parte](repeating: Parte(), count: TestPerformanta.variante.count)
    private var activa = -1, sarite = 0
    private var intarzieri: [SIMD3<Double>] = { var a = [SIMD3<Double>](); a.reserveCapacity(40); return a }()
    var lista: [[Double]] { intarzieri.map { [($0.x * 10).rounded() / 10, $0.y.rounded()] + ($0.z < 0 ? [] : [$0.z]) } }
    /// Primele cadre de după schimbare nu se pun la socoteală.
    func trece(la k: Int) { activa = k; sarite = 30; parti[k].m.intrerupe() }
    func cadru(la t: Double, ms m: Double, triunghiuri q: Int, desene d: Int) {
        let inainte = total.pierdute, durata = total.durata
        total.cadru(la: t); minut.cadru(la: t)
        if total.pierdute > inainte, intarzieri.count < 40 { intarzieri.append([total.durata, (total.durata - durata) * 1000, Double(Captura.pas)]) }
        // „ultimul minut” = ultima fereastră de 60 s; la scurgerea ei începe alta
        if minut.durata >= 60, fereastraNoua { minut = Masuratoare() }
        if activa >= 0 { parti[activa].toate += 1; if sarite > 0 { sarite -= 1 } else { parti[activa].m.cadru(la: t); parti[activa].ms += m; parti[activa].n += 1 } }
        ms += m; msMax = max(msMax, m); n += 1; triunghiuri = max(triunghiuri, q); desene = max(desene, d)
    }
    /// Fereastra se închide numai dacă mai urmează încă un minut întreg.
    var fereastraNoua: Bool { total.durata + 60 <= durataTinta }
    var durataTinta = 600.0
    func intrerupe() { total.intrerupe(); minut.intrerupe(); if activa >= 0 { parti[activa].m.intrerupe() } }
}

struct EcranTest: View {
    let joc: Joc
    var body: some View {
        Pagina(joc: joc, titlu: "Test", inapoi: .setari, bani: []) {
            if let r = joc.ultimulRaport { RandRaport(r: r) }
            Button { joc.ruleazaTest(.scurt) } label: { Text("2-minute test").font(.lux(15, .bold)).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(ButonAuriu()).principal()
            Button { joc.ruleazaTest(.lung) } label: { Text("10-minute test").font(.lux(15)).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(ButonDiscret())
            Button { joc.ruleazaTest(.comparatie) } label: { Text("Old / new graphics").font(.lux(15)).lineLimit(1).minimumScaleFactor(0.87).frame(maxWidth: .infinity).frame(height: 46) }.buttonStyle(ButonDiscret())
            Nota("The comparison takes 6 minutes and shows what each improvement costs.").padding(.horizontal, 5)
            Nota("A bot runs at top speed, with the boss and all effects. Keep the watch on your wrist, screen facing you, and tap it now and then so it stays on. The report goes to your iPhone on its own.").padding(.horizontal, 5)
        }
    }
}
struct RandRaport: View {
    let r: Raport
    var body: some View {
        Cartonas {
            VStack(alignment: .leading, spacing: 4) {
                HStack { Text("\(z(r.total.fps)) fps").font(.lux(22, .bold)).foregroundStyle(.white); Spacer(); Text(r.trecut ? "Passed" : "Below target").font(.lux(14, .bold)).foregroundStyle(r.trecut ? Lux.gata : Lux.pericol) }
                if r.simulator { Nota("Simulator: proves nothing about the watch.") }
                ForEach([("slowest 1%", "\(z(r.total.unuLaSutaJos)) fps"), ("95% under", "\(z(r.total.p95ms)) ms"), ("99% under", "\(z(r.total.p99ms)) ms"), ("under 20 ms", "\(z(r.total.subt20msLaSuta))%"), ("lost frames", "\(r.total.pierdute)"), ("longest", "\(z(r.total.celMaiLungMs)) ms"), ("last minute", "\(z(r.ultimulMinut.fps)) fps"), ("game per frame", "\(z(r.msProcesorPeCadru)) ms"), ("CPU", "\(z(r.msProcesorToatePeCadru)) ms"), ("memory", "\(z(r.memorieMaximaMB)) MB"), ("temperature", r.temperaturaMaxima), ("quality", r.treapta), ("duration", "\(Int(r.total.secunde)) s"), ("version", r.versiune)], id: \.0) { a, b in rand(a, b) }
                if let v = r.comparatie {
                    Text("Fps · game · CPU").font(.lux(13, .bold)).foregroundStyle(Lux.text).padding(.top, 4)
                    ForEach(v, id: \.nume) { x in rand(x.nume, "\(z(x.fps)) · \(z(x.jocMs, 2)) · \(z(x.procesorMs, 2))") }
                }
            }
        }
    }
    private func rand(_ a: String, _ b: String) -> some View { HStack { Text(a).font(.lux(13, .medium)).foregroundStyle(Lux.stins); Spacer(minLength: 2); Text(b).font(.lux(13)).monospacedDigit().foregroundStyle(.white) }.lineLimit(1) }
    private func z(_ x: Double, _ n: Int = 1) -> String { String(format: "%.\(n)f", x) }
}
/// Starea testului, jos, cât aleargă botul.
struct StareTest: View {
    let joc: Joc, t: TestPerformanta
    var body: some View {
        VStack(spacing: 5) {
            Text(t.fel == .automat ? "Picking graphics…" : "\(Int(t.trecut)) / \(Int(t.fel.rawValue)) s · \(Int(t.fps.rounded())) fps").font(.lux(13)).monospacedDigit().foregroundStyle(.white).umbraText()
            Bara(f: t.trecut / t.fel.rawValue)
            if t.fel != .automat { Button { joc.opresteTest() } label: { Text("Stop").font(.lux(14)).frame(width: 96, height: 44) }.buttonStyle(ButonDiscret(raza: 22)) }
        }.padding(.horizontal, 30).padding(.bottom, 10).frame(maxHeight: .infinity, alignment: .bottom)
    }
}
