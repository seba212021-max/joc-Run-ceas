/// Tot ce ține minte jocul între curse. Fiecare modificare trece prin funcțiile de aici.
public struct Progres: Codable, Equatable, Sendable {
    public static let versiune = 3

    public var aur = 0, diamante = 0, chei = 2, fragmente = 0
    /// Nivelul fiecărei părți, pentru fiecare facilitate, și când se termină lucrarea începută (0 = nu se lucrează).
    public var cladiri = Facilitate.toate.map { [Int](repeating: 0, count: $0.parti.count) }
    public var santiere = Facilitate.toate.map { [Double](repeating: 0, count: $0.parti.count) }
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
    public var setari = Setari()

    public struct Setari: Codable, Equatable, Sendable {
        public var sunet = true, muzica = true, vibratii = true, coroana = false
        /// `nil` = alege jocul singur.
        public var calitate: Int? = nil
        /// Treapta găsită de testul scurt de la prima pornire.
        public var calitateMasurata: Int? = nil
        public init() {}
        public init(from d: Decoder) throws {
            let c = try d.container(keyedBy: CodingKeys.self)
            sunet = try c.decodeIfPresent(Bool.self, forKey: .sunet) ?? true
            muzica = try c.decodeIfPresent(Bool.self, forKey: .muzica) ?? true
            vibratii = try c.decodeIfPresent(Bool.self, forKey: .vibratii) ?? true
            coroana = try c.decodeIfPresent(Bool.self, forKey: .coroana) ?? false
            calitate = try c.decodeIfPresent(Int.self, forKey: .calitate).map { min(2, max(0, $0)) }
            calitateMasurata = try c.decodeIfPresent(Int.self, forKey: .calitateMasurata).map { min(2, max(0, $0)) }
        }
    }

    public init() {}

    /// Câmpurile care lipsesc primesc valoarea de început, deci o salvare mai veche se deschide mereu.
    public init(from d: Decoder) throws {
        self.init()
        let c = try d.container(keyedBy: CodingKeys.self)
        func ia<T: Decodable>(_ k: CodingKeys, _ v: inout T) throws { if let x = try c.decodeIfPresent(T.self, forKey: k) { v = x } }
        try ia(.aur, &aur); try ia(.diamante, &diamante); try ia(.chei, &chei); try ia(.fragmente, &fragmente)
        try ia(.cladiri, &cladiri); try ia(.santiere, &santiere); try ia(.lumi, &lumi); try ia(.personaje, &personaje); try ia(.prestigiu, &prestigiu)
        try ia(.lume, &lume); try ia(.personaj, &personaj); try ia(.costume, &costume); try ia(.costumAles, &costumAles)
        try ia(.niveluri, &niveluri); try ia(.victoriiSef, &victoriiSef); try ia(.recordScor, &recordScor); try ia(.recordMetri, &recordMetri)
        try ia(.recordContratimp, &recordContratimp); try ia(.misiuni, &misiuni); try ia(.seturi, &seturi)
        try ia(.urmatorulGratuit, &urmatorulGratuit); try ia(.ziCufar, &ziCufar); try ia(.ziProvocare, &ziProvocare)
        try ia(.curse, &curse); try ia(.total, &total); try ia(.tutorialFacut, &tutorialFacut); try ia(.setari, &setari)
        repara()
    }

