/// Tot ce ține minte jocul între curse. Fiecare modificare trece prin funcțiile de aici.
public struct Progres: Codable, Equatable, Sendable {
    public static let versiune = 2

    public var aur = 0, diamante = 0, chei = 2, fragmente = 0
    public var cladiri = [[Int]](repeating: [Int](repeating: 0, count: Economie.parti), count: 10)
    /// Câte lumi și personaje sunt deschise.
    public var lumi = 1, personaje = 1
    public var prestigiu = 0
    public var lume = Lume.cartier, personaj = 0
    public var costume = [[Bool]](repeating: [true, false, false, false], count: 10)
    public var costumAles = [Int](repeating: 0, count: 10)
    public var niveluri = [1, 1, 1, 1, 1]
    public var victoriiSef = [Int](repeating: 0, count: 10)
    public var recordScor = 0, recordMetri = 0
    public var recordContratimp = [Int](repeating: 0, count: 10)
    public var misiuni = Misiune.set(0), seturi = 0
    public var urmatorulGratuit = 0.0       // secunde de la 1970
    public var ziCufar = 0, ziProvocare = 0
    public var curse = 0, total = [Int](repeating: 0, count: Contor.allCases.count)
    public var tutorialFacut = false
    public var legendare = false
    public var setari = Setari()

    public struct Setari: Codable, Equatable, Sendable {
        public var sunet = true, muzica = true, vibratii = true, coroana = false
        /// `nil` = alege jocul singur.
        public var calitate: Int? = nil
        public init() {}
        public init(from d: Decoder) throws {
            let c = try d.container(keyedBy: CodingKeys.self)
            sunet = try c.decodeIfPresent(Bool.self, forKey: .sunet) ?? true
            muzica = try c.decodeIfPresent(Bool.self, forKey: .muzica) ?? true
            vibratii = try c.decodeIfPresent(Bool.self, forKey: .vibratii) ?? true
            coroana = try c.decodeIfPresent(Bool.self, forKey: .coroana) ?? false
            calitate = try c.decodeIfPresent(Int.self, forKey: .calitate)
        }
    }

    public init() {}

    /// Câmpurile care lipsesc primesc valoarea de început, deci o salvare mai veche se deschide mereu.
    public init(from d: Decoder) throws {
        self.init()
        let c = try d.container(keyedBy: CodingKeys.self)
        func ia<T: Decodable>(_ k: CodingKeys, _ v: inout T) throws { if let x = try c.decodeIfPresent(T.self, forKey: k) { v = x } }
        try ia(.aur, &aur); try ia(.diamante, &diamante); try ia(.chei, &chei); try ia(.fragmente, &fragmente)
        try ia(.cladiri, &cladiri); try ia(.lumi, &lumi); try ia(.personaje, &personaje); try ia(.prestigiu, &prestigiu)
        try ia(.lume, &lume); try ia(.personaj, &personaj); try ia(.costume, &costume); try ia(.costumAles, &costumAles)
        try ia(.niveluri, &niveluri); try ia(.victoriiSef, &victoriiSef); try ia(.recordScor, &recordScor); try ia(.recordMetri, &recordMetri)
        try ia(.recordContratimp, &recordContratimp); try ia(.misiuni, &misiuni); try ia(.seturi, &seturi)
        try ia(.urmatorulGratuit, &urmatorulGratuit); try ia(.ziCufar, &ziCufar); try ia(.ziProvocare, &ziProvocare)
        try ia(.curse, &curse); try ia(.total, &total); try ia(.tutorialFacut, &tutorialFacut); try ia(.legendare, &legendare); try ia(.setari, &setari)
        repara()
    }

    /// Aduce valorile în limite, ca un fișier ciudat să nu poată bloca jocul.
    mutating func repara() {
        func lung<T>(_ a: [T], _ n: Int, _ gol: T) -> [T] { Array((a + [T](repeating: gol, count: max(0, n - a.count))).prefix(n)) }
        aur = max(0, aur); diamante = max(0, diamante); chei = max(0, chei); fragmente = max(0, fragmente)
        cladiri = lung(cladiri, 10, []).map { lung($0, Economie.parti, 0).map { min(Economie.niveluriParte, max(0, $0)) } }
        lumi = min(10, max(1, lumi)); personaje = min(10, max(1, personaje)); prestigiu = max(0, prestigiu)
        if lume.rawValue >= lumi { lume = .cartier }
        if !(0..<personaje).contains(personaj) { personaj = 0 }
        costume = lung(costume, 10, [true]).map { var r = lung($0, 4, false); r[0] = true; return r }
        costumAles = lung(costumAles, 10, 0).enumerated().map { (0..<4).contains($1) && costume[$0][$1] ? $1 : 0 }
        niveluri = lung(niveluri, 5, 1).map { min(Economie.nivelMaximPutere, max(1, $0)) }
        victoriiSef = lung(victoriiSef, 10, 0); recordContratimp = lung(recordContratimp, 10, 0); total = lung(total, Contor.allCases.count, 0)
        seturi = max(0, seturi)
        if misiuni.count != 3 { misiuni = Misiune.set(seturi) }
    }

