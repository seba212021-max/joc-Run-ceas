/// Ce se numără într-o cursă; misiunile și statisticile folosesc aceleași contoare.
public enum Contor: Int, CaseIterable, Codable, Sendable {
    case metri, aur, sarituri, alunecari, mutari, puteri, magneti, avioane, bombe, sefi, hoti, bonusuri, puncte, metriFaraMagnet, metriFaraAtingere
}

public struct Pregatire: Sendable {
    public enum Mod: Sendable, Equatable { case normal, zilnic, contratimp, tutorial, test }
    public var samanta: UInt64
    public var lume: Lume
    public var mod: Mod = .normal
    public var avantaj: Avantaj = .aurInPlus
    public var niveluri: [Int] = [1, 1, 1, 1, 1]
    public var victoriiSef = 0
    public var greutate = 0.0
    public var multiplicator = 1.0
    /// Lumea și rebirth-urile înmulțesc tot aurul câștigat.
    public var inmultireAur = 1.0
    public init(samanta: UInt64, lume: Lume) { self.samanta = samanta; self.lume = lume }
    public static let timpContratimp = 90.0
}

/// Avantajul mic al fiecărui personaj, în ordinea lumilor.
public enum Avantaj: Int, CaseIterable, Codable, Sendable {
    case aurInPlus, aurDubluLung, magnetLung, startCuCasca, rezistent, scorInPlus, spargeSefi, cufereBogate, zborLung, continuareGratis
    public var text: String {
        ["+8% aur", "Aur dublu cu 25% mai lung", "Magnet cu 25% mai lung", "Pornește cu cască", "Rezistă la mai multe atingeri",
         "+10% scor", "+30% aur de la șefi", "Mai mult aur în cufere", "Avion cu 25% mai lung", "Prima continuare e gratuită"][rawValue]
    }
}

/// O cursă completă, simulată cu pas fix. Nu știe nimic despre desen sau sunet.
public final class Cursa {
    public enum Faza: Sendable, Equatable { case alearga, lovit, terminat }
    public struct Hot: Sendable { public var activ = false; public var decalaj = 26.0; public var banda = 1; public var x = 0.0; public var pana = 0.0; var schimba = 0.0; public var rade = 0.0 }
    public struct Sef: Sendable { public var activ = false; public var viata = 3; public var x = 0.0; public var decalaj = 40.0; public var bombe = 0; public var bombaZbor = 0.0; public var pleaca = 0.0; public var lovit = 0.0 }

    public let pregatire: Pregatire
    public private(set) var alergator = Alergator()
    public private(set) var camp = Camp()
    public private(set) var faza = Faza.alearga
    public private(set) var timp = 0.0
    public private(set) var viteza = Reglaje.vitezaInitiala
    public private(set) var scor = 0.0
    public private(set) var aur = 0.0
    public private(set) var diamante = 0
    public private(set) var chei = 0
    public private(set) var cufere = 0
    public private(set) var continuari = 0
    /// Timp rămas pentru fiecare power-up și durata cu care a pornit.
    public private(set) var puteri = [Double](repeating: 0, count: 5)
    public private(set) var durate = [Double](repeating: 1, count: 5)
    public private(set) var parasuta = 0.0
    public private(set) var invincibil = 0.0
    public private(set) var hot = Hot()
    public private(set) var sef = Sef()
    public private(set) var inBonus = false
    public private(set) var contoare = [Int](repeating: 0, count: Contor.allCases.count)
    public private(set) var evenimente = ContiguousArray<Eveniment>()

    private var generator: Generator
    private var zar: Zar
    private var ultimaAtingere = -100.0, incetinire = 0.0
    private var urmatorHot = Reglaje.primulHot, urmatorSef = Reglaje.primulSef
    private var urmatorPunct = Reglaje.punctControl, bonusPana = 0.0
    private var liberDe = 0.0, liberLa = -1.0
    private var curatenie = 0
    private var faraMagnetDe = 0.0, faraAtingereDe = 0.0