    /// Aduce valorile în limite, ca un fișier ciudat să nu poată bloca jocul.
    mutating func repara() {
        func lung<T>(_ a: [T], _ n: Int, _ gol: T) -> [T] { Array((a + [T](repeating: gol, count: max(0, n - a.count))).prefix(n)) }
        aur = max(0, aur); diamante = max(0, diamante); chei = max(0, chei); fragmente = max(0, fragmente)
        let t = Facilitate.toate
        cladiri = lung(cladiri, t.count, []).enumerated().map { i, x in lung(x, t[i].parti.count, 0).map { min(Economie.niveluriParte, max(0, $0)) } }
        santiere = lung(santiere, t.count, []).enumerated().map { i, x in lung(x, t[i].parti.count, 0).enumerated().map { cladiri[i][$0] < Economie.niveluriParte && $1.isFinite ? max(0, $1) : 0 } }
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

    // MARK: Facilități

    public func nivel(_ f: Facilitate) -> Int { cladiri[f.id].reduce(0, +) }
    public func terminata(_ f: Facilitate) -> Bool { nivel(f) == f.parti.count * Economie.niveluriParte }
    public func terminata(_ l: Lume) -> Bool { Facilitate.din(l).allSatisfy(terminata) }
    /// 0…1: cât este gata din toate facilitățile lumii.
    public func gata(_ l: Lume) -> Double {
        let f = Facilitate.din(l)
        return Double(f.reduce(0) { $0 + nivel($1) }) / Double(f.reduce(0) { $0 + $1.parti.count } * Economie.niveluriParte)
    }
    public func seLucreaza(_ f: Facilitate, _ parte: Int) -> Bool { santiere[f.id][parte] > 0 }

    /// Partea care trebuie ridicată mai întâi, dacă lipsește.
    public func asteapta(_ f: Facilitate, _ parte: Int) -> Int? { f.cere(parte).flatMap { cladiri[f.id][$0] == 0 ? $0 : nil } }
    /// `nil` dacă partea e la maximum, lumea e închisă, îi lipsește baza sau se lucrează deja la ea.
    public func costParte(_ f: Facilitate, _ parte: Int) -> Int? {
        let n = cladiri[f.id][parte]
        return n < Economie.niveluriParte && f.lume.rawValue < lumi && !seLucreaza(f, parte) && asteapta(f, parte) == nil ? Economie.costParte(f, nivel: n, prestigiu: prestigiu) : nil
    }
    public func costPremium(_ f: Facilitate, _ parte: Int) -> Int? {
        costParte(f, parte) == nil ? nil : Economie.costPremium(f, nivel: cladiri[f.id][parte], prestigiu: prestigiu)
    }
    /// Plătește și începe lucrarea. Întoarce secundele de așteptat (0 = gata pe loc) sau `nil` dacă nu se poate.
    public mutating func construieste(_ f: Facilitate, _ parte: Int, acum: Double) -> Double? {
        guard let c = costParte(f, parte), aur >= c else { return nil }
        aur -= c
        let d = Economie.durataParte(f, nivel: cladiri[f.id][parte])
        if d == 0 { cladiri[f.id][parte] += 1 } else { santiere[f.id][parte] = acum + d }
        return d
    }
    /// Nivelul vine pe loc, plătit numai cu diamante.
    public mutating func construiestePremium(_ f: Facilitate, _ parte: Int) -> Bool {
        guard let c = costPremium(f, parte), diamante >= c else { return false }
        diamante -= c; cladiri[f.id][parte] += 1
        return true
    }
    public func costGrabire(_ f: Facilitate, _ parte: Int, acum: Double) -> Int? {
        seLucreaza(f, parte) ? Economie.costGrabire(secunde: max(0, santiere[f.id][parte] - acum)) : nil
    }
    public mutating func grabeste(_ f: Facilitate, _ parte: Int, acum: Double) -> Bool {
        guard let c = costGrabire(f, parte, acum: acum), diamante >= c else { return false }
        diamante -= c; santiere[f.id][parte] = 0; cladiri[f.id][parte] += 1
        return true
    }
    /// Predă lucrările terminate între timp; întoarce câte au fost.
    @discardableResult
    public mutating func terminaLucrari(acum: Double) -> Int {
        var n = 0
        for f in Facilitate.toate { for i in f.parti.indices where santiere[f.id][i] > 0 {
            guard cladiri[f.id][i] < Economie.niveluriParte else { santiere[f.id][i] = 0; continue }      // e deja la maximum
            // dacă ceasul a fost dat înapoi, lucrarea nu poate dura mai mult decât la început
            let d = Economie.durataParte(f, nivel: cladiri[f.id][i])
            if santiere[f.id][i] > acum + d { santiere[f.id][i] = acum + d }
            if santiere[f.id][i] <= acum { santiere[f.id][i] = 0; cladiri[f.id][i] += 1; n += 1 }
        } }
        return n
    }

    // MARK: Lumea următoare

    /// Diamantele cerute pentru lumea următoare sau `nil` dacă facilitățile nu sunt toate la maximum.
    public var costLumeUrmatoare: Int? {
        lumi < 10 && terminata(Lume(rawValue: lumi - 1)!) ? Economie.costLumeUrmatoare[lumi - 1] : nil
    }
    public mutating func deschideLumea() -> Lume? {
        guard let c = costLumeUrmatoare, diamante >= c else { return nil }
        diamante -= c; lumi += 1; personaje = max(personaje, lumi)
        lume = Lume(rawValue: lumi - 1)!
        return lume
    }
    /// Fiecare set de misiuni adaugă 1; fiecare nivel construit, încă 0,5%.
    public var multiplicator: Double {
        Double(min(Economie.multiplicatorMaxim, 1 + seturi)) * (1 + 0.005 * Double(cladiri.reduce(0) { $0 + $1.reduce(0, +) }))
    }

    // MARK: Rebirth

    /// Clădirea a zecea la maximum deschide rebirth-ul și costumele legendare.
    public var costRebirth: Int? { lumi == 10 && Lume.allCases.allSatisfy(terminata) ? Economie.costRebirth(prestigiu) : nil }
    /// Lumile se închid și clădirile revin la ruină; personajele, costumele, upgrade-urile și misiunile rămân.
    public mutating func rebirth() -> Insigna? {
        guard let c = costRebirth, diamante >= c else { return nil }
        diamante -= c; prestigiu += 1; aur = 0
        let gol = Progres(); cladiri = gol.cladiri; santiere = gol.santiere; lumi = 1; lume = .cartier
        return Insigna(prestigiu)
    }
    public var insigne: [Insigna] { (0..<prestigiu).map { Insigna($0 + 1) } }
    /// Cu cât se înmulțește aurul în cursele din lumea dată.
    public func inmultireAur(_ l: Lume) -> Double { Economie.aurLume(l) * Economie.aurRebirth(prestigiu) }

    /// Costumele legendare vin după ce lumea 10 a fost terminată o dată.
    public var legendare: Bool { prestigiu > 0 || terminata(.statie) }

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
        r.aur = Int(Double(r.aur) * inmultireAur(Lume(rawValue: lumi - 1)!) * (personaj == Avantaj.cufereBogate.rawValue ? 1.25 : 1))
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
        p.multiplicator = multiplicator; p.inmultireAur = inmultireAur(p.lume)
        return p
    }

