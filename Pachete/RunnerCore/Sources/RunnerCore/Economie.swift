/// Prețuri, recompense și șanse. Ritmul este verificat prin simulare (`unealta economie`).
public enum Economie {
    public static let parti = 6, niveluriParte = 5
    /// Costul total al fiecărei clădiri.
    public static let totalCladire = [11_000, 15_500, 21_000, 28_000, 36_500, 47_000, 60_000, 76_000, 95_000, 118_000]
    static let pondereNivel = [1.0, 1.4, 1.9, 2.5, 3.2]      // suma 10

    /// Prețul pentru a ridica o parte de la `nivel` la `nivel + 1`.
    public static func costParte(lume: Lume, nivel: Int, prestigiu: Int) -> Int {
        let c = Double(totalCladire[lume.rawValue]) / Double(parti) * pondereNivel[nivel] / 10 * (1 + 0.5 * Double(prestigiu))
        return Int((c / 5).rounded()) * 5
    }
    public static let nivelMaximPutere = 10
    public static func costPutere(_ p: Putere, nivel: Int) -> (aur: Int, fragmente: Int)? {
        guard p != .scorDublu, nivel < nivelMaximPutere else { return nil }   // scorul dublu are durată fixă
        return (100 + 90 * nivel * nivel, 5 + 6 * nivel)
    }
    /// 0 = de la început; 1 și 2 se cumpără; 3 = legendar, după clădirea a zecea.
    public static let costCostum = [0, 20, 45, 90]
    public static let bonusPrestigiu = 0.25
    public static let multiplicatorMaxim = 30
}

public enum Cufar: String, Codable, CaseIterable, Sendable {
    case gratuit, zilnic, diamant, dinCursa

    public var nume: String {
        switch self { case .gratuit: "Cufăr gratuit"; case .zilnic: "Cufăr zilnic"; case .diamant: "Cufăr de diamante"; case .dinCursa: "Cufărul lui Ciordilă" }
    }
    public static let cheiPentruDiamant = 3
    public static let pauzaGratuit = 6.0 * 3600

    public struct Continut: Sendable { public var aur: ClosedRange<Int>, fragmente: ClosedRange<Int>, diamante: ClosedRange<Int>, sansaDiamante: Double, sansaCheie: Double }
    public var continut: Continut {
        switch self {
        case .gratuit: Continut(aur: 80...200, fragmente: 3...6, diamante: 1...1, sansaDiamante: 0.15, sansaCheie: 0.30)
        case .zilnic: Continut(aur: 200...450, fragmente: 6...10, diamante: 1...3, sansaDiamante: 0.50, sansaCheie: 0.50)
        case .diamant: Continut(aur: 350...800, fragmente: 10...16, diamante: 4...8, sansaDiamante: 1, sansaCheie: 0)
        case .dinCursa: Continut(aur: 40...120, fragmente: 2...5, diamante: 1...1, sansaDiamante: 0.12, sansaCheie: 0.15)
        }
    }
    /// Textul cu șansele, afișat înainte de deschidere.
    public var sanse: String {
        let c = continut
        var t = "Sigur: \(c.aur.lowerBound)–\(c.aur.upperBound) aur, \(c.fragmente.lowerBound)–\(c.fragmente.upperBound) fragmente."
        let d = c.diamante.lowerBound == c.diamante.upperBound ? "\(c.diamante.lowerBound)" : "\(c.diamante.lowerBound)–\(c.diamante.upperBound)"
        t += c.sansaDiamante >= 1 ? " Sigur: \(d) diamante." : " \(Int(c.sansaDiamante * 100))%: \(d) diamant\(c.diamante.upperBound > 1 ? "e" : "")."
        if c.sansaCheie > 0 { t += " \(Int(c.sansaCheie * 100))%: o cheie." }
        return t
    }
}

public struct Recompensa: Codable, Equatable, Sendable {
    public var aur = 0, diamante = 0, chei = 0, fragmente = 0
    public init(aur: Int = 0, diamante: Int = 0, chei: Int = 0, fragmente: Int = 0) { self.aur = aur; self.diamante = diamante; self.chei = chei; self.fragmente = fragmente }
}