    var lume: Lume { pregatire.lume }
    public var distanta: Double { alergator.s }
    public var victorii: Int { contoare[Contor.sefi.rawValue] }
    public func contor(_ c: Contor) -> Int { contoare[c.rawValue] }

    public init(_ p: Pregatire) {
        pregatire = p
        zar = Zar(p.samanta &+ 99)
        // testul de performanță pornește direct la viteza maximă
        let start = p.mod == .test ? Reglaje.distantaMaxim : 0
        generator = Generator(samanta: p.samanta, lume: p.lume, greutate: p.greutate, start: start)
        evenimente.reserveCapacity(64)
        if p.mod == .test { alergator = Alergator(s: start); urmatorPunct += (start / 500).rounded(.up) * 500; urmatorSef = start + 620; urmatorHot = start + 150 }
        if p.mod == .tutorial { urmatorSef = .infinity; urmatorHot = .infinity; Self.tutorial(&camp) }
        if p.avantaj == .startCuCasca { porneste(.casca, anunta: false) }
        genereaza()
    }

    public func golesteEvenimente() { evenimente.removeAll(keepingCapacity: true) }

    // MARK: Comenzi

    public func comanda(_ c: Comanda) {
        guard faza == .alearga else { return }
        alergator.aSarit = false; alergator.aAlunecat = false
        let acceptat = alergator.comanda(c, lume: lume)
        guard acceptat else { return }
        switch c {
        case .stanga, .dreapta: evenimente.append(.banda); creste(.mutari)
        default: anuntaMiscari()
        }
    }

    private func anuntaMiscari() {
        if alergator.aSarit { alergator.aSarit = false; evenimente.append(.saritura); creste(.sarituri) }
        if alergator.aAlunecat { alergator.aAlunecat = false; evenimente.append(.alunecare); creste(.alunecari) }
    }
    private func creste(_ c: Contor, _ n: Int = 1) { contoare[c.rawValue] += n }

    /// Cheile se plătesc în afara cursei; aici doar se reia alergarea.
    public var costContinuare: Int? {
        if pregatire.mod == .tutorial { return faza == .lovit ? 0 : nil }      // în tutorial te ridici mereu, gratis
        guard faza == .lovit, continuari < Reglaje.costContinuare.count, pregatire.mod != .contratimp else { return nil }
        return continuari == 0 && pregatire.avantaj == .continuareGratis ? 0 : Reglaje.costContinuare[continuari]
    }
    public func continua() {
        guard costContinuare != nil else { return }
        continuari += 1
        faza = .alearga
        invincibil = Reglaje.invincibilContinuare
        incetinire = 0; ultimaAtingere = -100
        camp.goleste(de: alergator.s - 5, la: alergator.s + viteza * Reglaje.curatareContinuare)
        alergator.y = max(0, alergator.y); alergator.vy = 0; alergator.peSol = alergator.y == 0
        alergator.x = Double(alergator.banda - 1) * 2
        evenimente.append(.continuare)
    }
    public func renunta() { if faza != .terminat { faza = .terminat } }

    // MARK: Pasul simulării

