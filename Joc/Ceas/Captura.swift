import Foundation
import Regie
import RunnerCore

/// Pornirea într-o stare anume, pentru capturile din simulator (`-captura 1 …`). Nu atinge salvarea adevărată.
enum Captura {
    private static let d = UserDefaults.standard
    static let activa = d.bool(forKey: "captura")
    private static func intreg(_ k: String) -> Int? { activa && d.object(forKey: k) != nil ? d.integer(forKey: k) : nil }
    static let samanta = intreg("samanta").map { UInt64($0) }, salt = activa && d.object(forKey: "salt") != nil ? d.double(forKey: "salt") : nil
    static let bot = activa && d.bool(forKey: "bot"), facilitate = intreg("facilitate"), parte = intreg("parte"), aa = intreg("aa")
    static let ecran = activa ? d.string(forKey: "ecran") : nil, stare = activa ? d.string(forKey: "stare") : nil
    static let jos = activa && d.bool(forKey: "jos"), pana = activa ? d.string(forKey: "pana") : nil, inca = activa ? d.double(forKey: "inca") : 0
    static let toate = activa && d.bool(forKey: "toate")
    /// Deschide cufărul la nesfârșit; cu 2 îl lasă deschis, pentru captură.
    static let cufar = intreg("cufar") ?? 0
    /// Trece prin toate meniurile, câte unul la 0,4 s. Pe rândul lui: cu două `&&` în aceeași declarație statică, compilatorul (6.2) îi dă celei de-a doua valoarea primei.
    static let plimba = activa && d.bool(forKey: "plimba")
    /// A câta schimbare de ecran a plimbării este pe ecran; -1 în afara ei. Citit de pe firul de randare, numai ca reper.
    nonisolated(unsafe) static var pas = -1
    static let proba = intreg("proba")
    /// Deschide de la început primul text cu detalii de pe ecran.
    static let detalii = activa && d.bool(forKey: "detalii")
    static let hudSK = activa && d.string(forKey: "hud") == "sk"
    static let secunde = activa ? d.double(forKey: "masoara") : 0, lumeTest = intreg("lume").flatMap { Lume(rawValue: $0) }
    static let folder: URL? = activa ? .temporaryDirectory.appending(path: "captura") : nil