public struct Personaj: Sendable {
    public let nume: String, descriere: String
    public static let toate: [Personaj] = [
        .init(nume: "Zori", descriere: "panda roșu, curier"), .init(nume: "Pixi", descriere: "liliac DJ"), .init(nume: "Coral", descriere: "vidră surferă"),
        .init(nume: "Ghindă", descriere: "arici explorator"), .init(nume: "Rocco", descriere: "armadillo miner"), .init(nume: "Fulg", descriere: "morsă tânără"),
        .init(nume: "Jar", descriere: "salamandră fierar"), .init(nume: "Kiko", descriere: "tapir arheolog"), .init(nume: "Brisa", descriere: "pelican pilot"), .init(nume: "Nova", descriere: "axolotl astronaut"),
    ]
    public static let costume: [[String]] = [
        ["Curier", "Poștaș de iarnă", "Curier de noapte", "Pandă de aur"], ["DJ", "Neon roz", "Disco", "Liliac de cristal"], ["Surfer", "Salvamar", "Pirat", "Perla mării"],
        ["Explorator", "Cercetaș", "Apicultor", "Arici regal"], ["Miner", "Șerif", "Pompier", "Armură de topaz"], ["Căciulă roșie", "Schior", "Pescar", "Colți de gheață"],
        ["Fierar", "Alchimist", "Sudor", "Salamandră solară"], ["Arheolog", "Profesor", "Paznic", "Mască de jad"], ["Pilot", "Aviator retro", "Marinar", "Aripi de aur"], ["Astronaut", "Inginer", "Robot", "Nebuloasa"],
    ]
}

public struct Misiune: Codable, Equatable, Sendable {
    public var contor: Contor
    public var tinta: Int
    /// `true` = trebuie făcută într-o singură cursă; altfel se adună.
    public var intrOCursa: Bool
    public var progres = 0
    public var gata: Bool { progres >= tinta }

    public var text: String {
        let c = intrOCursa ? " într-o cursă" : ""
        switch contor {
        case .metri: return "Aleargă \(tinta) m\(c)"
        case .aur: return "Strânge \(tinta) aur\(c)"
        case .sarituri: return "Sari de \(tinta) ori\(c)"
        case .alunecari: return "Alunecă de \(tinta) ori\(c)"
        case .mutari: return "Schimbă banda de \(tinta) ori\(c)"
        case .puteri: return "Ia \(tinta) power-up-uri\(c)"
        case .magneti: return "Ia \(tinta) magneți\(c)"
        case .avioane: return "Zboară de \(tinta) ori\(c)"
        case .bombe: return "Șutează \(tinta) bombe albastre\(c)"
        case .sefi: return tinta == 1 ? "Învinge un șef\(c)" : "Învinge \(tinta) șefi\(c)"
        case .hoti: return "Prinde-l pe Ciordilă de \(tinta) ori\(c)"
        case .bonusuri: return "Intră de \(tinta) ori în zona bonus\(c)"
        case .puncte: return "Treci de \(tinta) puncte de control\(c)"
        case .metriFaraMagnet: return "\(tinta) m fără magnet"
        case .metriFaraAtingere: return "\(tinta) m fără nicio atingere"
        }
    }

    /// Trei misiuni diferite, tot mai grele cu fiecare set terminat.
    static func set(_ nr: Int) -> [Misiune] {
        var z = Zar(UInt64(nr) &* 0x9E37 &+ 5)
        let k = 1 + Double(min(nr, 24)) * 0.16
        func m(_ c: Contor, _ baza: Double, _ rotunjire: Int, _ una: Bool, putere: Double = 1) -> Misiune {
            let t = una ? baza * (1 + (k - 1) * 0.45 * putere) : baza * k
            return Misiune(contor: c, tinta: max(1, Int(t / Double(rotunjire)) * rotunjire), intrOCursa: una)
        }
        let usoare = [m(.sarituri, 20, 5, false), m(.alunecari, 15, 5, false), m(.mutari, 50, 10, false), m(.aur, 500, 50, false), m(.metri, 2000, 100, false), m(.puncte, 3, 1, false)]
        let medii = [m(.puteri, 3, 1, false), m(.hoti, 2, 1, false), m(.bombe, 2, 1, false), m(.magneti, 1, 1, false), m(.avioane, 1, 1, false), m(.bonusuri, 1, 1, false)]
        let grele = [m(.metri, 500, 50, true), m(.aur, 200, 20, true), m(.metriFaraMagnet, 400, 50, true), m(.metriFaraAtingere, 350, 50, true), m(.sefi, 1, 1, false), m(.sarituri, 12, 1, true)]
        if nr == 0 { return [Misiune(contor: .sarituri, tinta: 10, intrOCursa: false), Misiune(contor: .aur, tinta: 150, intrOCursa: false), Misiune(contor: .metri, tinta: 300, intrOCursa: true)] }
        return [usoare[z.intreg(usoare.count)], medii[z.intreg(medii.count)], grele[z.intreg(grele.count)]]
    }
}