    public func pas() {
        guard faza == .alearga else { return }
        let dt = Reglaje.pas, sVechi = alergator.s
        timp += dt
        incetinire = max(0, incetinire - dt); invincibil = max(0, invincibil - dt)
        var v = Reglaje.viteza(la: alergator.s)
        if pregatire.mod == .tutorial { v = Reglaje.vitezaInitiala }
        if incetinire > 0 { v *= 1 - (1 - Reglaje.incetinire) * incetinire / Reglaje.timpIncetinire }
        viteza = v

        let nemuritor = pregatire.mod == .test
        let contact = alergator.pas(dt, viteza: v, obstacole: camp.obstacole, lume: lume, invincibil: invincibil > 0)
        anuntaMiscari()
        if alergator.aAterizat { evenimente.append(.aterizare) }
        if alergator.aFostImpins { evenimente.append(.vant) }
        if alergator.aFostAruncat { evenimente.append(.trambulina) }
        switch contact {
        case .nimic: break
        case .lateral: atingere()
        case .frontal(let i):
            if puteri[Putere.casca.rawValue] > 0 { spargeCasca() } else if nemuritor { camp.obstacole.remove(at: i); evenimente.append(.atingere) } else { sfarsit(); return }
        }

        zbor(dt)
        monede(dt)
        obiecte()
        puteriPas(dt)
        hotPas(dt)
        sefPas(dt)
        bonusPas()

        let dublu = puteri[Putere.scorDublu.rawValue] > 0 ? 2.0 : 1.0
        let scorPersonaj = pregatire.avantaj == .scorInPlus ? 1.1 : 1.0
        scor += (alergator.s - sVechi) * 5 * dublu * pregatire.multiplicator * scorPersonaj
        contoare[Contor.metri.rawValue] = Int(alergator.s)
        contoare[Contor.metriFaraMagnet.rawValue] = max(contor(.metriFaraMagnet), Int(alergator.s - faraMagnetDe))
        contoare[Contor.metriFaraAtingere.rawValue] = max(contor(.metriFaraAtingere), Int(alergator.s - faraAtingereDe))

        if alergator.s >= urmatorPunct {
            evenimente.append(.punctControl(Int(urmatorPunct))); creste(.puncte)
            adaugaAur(8 + urmatorPunct / 250); urmatorPunct += Reglaje.punctControl
        }
        if pregatire.mod == .contratimp, timp >= Pregatire.timpContratimp { faza = .terminat }

        curatenie += 1
        if curatenie % 24 == 0 { camp.curata(inainteDe: alergator.s - Reglaje.inUrma); genereaza() }
    }

    private func genereaza() {
        guard pregatire.mod != .tutorial else { return }
        let s = alergator.s
        while generator.z < s + Reglaje.distantaGenerata {
            let z = generator.z
            if inBonus { generator.umple(panaLa: min(s + Reglaje.distantaGenerata, z + 1), mod: .bonus, in: &camp); if generator.z > bonusPana { break }; continue }
            if z >= urmatorSef {
                guard z < s + 85, !sef.activ || (sef.viata > 0 && sef.bombe < Reglaje.cicluriSef && sef.pleaca == 0) else { break }
                generator.umple(panaLa: z + 1, mod: .sef, sefNivel: pregatire.victoriiSef + victorii, in: &camp)
            } else {
                let hotAici = z >= urmatorHot && z < urmatorHot + Reglaje.lungimeHot
                generator.umple(panaLa: z + 1, mod: hotAici ? .hot : .normal, in: &camp)
                // înainte de șef nu apar avioane sau portaluri
                if generator.z > urmatorSef - 420 {
                    for i in camp.obiecte.indices where camp.obiecte[i].z >= z - 5 && (camp.obiecte[i].fel == .avion || camp.obiecte[i].fel == .portal) { camp.obiecte[i].fel = .casca }
                }
            }
        }
        if liberLa > s { camp.goleste(de: liberDe, la: liberLa) }
    }

    // MARK: Impacturi

    private func sfarsit() {
        faza = .lovit
        evenimente.append(.impact)
    }
    private func spargeCasca() {
        puteri[Putere.casca.rawValue] = 0
        invincibil = Reglaje.invincibilCasca
        evenimente.append(.cascaSparta)
    }
    private func atingere() {
        guard timp - ultimaAtingere > 0.4 else { return }
        let fereastra = pregatire.avantaj == .rezistent ? Reglaje.fereastraDouaAtingeri / 2 : Reglaje.fereastraDouaAtingeri
        let aDoua = timp - ultimaAtingere < fereastra
        ultimaAtingere = timp; incetinire = Reglaje.timpIncetinire; faraAtingereDe = alergator.s
        evenimente.append(.atingere)
        if hot.activ { hot.decalaj += 5 }
        if aDoua, pregatire.mod != .test, pregatire.mod != .tutorial {
            if puteri[Putere.casca.rawValue] > 0 { spargeCasca() } else { sfarsit() }
        }
    }