    public struct Rezumat: Equatable, Sendable {
        public var scor = 0, metri = 0, aur = 0, diamante = 0, chei = 0
        public var record = false, setTerminat = false, provocareReusita = false
        public var medalie = 0
        public var cufere: [Recompensa] = []
        public init() {}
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
            ziProvocare = zi; r.provocareReusita = true; primeste(Recompensa(aur: Int(200 * inmultireAur(c.pregatire.lume)), diamante: 4, chei: 1))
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
            primeste(Recompensa(aur: Int(Double(150 + 10 * min(seturi, 20)) * inmultireAur(Lume(rawValue: lumi - 1)!)), diamante: 3, chei: 1))
            misiuni = Misiune.set(seturi)
        }
        return r
    }
    public mutating func platesteContinuare(_ cost: Int) -> Bool { guard chei >= cost else { return false }; chei -= cost; return true }

    // MARK: Ce urmează

    /// Ceva ce se poate cumpăra, arătat la finalul cursei.
    public enum Imbunatatire: Equatable, Sendable, Identifiable {
        case parte(facilitate: Int, parte: Int, aur: Int)
        case putere(Putere, aur: Int, fragmente: Int)
        case lumeNoua(Lume, diamante: Int)
        case rebirth(diamante: Int)
        public var id: String {
            switch self { case .parte(let f, let p, _): "c\(f)-\(p)"; case .putere(let p, _, _): "p\(p.rawValue)"; case .lumeNoua: "lume"; case .rebirth: "rebirth" }
        }
        public var aur: Int { switch self { case .parte(_, _, let a), .putere(_, let a, _): a; default: 0 } }
    }
    /// Tot ce se poate începe chiar acum cu ce ai strâns: întâi lumea nouă sau rebirth-ul, apoi clădirile lumii celei mai noi, apoi power-up-urile.
    public var posibileAcum: [Imbunatatire] {
        var r: [Imbunatatire] = []
        if let c = costRebirth, diamante >= c { r.append(.rebirth(diamante: c)) }
        if let c = costLumeUrmatoare, diamante >= c { r.append(.lumeNoua(Lume(rawValue: lumi)!, diamante: c)) }
        for l in stride(from: lumi - 1, through: 0, by: -1) {
            var a: [Imbunatatire] = []
            for f in Facilitate.din(Lume(rawValue: l)!) { for p in f.parti.indices { if let c = costParte(f, p), c <= aur { a.append(.parte(facilitate: f.id, parte: p, aur: c)) } } }
            r += a.sorted { $0.aur < $1.aur }
        }
        for p in Putere.allCases { if let c = Economie.costPutere(p, nivel: niveluri[p.rawValue]), c.aur <= aur, c.fragmente <= fragmente { r.append(.putere(p, aur: c.aur, fragmente: c.fragmente)) } }
        return r
    }
    /// Cea mai apropiată țintă, când nu se poate cumpăra nimic, și cât lipsește până la ea.
    public var urmatoareaTinta: (nume: String, lipsa: Int, diamante: Bool)? {
        if let c = costRebirth, diamante < c { return ("Rebirth", c - diamante, true) }
        if let c = costLumeUrmatoare, diamante < c { return (Lume(rawValue: lumi)!.nume, c - diamante, true) }
        let l = Facilitate.din(Lume(rawValue: lumi - 1)!)
        let m = l.flatMap { f in f.parti.indices.compactMap { p in costParte(f, p).map { (f.parti[p], $0) } } }.min { $0.1 < $1.1 }
        return m.flatMap { $0.1 > aur ? ($0.0, $0.1 - aur, false) : nil }
    }
}
