/// Mișcarea și contactele alergătorului. Același cod este folosit de joc, de bot și de verificatorul de trasee.
public struct Alergator: Sendable {
    public enum Contact: Equatable, Sendable { case nimic, lateral, frontal(Int) }

    public var s = 0.0
    public var x = 0.0
    public var y = 0.0
    public var vy = 0.0
    public var banda = 1
    public var bandaVeche = 1
    public var peSol = true
    /// Timp rămas din alunecare.
    public var alunecare = 0.0
    public var alunecaLaSol = false
    public var saritCerut = 0.0
    public var gratie = 0.0
    public var zboara = false
    public var peGheata = false
    /// Ultima zonă de vânt sau trambulină folosită, ca să acționeze o singură dată.
    public var ultimaZona: Int32 = -1
    // semnale pentru evenimente, valabile un pas
    public var aAterizat = false, aSarit = false, aAlunecat = false, aFostImpins = false, aFostAruncat = false

    public init(s: Double = 0, banda: Int = 1) {
        self.s = s; self.banda = banda; bandaVeche = banda; x = Double(banda - 1) * Reglaje.latimeBanda
    }

    static let semiAdancime = 0.25
    static let semiLatime = 0.95
    static let atingereUsoara = 0.62

    /// Întoarce `true` dacă s-a schimbat ceva (comanda e acceptată).
    @discardableResult
    public mutating func comanda(_ c: Comanda, lume: Lume) -> Bool {
        switch c {
        case .stanga: guard banda > 0 else { return false }; bandaVeche = banda; banda -= 1
        case .dreapta: guard banda < 2 else { return false }; bandaVeche = banda; banda += 1
        case .sus:
            if zboara { return false }
            if peSol || gratie > 0 { sari(lume) } else { saritCerut = Reglaje.memorareComanda }
        case .jos:
            if zboara { return false }
            saritCerut = 0
            if peSol { alunecare = Reglaje.timpAlunecare; aAlunecat = true } else { vy = min(vy, -Reglaje.vitezaCadere); alunecaLaSol = true }
        }
        return true
    }

    mutating func sari(_ lume: Lume) {
        vy = lume.vitezaSaritura; peSol = false; gratie = 0; alunecare = 0; alunecaLaSol = false; saritCerut = 0; aSarit = true
    }

    public mutating func pas(_ dt: Double, viteza: Double, obstacole: ContiguousArray<Obstacol>, deLa la: Int = 0, lume: Lume, invincibil: Bool = false) -> Contact {
        let sVechi = s, xVechi = x
        s += viteza * dt
        aAterizat = false; aFostImpins = false; aFostAruncat = false

        // lateral
        let tinta = Double(banda - 1) * Reglaje.latimeBanda
        let vx = Reglaje.latimeBanda / (Reglaje.timpBanda * (peGheata ? 1.9 : 1))
        if x < tinta { x = min(tinta, x + vx * dt) } else if x > tinta { x = max(tinta, x - vx * dt) }

        // obstacolele din dreptul alergătorului
        var sol = 0.0, contact = Contact.nimic, gheata = false
        let aluneca = alunecare > 0 || alunecaLaSol
        var i = la
        while i < obstacole.count {
            let o = obstacole[i]
            defer { i += 1 }
            if s < o.z - o.rampa - Self.semiAdancime { continue }
            if s > o.sfarsit + Self.semiAdancime { continue }
            switch o.fel {
            case .gheata: gheata = true; continue
            case .vant:
                if ultimaZona != o.id, !zboara, s >= o.z {
                    ultimaZona = o.id
                    let nou = banda + Int(o.directie)
                    if (0...2).contains(nou) { bandaVeche = banda; banda = nou; aFostImpins = true }
                }
                continue
            default: break
            }
            let dx = abs(x - o.x)
            guard dx < Self.semiLatime else { continue }
            if o.fel == .trambulina {
                if peSol, ultimaZona != o.id, s >= o.z {
                    ultimaZona = o.id
                    vy = lume.vitezaSaritura * 1.62; peSol = false; alunecare = 0; alunecaLaSol = false; aFostAruncat = true
                }
                continue
            }
            if o.fel == .platforma {
                let sus = Obstacol.inaltimePlatforma
                if s < o.z, o.rampa > 0 {        // pe rampă
                    sol = max(sol, sus * min(1, max(0, (s - (o.z - o.rampa)) / o.rampa)))
                    continue
                }
                if y >= sus - 0.45 { sol = max(sol, sus); continue }
            }
            guard !invincibil, !zboara, Self.loveste(o.fel, y: y, peSol: peSol, aluneca: aluneca) else { continue }
            if o.fel == .groapa {
                // pe marginea laterală nu cazi
                if dx < Self.atingereUsoara, s > o.z + 0.15, s < o.sfarsit - 0.1 { contact = .frontal(i) }
                continue
            }
            let eraInDrept = sVechi >= o.z - Self.semiAdancime
            let seApropie = dx < abs(xVechi - o.x)
            if eraInDrept && seApropie || dx >= Self.atingereUsoara {
                // atingere laterală: înapoi pe banda de pe care veneai
                if banda == Int(o.banda) { if eraInDrept { x = xVechi }; banda = bandaVeche; bandaVeche = banda }
                if contact == .nimic { contact = .lateral }
            } else { contact = .frontal(i) }
        }
        peGheata = gheata

        // vertical
        if zboara { return .nimic }
        alunecare = max(0, alunecare - dt); saritCerut = max(0, saritCerut - dt); gratie = max(0, gratie - dt)
        if peSol {
            if sol < y - 0.05 { peSol = false; vy = 0; gratie = Reglaje.gratieMargine } else { y = sol }
        }
        if !peSol {
            vy -= lume.gravitatie * dt
            y += vy * dt
            if y <= sol, vy <= 0 {
                y = sol; vy = 0; peSol = true; aAterizat = true; gratie = 0
                if alunecaLaSol { alunecaLaSol = false; alunecare = Reglaje.timpAlunecare; aAlunecat = true }
                if saritCerut > 0 { sari(lume) }
            }
        }
        return contact
    }

    @inline(__always)
    static func loveste(_ f: Fel, y: Double, peSol: Bool, aluneca: Bool) -> Bool {
        switch f {
        case .jos: return y < 0.7
        case .inalt: return y < 2.5 && !(aluneca && y < 0.35)
        case .plin: return y < 2.8
        case .groapa: return peSol && y < 0.05
        case .platforma: return y < Obstacol.inaltimePlatforma - 0.45
        default: return false
        }
    }
}