    // MARK: Aur, obiecte, power-up-uri

    private func adaugaAur(_ n: Double) {
        let personaj = pregatire.avantaj == .aurInPlus ? 0.08 : 0
        aur += n * pregatire.inmultireAur * (1 + personaj)
        contoare[Contor.aur.rawValue] = Int(aur)
    }

    private func monede(_ dt: Double) {
        let a = alergator, magnet = puteri[Putere.magnet.rawValue] > 0
        let valoare = puteri[Putere.aurDublu.rawValue] > 0 ? 2.0 : 1.0
        var i = 0
        while i < camp.monede.count {
            var m = camp.monede[i]
            let dz = m.z - a.s
            if dz > 16 || dz < -1.5 { i += 1; continue }
            if magnet, !m.atrasa, dz < 13, abs(m.y - a.y) < 4 { m.atrasa = true }
            if m.atrasa {
                let k = min(1, dt * 9)
                m.x += (a.x - m.x) * k; m.y += (a.y + 0.8 - m.y) * k
                m.z += (a.s - m.z) * min(1, dt * 5) + viteza * dt * 0.6
                camp.monede[i] = m
            }
            if abs(m.z - a.s) < 0.75, abs(m.x - a.x) < 0.95, abs(m.y - (a.y + 0.7)) < 1.15 {
                adaugaAur(valoare)
                scor += 2 * pregatire.multiplicator
                evenimente.append(.moneda(x: m.x, y: m.y))
                if hot.activ { hot.decalaj -= 0.42 }
                camp.monede.remove(at: i)
                continue
            }
            i += 1
        }
    }

    private func obiecte() {
        let a = alergator
        var i = 0
        while i < camp.obiecte.count {
            let o = camp.obiecte[i]
            let adancime = o.fel == .portal ? 0.6 : 0.8
            guard abs(o.z - a.s) < adancime, abs(o.x - a.x) < 1.0, abs(o.y - (a.y + 0.8)) < 1.5 else {
                if o.fel == .bombaAlbastra, o.z < a.s - 1 { sef.bombe += 1; camp.obiecte.remove(at: i); continue }
                i += 1; continue
            }
            camp.obiecte.remove(at: i)
            switch o.fel {
            case .cheie: chei += 1; evenimente.append(.cheie)
            case .diamant: diamante += 1; evenimente.append(.diamant)
            case .portal: intraInBonus()
            case .bombaAlbastra: sef.bombe += 1; sef.bombaZbor = 0.45; creste(.bombe); evenimente.append(.bombaLovita)
            default: porneste(o.fel.putere!, anunta: true)
            }
        }
    }

    /// Pornește un power-up fără să fie strâns; numai pentru capturi și teste.
    public func daPutere(_ p: Putere) { porneste(p, anunta: false) }
    private func porneste(_ p: Putere, anunta: Bool) {
        var d = Reglaje.durata(p, nivel: pregatire.niveluri[p.rawValue])
        if p == .magnet, pregatire.avantaj == .magnetLung { d *= 1.25 }
        if p == .aurDublu, pregatire.avantaj == .aurDubluLung { d *= 1.25 }
        if p == .avion, pregatire.avantaj == .zborLung { d *= 1.25 }
        puteri[p.rawValue] = d; durate[p.rawValue] = d
        if p == .magnet { creste(.magneti); faraMagnetDe = 1e9 }
        if p == .avion { decoleaza(d) }
        if anunta { creste(.puteri); evenimente.append(.putere(p)) }
    }

