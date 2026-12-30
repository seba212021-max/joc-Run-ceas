/// O construcție care se ridică dintr-o ruină. Lumile 1–3 au una, 4–6 două, 7–9 trei, iar lumea 10 are cinci.
public struct Facilitate: Sendable {
    public let id: Int, lume: Lume, nume: String, parti: [String]
    public var principala: Bool { parti.count == 6 }

    public static let toate: [Facilitate] = {
        let l: [(Lume, String, [String])] = [
            (.cartier, "House with workshop", ["Walls", "Roof", "Door and windows", "Workshop", "Garden", "Turret"]),
            (.neon, "Arcade", ["Building", "Sign", "Entrance", "Games", "Terrace", "Hologram"]),
            (.insula, "Lighthouse", ["Tower", "Lantern", "Keeper's house", "Pier", "Boat", "Rocks"]),
            (.padure, "Treehouse", ["Tree", "Cabin", "Roof", "Ladder", "Bridge", "Lanterns"]),
            (.padure, "Watermill", ["Mill", "Wheel", "Pond"]),
            (.canion, "Old station", ["Station", "Platform", "Roof", "Locomotive", "Water tower", "Clock"]),
            (.canion, "Saloon", ["Saloon", "Facade", "Porch"]),
            (.arctica, "Observatory cabin", ["Cabin", "Roof", "Dome", "Telescope", "Fireplace", "Sled"]),
            (.arctica, "Ice rink", ["Ice", "Stands", "Lights"]),
            (.vulcan, "Forge", ["Walls", "Furnace", "Chimney", "Anvil", "Crane", "Lava channels"]),
            (.vulcan, "Hot springs", ["Pool", "Pavilion", "Spring"]),
            (.vulcan, "Bell tower", ["Tower", "Bell", "Stairs"]),
            (.templu, "Restored temple", ["Steps", "Sanctuary", "Columns", "Statues", "Altar", "Crest"]),
            (.templu, "Archaeologists' camp", ["Tents", "Dig site", "Workshop"]),
            (.templu, "Fountain garden", ["Fountain", "Flowers", "Pergola"]),
            (.nori, "Flying windmill", ["Island", "Tower", "Sails", "House", "Balloons", "Bridge"]),
            (.nori, "Balloon port", ["Platform", "Balloon", "Warehouse"]),
            (.nori, "Weather tower", ["Tower", "Weathervane", "Lightning rod"]),
            (.statie, "Orbital dome", ["Base", "Dome", "Ring", "Laboratory", "Panels", "Beacon"]),
            (.statie, "Launch pad", ["Pad", "Rocket", "Tower"]),
            (.statie, "Antenna", ["Base", "Dish", "Relays"]),
            (.statie, "Space greenhouse", ["Greenhouse", "Plants", "Light"]),
            (.statie, "Reactor", ["Reactor", "Rings", "Shields"]),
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
    public static let nume = ["Bronze feather", "Silver feather", "Golden feather", "Ruby heart", "Sapphire shield", "Emerald star", "Amethyst crown", "Comet", "Lightning", "Sun", "Full moon", "Galaxy"]
    /// `n` începe de la 1.
    public init(_ n: Int) {
        let i = max(1, n) - 1
        nume = i < Self.nume.count ? Self.nume[i] : "Legend \(i - Self.nume.count + 1)"
        forma = i % 6; culoare = (i + i / 6) % 12; stele = 1 + i / 12
    }
}

public enum Cufar: String, Codable, CaseIterable, Sendable {
    case gratuit, zilnic, diamant, dinCursa

    public var nume: String {
        switch self { case .gratuit: "Free chest"; case .zilnic: "Daily chest"; case .diamant: "Diamond chest"; case .dinCursa: "Ciordilă's chest" }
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
        var t = "Guaranteed: \(c.aur.lowerBound)–\(c.aur.upperBound) gold, \(c.fragmente.lowerBound)–\(c.fragmente.upperBound) fragments."
        let d = c.diamante.lowerBound == c.diamante.upperBound ? "\(c.diamante.lowerBound)" : "\(c.diamante.lowerBound)–\(c.diamante.upperBound)"
        t += c.sansaDiamante >= 1 ? " Guaranteed: \(d) diamonds." : " \(Int(c.sansaDiamante * 100))%: \(d) diamond\(c.diamante.upperBound > 1 ? "s" : "")."
        if c.sansaCheie > 0 { t += " \(Int(c.sansaCheie * 100))%: 1 key." }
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
        .init(nume: "Zori", descriere: "red panda, courier"), .init(nume: "Pixi", descriere: "bat DJ"), .init(nume: "Coral", descriere: "surfer otter"),
        .init(nume: "Ghindă", descriere: "explorer hedgehog"), .init(nume: "Rocco", descriere: "armadillo miner"), .init(nume: "Fulg", descriere: "young walrus"),
        .init(nume: "Jar", descriere: "blacksmith salamander"), .init(nume: "Kiko", descriere: "archaeologist tapir"), .init(nume: "Brisa", descriere: "pilot pelican"), .init(nume: "Nova", descriere: "astronaut axolotl"),
    ]
    public static let costume: [[String]] = [
        ["Courier", "Winter postman", "Night courier", "Golden panda"], ["DJ", "Neon pink", "Disco", "Crystal bat"], ["Surfer", "Lifeguard", "Pirate", "Sea pearl"],
        ["Explorer", "Scout", "Beekeeper", "Royal hedgehog"], ["Miner", "Sheriff", "Firefighter", "Topaz armor"], ["Red beanie", "Skier", "Fisherman", "Ice tusks"],
        ["Blacksmith", "Alchemist", "Welder", "Solar salamander"], ["Archaeologist", "Professor", "Guard", "Jade mask"], ["Pilot", "Retro aviator", "Sailor", "Golden wings"], ["Astronaut", "Engineer", "Robot", "Nebula"],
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
        let c = intrOCursa ? " in one run" : "", ori = tinta == 1 ? "once" : "\(tinta) times"
        func n(_ unul: String) -> String { "\(tinta) \(unul)\(tinta == 1 ? "" : "s")" }
        switch contor {
        case .metri: return "Run \(tinta) m\(c)"
        case .aur: return "Collect \(tinta) gold\(c)"
        case .sarituri: return "Jump \(ori)\(c)"
        case .alunecari: return "Slide \(ori)\(c)"
        case .mutari: return "Change lanes \(ori)\(c)"
        case .puteri: return "Pick up \(n("power-up"))\(c)"
        case .magneti: return "Pick up \(n("magnet"))\(c)"
        case .avioane: return "Fly \(ori)\(c)"
        case .bombe: return "Kick \(n("blue bomb"))\(c)"
        case .sefi: return tinta == 1 ? "Defeat a boss\(c)" : "Defeat \(tinta) bosses\(c)"
        case .hoti: return "Catch Ciordilă \(ori)\(c)"
        case .bonusuri: return "Enter the bonus zone \(ori)\(c)"
        case .puncte: return "Pass \(n("checkpoint"))\(c)"
        case .metriFaraMagnet: return "\(tinta) m without a magnet"
        case .metriFaraAtingere: return "\(tinta) m without a single hit"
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
