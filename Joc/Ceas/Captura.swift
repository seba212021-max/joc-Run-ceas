import Foundation
import RunnerCore

/// Pornirea într-o stare anume, pentru capturile din simulator (`-captura 1 …`). Nu atinge salvarea adevărată.
enum Captura {
    private static let d = UserDefaults.standard
    static let activa = d.bool(forKey: "captura")
    private static func intreg(_ k: String) -> Int? { activa && d.object(forKey: k) != nil ? d.integer(forKey: k) : nil }
    static let samanta = intreg("samanta").map { UInt64($0) }, salt = activa && d.object(forKey: "salt") != nil ? d.double(forKey: "salt") : nil
    static let bot = activa && d.bool(forKey: "bot"), facilitate = intreg("facilitate"), parte = intreg("parte"), aa = intreg("aa")
    static let ecran = activa ? d.string(forKey: "ecran") : nil, stare = activa ? d.string(forKey: "stare") : nil
    static let hudSK = activa && d.string(forKey: "hud") == "sk"
    static let folder: URL? = activa ? .temporaryDirectory.appending(path: "captura") : nil

    /// Un progres de probă: „nou”, „mijloc” sau „tot”.
    static func progres(_ p: inout Progres) {
        guard activa else { return }
        p = Progres(); p.tutorialFacut = true; p.setari.calitateMasurata = 2; p.setari.sunet = false; p.setari.muzica = false
        let l = intreg("lume") ?? 0, tot = d.string(forKey: "progres") == "tot", gol = d.string(forKey: "progres") == "nou"
        if gol { p.tutorialFacut = false; return }
        p.lumi = tot ? 10 : l + 1; p.personaje = p.lumi; p.lume = Lume(rawValue: l)!; p.personaj = intreg("personaj") ?? min(l, p.personaje - 1); p.personaje = max(p.personaje, p.personaj + 1)
        let c = intreg("costum") ?? 0; p.costume[p.personaj][c] = true; p.costumAles[p.personaj] = c
        p.aur = 4860 * (l + 1); p.diamante = 37 + 60 * l; p.chei = 6; p.fragmente = 24; p.niveluri = [4, 3, 3, 2, 1]; p.seturi = 7; p.misiuni[0].progres = 6; p.misiuni[1].progres = 150; p.recordScor = 48_210; p.recordMetri = 1874; p.curse = 63
        let n = intreg("nivel")
        for f in Facilitate.toate where f.lume.rawValue <= l { for i in f.parti.indices { p.cladiri[f.id][i] = n ?? (f.lume.rawValue < l ? 5 : [3, 2, 4, 1, 3, 2][i]) } }
        if tot { for f in Facilitate.toate { for i in f.parti.indices { p.cladiri[f.id][i] = 5 } }; p.prestigiu = 3; p.diamante = 640 }
        if n == nil, !tot, let f = Facilitate.din(p.lume).first { p.santiere[f.id][1] = Date().timeIntervalSince1970 + 95 }
    }
    @MainActor static func pregateste(_ j: Joc) {
        guard activa else { return }
        let e: [String: Ecran] = ["meniu": .meniu, "cladiri": .cladiri, "lumi": .lumi, "personaje": .personaje, "puteri": .puteri, "cufere": .cufere, "misiuni": .misiuni, "provocari": .provocari, "insigne": .insigne, "setari": .setari, "test": .test]
        switch ecran {
        case "cursa": j.start(d.bool(forKey: "greu") ? .test : .normal)
        case "tutorial": j.start(.tutorial)
        case "perf": j.ruleazaTest(.automat)
        case let x?: if let q = e[x] { j.ecran = q }
        default: break
        }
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