    private func puteriPas(_ dt: Double) {
        for i in 0..<5 where puteri[i] > 0 {
            let p = Putere(rawValue: i)!
            let inainte = puteri[p.rawValue], dupa = max(0, inainte - dt)
            puteri[p.rawValue] = dupa
            if inainte > Reglaje.avertizarePutere, dupa <= Reglaje.avertizarePutere { evenimente.append(.putereSeTermina(p)) }
            if dupa == 0 {
                evenimente.append(.putereGata(p))
                if p == .avion { parasuta = Reglaje.timpParasuta; evenimente.append(.parasuta) }
                if p == .magnet { faraMagnetDe = alergator.s; for i in camp.monede.indices { camp.monede[i].atrasa = false } }
            }
        }
    }

    // MARK: Avionul

    private func distantaIn(_ t: Double) -> Double {
        Reglaje.parcurs(de: alergator.s, in: t)
    }

    private func decoleaza(_ d: Double) {
        let s = alergator.s
        if !alergator.zboara { evenimente.append(.decolare) }
        alergator.zboara = true; alergator.peSol = false; alergator.vy = 0; alergator.alunecare = 0; alergator.alunecaLaSol = false; alergator.saritCerut = 0
        parasuta = 0; incetinire = 0
        creste(.avioane)
        let aterizare = s + distantaIn(d + Reglaje.timpParasuta)
        liberDe = aterizare - viteza * 0.5; liberLa = aterizare + viteza * 1.6
        camp.goleste(de: liberDe, la: liberLa)
        urmatorSef = max(urmatorSef, aterizare + 120)
        // aur pe cer, în șerpuiri
        camp.monede.removeAll { $0.y > 3.5 }
        var z = s + viteza * 0.9, b = alergator.banda
        let sfarsit = s + distantaIn(d - 0.25)
        while z < sfarsit {
            let nou = min(2, max(0, b + zar.intreg(3) - 1)), dz = viteza * 0.9
            for i in 0..<7 where camp.monede.count < Camp.capMonede {
                let f = Double(i) / 7, e = f * f * (3 - 2 * f)
                camp.monede.append(Moneda(z: z + f * dz, x: Double(b - 1) * 2 + Double(nou - b) * 2 * e, y: Reglaje.inaltimeZbor + 0.7))
            }
            b = nou; z += dz
        }
    }

    private func zbor(_ dt: Double) {
        guard alergator.zboara else { return }
        if parasuta > 0 {
            parasuta = max(0, parasuta - dt)
            alergator.y = Reglaje.inaltimeZbor * parasuta / Reglaje.timpParasuta
            if parasuta == 0 { alergator.y = 0; alergator.zboara = false; alergator.peSol = true; liberLa = -1; evenimente.append(.aterizare) }
        } else {
            alergator.y += (Reglaje.inaltimeZbor - alergator.y) * min(1, dt * 5)
        }
    }

    // MARK: Hoțul

