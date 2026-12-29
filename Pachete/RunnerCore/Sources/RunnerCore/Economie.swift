/// O construcție care se ridică dintr-o ruină. Lumile 1–3 au una, 4–6 două, 7–9 trei, iar lumea 10 are cinci.
public struct Facilitate: Sendable {
    public let id: Int, lume: Lume, nume: String, parti: [String]
    public var principala: Bool { parti.count == 6 }

    public static let toate: [Facilitate] = {
        let l: [(Lume, String, [String])] = [
            (.cartier, "Casa cu atelier", ["Pereții", "Acoperișul", "Ușa și ferestrele", "Atelierul", "Grădina", "Turnulețul"]),
            (.neon, "Sala de jocuri", ["Clădirea", "Firma", "Intrarea", "Jocurile", "Terasa", "Holograma"]),
            (.insula, "Farul", ["Turnul", "Lanterna", "Casa paznicului", "Pontonul", "Barca", "Stâncile"]),
            (.padure, "Casa din copac", ["Copacul", "Căsuța", "Acoperișul", "Scara", "Podul", "Felinarele"]),
            (.padure, "Moara de apă", ["Moara", "Roata", "Iazul"]),
            (.canion, "Gara veche", ["Gara", "Peronul", "Acoperișul", "Locomotiva", "Turnul de apă", "Ceasul"]),
            (.canion, "Salonul", ["Salonul", "Fațada", "Veranda"]),
            (.arctica, "Cabana cu observator", ["Cabana", "Acoperișul", "Cupola", "Telescopul", "Șemineul", "Sania"]),
            (.arctica, "Patinoarul", ["Gheața", "Tribuna", "Luminile"]),
            (.vulcan, "Forja", ["Zidurile", "Cuptorul", "Hornul", "Nicovala", "Macaraua", "Canalele de lavă"]),
            (.vulcan, "Băile termale", ["Bazinul", "Pavilionul", "Izvorul"]),
            (.vulcan, "Turnul cu clopot", ["Turnul", "Clopotul", "Scara"]),
            (.templu, "Templul restaurat", ["Treptele", "Sanctuarul", "Coloanele", "Statuile", "Altarul", "Creasta"]),
            (.templu, "Tabăra arheologilor", ["Corturile", "Săpătura", "Atelierul"]),
            (.templu, "Grădina cu fântână", ["Fântâna", "Florile", "Pergola"]),
            (.nori, "Moara zburătoare", ["Insula", "Turnul", "Aripile", "Casa", "Baloanele", "Podul"]),
            (.nori, "Portul de baloane", ["Platforma", "Balonul", "Depozitul"]),
            (.nori, "Turnul vremii", ["Turnul", "Girueta", "Paratrăsnetul"]),
            (.statie, "Cupola orbitală", ["Baza", "Cupola", "Inelul", "Laboratorul", "Panourile", "Farul"]),
            (.statie, "Rampa de lansare", ["Rampa", "Racheta", "Turnul"]),
            (.statie, "Antena", ["Soclul", "Farfuria", "Releele"]),
            (.statie, "Sera spațială", ["Sera", "Plantele", "Lumina"]),
            (.statie, "Reactorul", ["Reactorul", "Inelele", "Scuturile"]),
        ]
        return l.enumerated().map { Facilitate(id: $0, lume: $1.0, nume: $1.1, parti: $1.2) }
    }()
    /// Partea pe care se sprijină alta: întâi baza, apoi restul. La casa din copac, acoperișul și scara au nevoie de căsuță.
    public func cere(_ parte: Int) -> Int? { parte == 0 ? nil : id == 3 && (parte == 2 || parte == 3) ? 1 : 0 }
    public static func din(_ l: Lume) -> [Facilitate] { toate.filter { $0.lume == l } }
}