    // MARK: Clădiri

    public func nivelCladire(_ l: Lume) -> Int { cladiri[l.rawValue].reduce(0, +) }
    public func terminata(_ l: Lume) -> Bool { nivelCladire(l) == Economie.parti * Economie.niveluriParte }
    public func costParte(_ l: Lume, _ parte: Int) -> Int? {
        let n = cladiri[l.rawValue][parte]
        return n < Economie.niveluriParte && l.rawValue < lumi ? Economie.costParte(lume: l, nivel: n, prestigiu: prestigiu) : nil
    }
    public enum Deblocare: Equatable, Sendable { case nimic, lume(Lume), legendare }

    /// `nil` dacă nu se poate cumpăra.
    public mutating func construieste(_ l: Lume, _ parte: Int) -> Deblocare? {
        guard let c = costParte(l, parte), aur >= c else { return nil }
        aur -= c; cladiri[l.rawValue][parte] += 1
        guard terminata(l) else { return .nimic }
        if l == .statie { let prima = !legendare; legendare = true; return prima ? .legendare : .nimic }
        guard lumi == l.rawValue + 1 else { return .nimic }
        lumi += 1; personaje = max(personaje, lumi)
        return .lume(Lume(rawValue: l.rawValue + 1)!)
    }
    public var multiplicator: Double {
        let niveluri = Lume.allCases.reduce(0) { $0 + nivelCladire($1) }
        return Double(min(Economie.multiplicatorMaxim, 1 + seturi)) * (1 + 0.01 * Double(niveluri))
    }

    // MARK: Prestigiu

    public var poatePrestigiu: Bool { Lume.allCases.allSatisfy(terminata) }
    public mutating func faPrestigiu() -> Bool {
        guard poatePrestigiu else { return false }
        prestigiu += 1
        cladiri = Progres().cladiri
        return true
    }

    // MARK: Upgrade-uri, personaje, costume

    public mutating func amelioreaza(_ p: Putere) -> Bool {
        guard let c = Economie.costPutere(p, nivel: niveluri[p.rawValue]), aur >= c.aur, fragmente >= c.fragmente else { return false }
        aur -= c.aur; fragmente -= c.fragmente; niveluri[p.rawValue] += 1
        return true
    }
    public mutating func alegePersonaj(_ i: Int) -> Bool { guard (0..<personaje).contains(i) else { return false }; personaj = i; return true }
    public mutating func alegeLume(_ l: Lume) -> Bool { guard l.rawValue < lumi else { return false }; lume = l; return true }
    /// Alege costumul sau îl cumpără dacă se poate.
    public mutating func costum(_ p: Int, _ c: Int) -> Bool {
        guard (0..<personaje).contains(p), (0..<4).contains(c), c < 3 || legendare else { return false }
        if !costume[p][c] {
            guard diamante >= Economie.costCostum[c] else { return false }
            diamante -= Economie.costCostum[c]; costume[p][c] = true
        }
        costumAles[p] = c
        return true
    }

    // MARK: Cufere

    public func poateDeschide(_ c: Cufar, acum: Double, zi: Int) -> Bool {
        switch c {
        case .gratuit: acum >= urmatorulGratuit || urmatorulGratuit > acum + Cufar.pauzaGratuit   // ceasul dat înapoi nu blochează cufărul
        case .zilnic: zi != ziCufar
        case .diamant: chei >= Cufar.cheiPentruDiamant
        case .dinCursa: true
        }
    }
    public mutating func deschide(_ c: Cufar, acum: Double, zi: Int, zar: inout Zar) -> Recompensa? {
        guard poateDeschide(c, acum: acum, zi: zi) else { return nil }
        switch c {
        case .gratuit: urmatorulGratuit = acum + Cufar.pauzaGratuit
        case .zilnic: ziCufar = zi
        case .diamant: chei -= Cufar.cheiPentruDiamant
        case .dinCursa: break
        }
        let k = c.continut
        func din(_ r: ClosedRange<Int>) -> Int { r.lowerBound + zar.intreg(r.count) }
        var r = Recompensa(aur: din(k.aur), fragmente: din(k.fragmente))
        // recompensele cresc odată cu lumile deschise
        r.aur = Int(Double(r.aur) * (1 + 0.25 * Double(lumi - 1)) * (personaj == Avantaj.cufereBogate.rawValue ? 1.25 : 1))
        if zar.sansa(k.sansaDiamante) { r.diamante = din(k.diamante) }
        if zar.sansa(k.sansaCheie) { r.chei = 1 }
        primeste(r)
        return r
    }
    public mutating func primeste(_ r: Recompensa) { aur += r.aur; diamante += r.diamante; chei += r.chei; fragmente += r.fragmente }