    private func hotPas(_ dt: Double) {
        let s = alergator.s
        if hot.rade > 0 { hot.rade = max(0, hot.rade - dt); hot.decalaj += viteza * 0.7 * dt }
        guard hot.activ else {
            guard s >= urmatorHot - 24, !inBonus, !alergator.zboara else {
                if s >= urmatorHot - 24 { urmatorHot += 60 }
                return
            }
            if s + Reglaje.lungimeHot + 90 > urmatorSef { urmatorHot = urmatorSef + 520; return }
            hot = Hot(activ: true, decalaj: 26, banda: 1, x: 0, pana: s + Reglaje.lungimeHot + 24)
            evenimente.append(.hotApare)
            return
        }
        hot.schimba -= dt
        if hot.schimba <= 0 {
            hot.schimba = zar.real(1.3, 2.1)
            hot.banda = min(2, max(0, hot.banda + zar.intreg(3) - 1))
            evenimente.append(.hotArunca)
        }
        hot.x += (Double(hot.banda - 1) * 2 - hot.x) * min(1, dt * 8)
        hot.decalaj = max(1.6, hot.decalaj - viteza * dt * 0.05)
        if hot.decalaj <= 2.2, abs(hot.x - alergator.x) < 1.1, alergator.y < 2.5 {
            let castig = 45 + Int(s / 60) + zar.intreg(20), cheie = zar.sansa(0.35), cufar = zar.sansa(0.3)
            adaugaAur(Double(castig)); if cheie { chei += 1 }; if cufar { cufere += 1 }
            creste(.hoti); scor += 250 * pregatire.multiplicator
            hot.activ = false; hot.rade = 0
            urmatorHot = s + Reglaje.intreHoti
            evenimente.append(.hotLovit(aur: castig, cheie: cheie, cufar: cufar))
        } else if s >= hot.pana {
            hot.activ = false; hot.rade = 1.6
            urmatorHot = s + Reglaje.intreHoti
            evenimente.append(.hotScapa)
        }
    }

    // MARK: Șeful

    private func sefPas(_ dt: Double) {
        let s = alergator.s
        if sef.pleaca > 0 { sef.pleaca = max(0, sef.pleaca - dt); sef.decalaj += dt * 22 }
        guard sef.activ else {
            guard s >= urmatorSef - 34, sef.pleaca == 0 else { return }
            sef = Sef(activ: true)
            if hot.activ { hot.activ = false; hot.rade = 1.2 }
            evenimente.append(.sefApare)
            return
        }
        sef.lovit = max(0, sef.lovit - dt)
        if sef.pleaca == 0 { sef.decalaj += (23 - sef.decalaj) * min(1, dt * 2.5) }
        // stă deasupra benzii pe care urmează să arunce
        var tinta = 0.0
        for o in camp.obstacole where o.model == 9 && o.z > s + 14 { tinta = o.x; break }
        for o in camp.obiecte where o.fel == .bombaAlbastra && o.z > s + 10 && o.z < s + 30 { tinta = o.x; break }
        sef.x += (tinta - sef.x) * min(1, dt * 4)

        if sef.bombaZbor > 0 {
            sef.bombaZbor -= dt
            if sef.bombaZbor <= 0 {
                sef.bombaZbor = 0; sef.viata -= 1; sef.lovit = 0.5
                scor += 200 * pregatire.multiplicator
                evenimente.append(.sefLovit(ramase: sef.viata))
                if sef.viata == 0 {
                    let n = pregatire.victoriiSef + victorii
                    let castig = Int(Double(110 + 25 * min(n, 12)) * (pregatire.avantaj == .spargeSefi ? 1.3 : 1)), d = 2 + min(3, n / 3)
                    adaugaAur(Double(castig)); diamante += d; creste(.sefi)
                    scor += 1500 * pregatire.multiplicator
                    evenimente.append(.sefInvins(aur: castig, diamante: d))
                    incheieSef()
                    return
                }
            }
        }
        if sef.bombe >= Reglaje.cicluriSef, sef.bombaZbor == 0 { evenimente.append(.sefPleaca); incheieSef() }
    }
    private func incheieSef() {
        let s = alergator.s
        sef.activ = false; sef.pleaca = 1.5
        camp.obstacole.removeAll { $0.model == 9 }
        camp.obiecte.removeAll { $0.fel == .bombaAlbastra }
        camp.goleste(de: s, la: .infinity)
        generator.mutaLa(s + viteza * 2, banda: alergator.banda)
        urmatorSef = s + (pregatire.mod == .test ? 700 : Reglaje.intreSefi)
        urmatorHot = max(urmatorHot, s + 200)
    }

    // MARK: Zona bonus