/// Prețuri, recompense și șanse. Ritmul este verificat prin simulare (`unealta economie`).
public enum Economie {
    public static let niveluriParte = 5
    /// Costul total în aur al tuturor facilităților dintr-o lume.
    public static let totalLume = [11_000, 24_000, 42_000, 72_000, 105_000, 150_000, 215_000, 290_000, 385_000, 560_000]
    static let pondereNivel = [1.0, 1.4, 1.9, 2.5, 3.2]      // suma 10
    /// O parte dintr-o facilitate secundară costă cât șapte zecimi dintr-una a clădirii principale.
    static func pondereParte(_ f: Facilitate) -> Double { f.principala ? 1 : 0.7 }
    static let pondereLume: [Double] = Lume.allCases.map { l in Facilitate.din(l).reduce(0) { $0 + pondereParte($1) * Double($1.parti.count) } }

    /// Aurul crește cu fiecare lume.
    public static func aurLume(_ l: Lume) -> Double { 1 + 0.35 * Double(l.rawValue) }
    /// Rebirth: x2, apoi x3, x4 și tot așa.
    public static func aurRebirth(_ n: Int) -> Double { Double(1 + n) }

    /// Prețul pentru a ridica o parte de la `nivel` la `nivel + 1`.
    public static func costParte(_ f: Facilitate, nivel: Int, prestigiu: Int) -> Int {
        let l = f.lume.rawValue, c = Double(totalLume[l]) * pondereParte(f) / pondereLume[l] * pondereNivel[nivel] / 10 * (1 + 0.5 * Double(prestigiu))
        return max(5, Int((c / 5).rounded()) * 5)
    }
    /// Cât durează lucrarea, în secunde. Primele două niveluri sunt gata pe loc; timpul curge și cu jocul închis.
    public static func durataParte(_ f: Facilitate, nivel: Int) -> Double { [0, 0, 1, 2, 4][nivel] * 60 * Double(1 + f.lume.rawValue) }
    /// Diamante ca să termini pe loc o lucrare începută.
    public static func costGrabire(secunde: Double) -> Int { max(1, Int((secunde / 300).rounded(.up))) }
    /// Diamante ca să primești nivelul pe loc, fără aur și fără așteptare.
    public static func costPremium(_ f: Facilitate, nivel: Int, prestigiu: Int) -> Int {
        max(2, Int((Double(costParte(f, nivel: nivel, prestigiu: prestigiu)) / (110 * aurLume(f.lume) * (1 + 0.5 * Double(prestigiu)))).rounded(.up)))
    }
    /// Diamante pentru deschiderea lumii următoare, după ce toate facilitățile sunt la maximum.
    public static let costLumeUrmatoare = [10, 16, 24, 34, 45, 58, 72, 88, 105]
    public static func costRebirth(_ n: Int) -> Int { 150 + 50 * n }

    public static let nivelMaximPutere = 10
    public static func costPutere(_ p: Putere, nivel: Int) -> (aur: Int, fragmente: Int)? {
        guard p != .scorDublu, nivel < nivelMaximPutere else { return nil }   // scorul dublu are durată fixă
        return (100 + 90 * nivel * nivel, 5 + 6 * nivel)
    }
    /// 0 = de la început; 1 și 2 se cumpără; 3 = legendar, după clădirea a zecea.
    public static let costCostum = [0, 20, 45, 90]
    public static let multiplicatorMaxim = 30
}

/// Insigna primită la fiecare rebirth; după ultimul nume, seria continuă cu numere.
public struct Insigna: Sendable, Equatable {
    public let nume: String
    /// Combinație unică: forma, culoarea și câte stele are.
    public let forma: Int, culoare: Int, stele: Int
    public static let nume = ["Pana de bronz", "Pana de argint", "Pana de aur", "Inima de rubin", "Scutul de safir", "Steaua de smarald", "Coroana de ametist", "Cometa", "Fulgerul", "Soarele", "Luna plină", "Galaxia"]
    /// `n` începe de la 1.
    public init(_ n: Int) {
        let i = max(1, n) - 1
        nume = i < Self.nume.count ? Self.nume[i] : "Legenda \(i - Self.nume.count + 1)"
        forma = i % 6; culoare = (i + i / 6) % 12; stele = 1 + i / 12
    }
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
        let c = intrOCursa ? " într\u{2011}o cursă" : ""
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