    // MARK: Curse

    public func pregatire(samanta: UInt64, mod: Pregatire.Mod = .normal, zi: Int = 0) -> Pregatire {
        var p = Pregatire(samanta: mod == .zilnic ? UInt64(zi) &* 1_000_003 : samanta, lume: mod == .zilnic ? Lume(rawValue: zi % lumi)! : mod == .test ? .statie : mod == .tutorial ? .cartier : lume)
        p.mod = mod; p.avantaj = Avantaj(rawValue: personaj)!; p.niveluri = niveluri
        p.victoriiSef = victoriiSef[p.lume.rawValue]; p.greutate = Double(min(prestigiu, 4))
        p.multiplicator = multiplicator; p.bonusAur = Double(prestigiu) * Economie.bonusPrestigiu
        return p
    }

    public struct Rezumat: Equatable, Sendable {
        public var scor = 0, metri = 0, aur = 0, diamante = 0, chei = 0
        public var record = false, setTerminat = false, provocareReusita = false
        public var medalie = 0
        public var cufere: [Recompensa] = []
    }
    public static let tintaProvocare = 700
    public static let medalii = [600, 900, 1200]        // metri în 90 s

    /// Adaugă rezultatul unei curse. Cheile cheltuite pe continuări se scad separat, cu `platesteContinuare`.
    public mutating func incheie(_ c: Cursa, zi: Int, zar: inout Zar) -> Rezumat {
        var r = Rezumat()
        guard c.pregatire.mod != .test else { return r }
        if c.pregatire.mod == .tutorial { tutorialFacut = true; aur += Int(c.aur); r.aur = Int(c.aur); return r }
        r.scor = Int(c.scor); r.metri = Int(c.distanta); r.aur = Int(c.aur); r.diamante = c.diamante; r.chei = c.chei
        aur += r.aur; diamante += r.diamante; chei += r.chei
        curse += 1
        r.record = r.scor > recordScor && c.pregatire.mod == .normal
        if c.pregatire.mod == .normal { recordScor = max(recordScor, r.scor); recordMetri = max(recordMetri, r.metri) }
        victoriiSef[c.pregatire.lume.rawValue] += c.contor(.sefi)
        for i in total.indices where i < Contor.metriFaraMagnet.rawValue { total[i] += c.contoare[i] }
        for _ in 0..<c.cufere { if let x = deschide(.dinCursa, acum: 0, zi: zi, zar: &zar) { r.cufere.append(x) } }
        if c.pregatire.mod == .zilnic, r.metri >= Self.tintaProvocare, ziProvocare != zi {
            ziProvocare = zi; r.provocareReusita = true; primeste(Recompensa(aur: 200, diamante: 3, chei: 1))
        }
        if c.pregatire.mod == .contratimp {
            let l = c.pregatire.lume.rawValue
            func medalie(_ m: Int) -> Int { Self.medalii.filter { m >= $0 }.count }
            let vechi = medalie(recordContratimp[l]); r.medalie = medalie(r.metri)
            if r.medalie > vechi { diamante += 2 * (r.medalie - vechi) }
            if r.metri > recordContratimp[l] { recordContratimp[l] = r.metri; r.record = true }
        }
        for i in misiuni.indices where !misiuni[i].gata {
            let v = c.contor(misiuni[i].contor)
            misiuni[i].progres = min(misiuni[i].tinta, misiuni[i].intrOCursa ? max(misiuni[i].progres, v) : misiuni[i].progres + v)
        }
        if misiuni.allSatisfy(\.gata) {
            seturi += 1; r.setTerminat = true
            primeste(Recompensa(aur: 150 + 25 * min(seturi, 20), diamante: 2, chei: 1))
            misiuni = Misiune.set(seturi)
        }
        return r
    }
    public mutating func platesteContinuare(_ cost: Int) -> Bool { guard chei >= cost else { return false }; chei -= cost; return true }
}