    private func intraInBonus() {
        let s = alergator.s
        inBonus = true; bonusPana = s + distantaIn(Reglaje.durataBonus)
        camp.goleste(de: s - 5, la: .infinity, siMonede: true)
        camp.obiecte.removeAll(keepingCapacity: true)
        if hot.activ { hot.activ = false }
        generator.mutaLa(s + viteza * 1.1, banda: alergator.banda)
        urmatorHot = max(urmatorHot, bonusPana + 150); urmatorSef = max(urmatorSef, bonusPana + 250)
        invincibil = max(invincibil, 0.8)
        creste(.bonusuri)
        evenimente.append(.bonusIntrare)
        genereaza()
    }
    private func bonusPas() {
        guard inBonus, alergator.s >= bonusPana else { return }
        let s = alergator.s
        inBonus = false
        camp.goleste(de: s - 5, la: .infinity, siMonede: true)
        camp.obiecte.removeAll(keepingCapacity: true)
        generator.mutaLa(s + viteza * 1.8, banda: alergator.banda)
        invincibil = max(invincibil, 0.8)
        evenimente.append(.bonusIesire)
        genereaza()
    }

    // MARK: Pregătirea unei situații, pentru teste și capturi

    public func puneObiect(_ o: Obiect) { camp.obiecte.append(o) }
    public func puneMoneda(_ m: Moneda) { camp.monede.append(m) }
    public func puneObstacol(_ o: Obstacol) { camp.obstacole.append(o) }
    func camp_golesteObstacole() { camp.obstacole.removeAll(keepingCapacity: true) }
    func camp_golesteTot() { camp.obstacole.removeAll(); camp.monede.removeAll(); camp.obiecte.removeAll(); generator.mutaLa(100_000, banda: 1); urmatorHot = 1e9; urmatorSef = 1e9 }
    func scoateBombeAlbastre() { for i in camp.obiecte.indices where camp.obiecte[i].fel == .bombaAlbastra { camp.obiecte[i].banda = 9 } }

    // MARK: Tutorialul: un traseu fix, sub 40 de secunde

    public static let pasiTutorial: [(z: Double, text: String, comanda: Comanda?)] = [
        (12, "Glisează la dreapta", .dreapta), (62, "Glisează la stânga", .stanga), (112, "Glisează în sus: sari", .sus),
        (162, "Glisează în jos: aluneci", .jos), (212, "Strânge aurul!", nil), (262, "Magnetul atrage tot aurul", nil), (315, "Gata! Prinde hoțul!", nil),
    ]
    public static let sfarsitTutorial = 330.0
    private static func tutorial(_ c: inout Camp) {
        func pune(_ f: Fel, _ b: Int, _ z: Double, _ l: Double = 1.6) { var o = Obstacol(f, banda: b, z: z, lungime: l); o.id = Int32(c.obstacole.count + 1); c.obstacole.append(o) }
        pune(.plin, 0, 45); pune(.plin, 1, 45)
        pune(.plin, 2, 95); pune(.plin, 0, 95)
        for b in 0..<3 { pune(.jos, b, 145, 0.7); pune(.inalt, b, 195, 0.8) }
        for i in 0..<16 { c.monede.append(Moneda(z: 218 + Double(i) * 2, x: 2 * (Double(i) / 15 * 2 - 1), y: 0.6)) }
        c.obiecte.append(Obiect(.magnet, banda: 1, z: 262))
        for i in 0..<24 { c.monede.append(Moneda(z: 268 + Double(i) * 1.8, x: Double(i % 3 - 1) * 2, y: 0.6)) }
    }
}

/// Folosite de teste și de scenele de captură, ca să pregătească o situație anume.
extension Cursa {
    public func pune(_ p: Putere, inFata d: Double, sus: Bool = false) { puneObiect(Obiect(FelObiect(rawValue: UInt8(p.rawValue))!, banda: alergator.banda, z: distanta + d, y: sus ? Reglaje.inaltimeZbor + 0.8 : 0.9)) }
}