    /// `-fara praf,contur` oprește îmbunătățirile numite; `-fara tot` le oprește pe toate.
    static func grafica() {
        if activa, let f = d.string(forKey: "fara") { Grafica.faraCele(f) }
    }
    /// Un progres de probă: „nou”, „mijloc” sau „tot”.
    @MainActor static func progres(_ p: inout Progres) {
        guard activa else { return }
        p = Progres(); p.tutorialFacut = true; p.setari.calitateMasurata = 2; p.setari.sunet = false; p.setari.muzica = false
        let l = intreg("lume") ?? 0, tot = d.string(forKey: "progres") == "tot", gol = d.string(forKey: "progres") == "nou"
        if gol { p.tutorialFacut = false; return }
        p.lumi = tot ? 10 : l + 1; p.personaje = p.lumi; p.lume = Lume(rawValue: l)!; p.personaj = intreg("personaj") ?? min(l, p.personaje - 1); p.personaje = max(p.personaje, p.personaj + 1)
        let c = intreg("costum") ?? 0; p.costume[p.personaj][c] = true; p.costumAles[p.personaj] = c
        p.aur = 4860 * (l + 1); p.diamante = 37 + 60 * l; p.chei = 6; p.fragmente = 24; p.niveluri = [4, 3, 3, 2, 1]; p.seturi = 7; p.misiuni[0].progres = 6; p.misiuni[1].progres = 150; p.recordScor = 48_210; p.recordMetri = 1874; p.curse = 63
        if d.bool(forKey: "sarac") { p.aur = 120 }
        if d.bool(forKey: "plin") { p.aur = 99_999; p.diamante = 9_999 }
        let n = intreg("nivel")
        for f in Facilitate.toate where f.lume.rawValue <= l { for i in f.parti.indices { p.cladiri[f.id][i] = n ?? (f.lume.rawValue < l ? 5 : [3, 2, 4, 1, 3, 2][i]) } }
        if tot { for f in Facilitate.toate { for i in f.parti.indices { p.cladiri[f.id][i] = 5 } }; p.prestigiu = 3; p.diamante = 640 }
        if let r = intreg("prestigiu") { p.prestigiu = r }
        if n == nil, !tot, let f = Facilitate.din(p.lume).first { p.santiere[f.id][1] = Date().timeIntervalSince1970 + 95 }
        // totul în așteptare: cufere, provocare, o lucrare lungă, fără bani
        if d.bool(forKey: "asteapta") {
            let acum = Magazin.acum
            p.urmatorulGratuit = acum + 21_500; p.ziCufar = Magazin.zi; p.ziProvocare = Magazin.zi; p.chei = 0; p.fragmente = 0; p.aur = 120; p.diamante = 3
            if n == nil, let f = Facilitate.din(p.lume).first { p.santiere[f.id][1] = acum + 2390 }
        }
    }
    /// Aleargă fără desenare până apare ceva anume; cursa se oprește apoi pe loc, ca poza să fie aceeași de fiecare dată.
    static func cauta(_ s: Partida) -> Bool {
        guard let pana else { return false }
        let c = s.cursa
        func gasit() -> Bool {
            switch pana {
            case "sef": return c.sef.activ && c.sef.viata < 3
            case "hot": return c.hot.activ && c.hot.decalaj < 9
            case "avion": return c.puteri[Putere.avion.rawValue] > 0
            default: return true
            }
        }
        while !gasit(), c.faza == .alearga, c.timp < 600 { s.pas(1.0 / 60) }
        var t = 0.0
        while t < inca, c.faza == .alearga { s.pas(1.0 / 60); t += 1.0 / 60 }
        return true
    }
    /// Scrie fiecare schimbare de ecran în Documents/ecrane.txt, ca CI-ul să vadă ce ecran a fost fotografiat.
    static func noteaza(_ e: Ecran) {
        guard activa, !plimba else { return }
        let f = URL.documentsDirectory.appending(path: "ecrane.txt"), vechi = (try? String(contentsOf: f, encoding: .utf8)) ?? ""
        try? (vechi + "\(e)\n").write(to: f, atomically: true, encoding: .utf8)
    }
    @MainActor static func pregateste(_ j: Joc) {
        guard activa else { return }
        let e: [String: Ecran] = ["meniu": .meniu, "cladiri": .cladiri, "lumi": .lumi, "personaje": .personaje, "puteri": .puteri, "cufere": .cufere, "misiuni": .misiuni, "provocari": .provocari, "insigne": .insigne, "setari": .setari, "test": .test]
        switch ecran {
        case "cursa": j.start(d.bool(forKey: "greu") ? .test : .normal)
        case "tutorial": j.start(.tutorial)
        case "perf": j.ruleazaTest(.automat)
        case "perf120": j.ruleazaTest(.scurt)
        case "perfgrafica": j.ruleazaTest(.comparatie)
        case let x?: if let q = e[x] { j.ecran = q }
        default: break
        }
        if plimba {
            Task {
                let l: [Ecran] = [.meniu, .cladiri, .personaje, .lumi, .puteri, .cufere, .misiuni, .provocari, .insigne, .setari, .acasa]
                while j.incarca { try? await Task.sleep(for: .milliseconds(100)) }
                for i in 0... { pas = i; j.ecran = l[i % l.count]; try? await Task.sleep(for: .milliseconds(400)) }
            }
        }
        if secunde > 0 { TestPerformanta.masoara(j, secunde) }
        guard let s = stare else { return }
        let cand = d.double(forKey: "cand")
        DispatchQueue.main.asyncAfter(deadline: .now() + (cand > 0 ? cand : 6)) {
            switch s {
            case "pauza": j.pauza()
            case "rezumat": j.renunta()
            case "rebirth": j.rebirth()
            default: break
            }
        }
    }
}
