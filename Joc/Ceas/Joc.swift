import Foundation
import Observation
import Regie
import RunnerCore
import WatchKit

enum Ecran: Hashable { case acasa, meniu, cladiri, lumi, personaje, puteri, cufere, misiuni, provocari, insigne, setari, test, cursa }

/// Ce arată afișajul din cursă. Se schimbă de cel mult 10 ori pe secundă, iar fiecare vedere citește numai câmpul ei.
@MainActor @Observable
final class Afisaj {
    var aur = 0
    var scor = 0
    var metri = 0
    /// Cât a mai rămas din fiecare power-up, 0…1, și dacă e pe terminate.
    var puteri: [Double] = [0, 0, 0, 0, 0]
    var peTerminate: [Bool] = [false, false, false, false, false]
    var sef: Int? = nil
    var mesaj: Mesaj? = nil
    var sfat: String? = nil
    var sageata: Comanda? = nil
    var fulger = 0
    struct Mesaj: Equatable { var id: Int, text: String, mare = false }
}

/// Conduce jocul: ce ecran se vede, cursa curentă, sunetul și vibrațiile.
@MainActor @Observable
final class Joc {
    enum Faza: Equatable { case pregateste, alearga, pauza, numara(Int), lovit(cost: Int?), rezumat }

    var ecran = Ecran.acasa { didSet { if ecran != oldValue { schimbaScena(); Captura.noteaza("\(oldValue) -> \(ecran)") } } }
    private(set) var faza = Faza.pregateste
    private(set) var rezumat = Progres.Rezumat()
    private(set) var insignaNoua: Insigna?
    private(set) var incarca = true
    /// Personajul sau lumea privite în meniuri, înainte de a fi alese.
    var privit: (personaj: Int, costum: Int)? { didSet { arataVitrina() } }
    var lumePrivita: Lume? { didSet { if lumePrivita != oldValue { arataVitrina() } } }

    let afisaj = Afisaj()
    @ObservationIgnored let magazin = Magazin(folder: Captura.folder ?? .applicationSupportDirectory.appending(path: "Zori"))
    @ObservationIgnored let legatura = Legatura()
    @ObservationIgnored let motor = Motor()
    @ObservationIgnored let sunet = Sunet()
    @ObservationIgnored private let incarcator = DispatchQueue(label: "incarcare", qos: .userInitiated)
    @ObservationIgnored private var gest = Gest()
    @ObservationIgnored private var volan = Volan()
    @ObservationIgnored private var mod = Pregatire.Mod.normal
    @ObservationIgnored private var samanta = UInt64.random(in: 0...UInt64.max)
    @ObservationIgnored private var numaratoare: Task<Void, Never>?
    @ObservationIgnored private var numarMesaj = 0
    @ObservationIgnored private var setCursa: (cheie: String, set: RandareSceneKit.Set)?
    @ObservationIgnored private var versiuneVitrina = 0
    @ObservationIgnored private var stareVitrina: Vitrina.Stare?
    @ObservationIgnored private(set) var cursa: Cursa?
    /// Pornită din testul de performanță; atunci cursa merge singură.
    var test: TestPerformanta?
    private(set) var ultimulRaport: Raport?
    /// Copie trimisă de pe iPhone, care așteaptă confirmarea.
    var copiePrimita: Data?
    /// 0 = fără, 1 = 2x, 2 = 4x; urmează treapta de calitate.
    var antialias = 1

    init() {
        motor.dupaCadru = { [weak self] m, dt in self?.dupaCadru(m, dt) }
        magazin.schimba { Captura.progres(&$0) }
        magazin.dupaSalvare = { [legatura] in legatura.copie($0) }
        legatura.primit = { [weak self] in self?.copiePrimita = $0 }
        ultimulRaport = UserDefaults.standard.data(forKey: "raport").flatMap { try? JSONDecoder().decode(Raport.self, from: $0) }
        antialias = Captura.aa ?? calitateAleasa
        sunet.pregateste(); aplicaSetari()
        for n in [ProcessInfo.thermalStateDidChangeNotification, .NSProcessInfoPowerStateDidChange] { NotificationCenter.default.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.aplicaCalitatea() } } }
    }
    var p: Progres { magazin.p }

    // MARK: Pornirea

    func porneste() {
        arataVitrina()
        pregatesteCursa()
        sunet.muzica("meniu", volum: 0.4)
        legatura.porneste()
        if Captura.activa { Captura.pregateste(self) } else if p.setari.calitateMasurata == nil { alegeCalitatea(2) } else if !p.tutorialFacut { start(.tutorial) }
        if p.curse > 0 { Avertizare.programeaza() }
    }

    // MARK: Treapta de calitate și testele

    /// La prima pornire, un test scurt găsește cea mai bună treaptă care ține 60 fps cu puțină rezervă.
    private func alegeCalitatea(_ t: Int) {
        let q = TestPerformanta(.automat)
        q.porneste(self, treapta: t) { [self] r in
            let bine = r.total.fps >= 59.2 && r.total.subt20msLaSuta >= 99.3 && r.msProcesorPeCadru < 8
            test = nil; inchideCursa()
            if bine || t == 0 { magazin.schimba { $0.setari.calitateMasurata = t }; antialias = calitateAleasa; if p.tutorialFacut { inapoiAcasa() } else { start(.tutorial) } } else { alegeCalitatea(t - 1) }
        }
    }
    func aplicaCalitatea() { guard test == nil else { return }; let q = calitateAleasa; antialias = Captura.aa ?? q; motor.cere { ($0.spectacol as? Partida)?.calitate = q } }
    func ruleazaTest(_ f: TestPerformanta.Fel) {
        let t = TestPerformanta(f)
        t.porneste(self) { [self] r in
            ultimulRaport = r; test = nil; inchideCursa(); vibreaza(.success)
            let c = JSONEncoder(); c.outputFormatting = [.prettyPrinted, .sortedKeys]
            if let d = try? c.encode(r) { UserDefaults.standard.set(d, forKey: "raport"); legatura.raport(d); try? d.write(to: .documentsDirectory.appending(path: "raport.json")) }
            ecran = .test; sunet.muzica("meniu", volum: 0.4); aplicaCalitatea()
        }
    }
    func opresteTest() { test?.opreste(); test = nil; inchideCursa(); ecran = .test; sunet.muzica("meniu", volum: 0.4); aplicaCalitatea() }
    private func inchideCursa() { let c = cursa; cursa = nil; numaratoare?.cancel(); motor.cere { _ in c?.renunta() } }
    func restaureaza() { if let d = copiePrimita { copiePrimita = nil; if magazin.restaureaza(d) { ecran = .acasa; arataVitrina(); pregatesteCursa(); aplicaSetari() } else { refuza() } } }

    func aplicaSetari() { let s = p.setari; sunet.seteaza(efecte: s.sunet, muzica: s.muzica) }

    // MARK: Scena din meniuri

    private func schimbaScena() {
        if ecran == .acasa || ecran == .meniu { if privit != nil { privit = nil }; if lumePrivita != nil { lumePrivita = nil } }
        if ecran != .cursa { arataVitrina() }
    }
    var privire: Vitrina.Privire = .acasa { didSet { let v = privire; motor.cere { ($0.spectacol as? Vitrina)?.privire = v } } }

    /// Reface scena din meniu dacă s-a schimbat ceva; `construit` = partea care tocmai s-a ridicat.
    func arataVitrina(construit: (Int, Int)? = nil) {
        guard ecran != .cursa else { return }
        let q = privit, l = lumePrivita
        let s = Vitrina.Stare(p, lume: l, personaj: q?.personaj, costum: q?.costum), v = privire
        if s == stareVitrina, construit == nil { motor.cere { ($0.spectacol as? Vitrina)?.privire = v }; return }
        stareVitrina = s; versiuneVitrina += 1; let ver = versiuneVitrina
        let mat = motor.randare.materiale
        incarcator.async { [weak self] in
            let k = Resurse.catalog(Vitrina.necesare(s), citeste: Fisiere.model), set = RandareSceneKit.Set(k, mat), noua = Vitrina(s, catalog: k)
            DispatchQueue.main.async {
                guard let self, self.versiuneVitrina == ver, self.ecran != .cursa else { return }
                let v = self.privire
                self.motor.cere { m in
                    if let veche = m.spectacol as? Vitrina { noua.preia(veche) }
                    noua.privire = v
                    if let c = construit { noua.construit(c.0, c.1) }
                    m.oprit = false; m.arata(noua, set)
                }
                self.incarca = false
            }
        }
    }
    func bucuraPersonajul() { motor.cere { ($0.spectacol as? Vitrina)?.bucura() } }

    // MARK: Cursa

    private func cheie(_ q: Pregatire) -> String { "\(q.lume.rawValue)-\(p.personaj)-\(p.costumAles[p.personaj])" }
    /// Încarcă din timp modelele cursei, ca „Aleargă” să pornească imediat.
    private func pregatesteCursa() { incarcaCursa(p.pregatire(samanta: 1, zi: Magazin.zi)) { _ in } }

    private func incarcaCursa(_ q: Pregatire, _ gata: @escaping @MainActor (RandareSceneKit.Set) -> Void) {
        let c = cheie(q)
        if let s = setCursa, s.cheie == c { gata(s.set); return }
        let cereri = Resurse.cursa(lume: q.lume, personaj: p.personaj, costum: p.costumAles[p.personaj]), mat = motor.randare.materiale
        incarcator.async { [weak self] in
            // dacă aceeași încărcare era deja în coadă, rezultatul ei ajunge primul pe firul principal
            let k = Resurse.catalog(cereri, citeste: Fisiere.model), set = RandareSceneKit.Set(k, mat)
            DispatchQueue.main.async { guard let self else { return }; if self.setCursa?.cheie != c { self.setCursa = (c, set) }; gata(self.setCursa!.set) }
        }
    }

    func start(_ m: Pregatire.Mod) {
        numaratoare?.cancel()
        mod = m; samanta = UInt64.random(in: 0...UInt64.max); rezumat = .init()
        if let s = Captura.samanta { samanta = s }
        var q = p.pregatire(samanta: samanta, mod: m, zi: Magazin.zi)
        if m == .test { q.samanta = 2024; q.lume = Captura.lumeTest ?? TestPerformanta.lume }
        faza = .pregateste
        ecran = .cursa
        let personaj = p.personaj, costum = p.costumAles[personaj], calitate = calitateAleasa, bot = test != nil || Captura.bot
        if test == nil { antialias = Captura.aa ?? calitate }
        incarcaCursa(q) { [self] set in
            guard ecran == .cursa else { return }
            let c = Cursa(q), s = Partida(c, catalog: set.catalog, personaj: personaj, costum: costum)
            s.calitate = calitate; if bot { s.bot = .perfect(q.samanta) }
            if let sec = Captura.salt { while c.timp < sec, c.faza == .alearga { s.pas(1.0 / 60) } }
            if Captura.toate { for q in Putere.allCases where q != .avion { c.daPutere(q) } }
            let sta = Captura.cauta(s)
            cursa = c
            afisaj.sfat = nil; afisaj.sageata = nil; afisaj.mesaj = nil; afisaj.sef = nil; afisaj.puteri = [0, 0, 0, 0, 0]; afisaj.aur = 0; afisaj.scor = 0; afisaj.metri = 0
            faza = .alearga
            motor.cere { [self] m in ceas = 0; ultimSfat = -1; m.oprit = sta; m.arata(s, set) }
            incarca = false      // la prima deschidere jocul intră direct în cursă, fără scena din meniu
            sunet.muzica("lume\(q.lume.rawValue)"); sunet.canta("start", 0.7); vibreaza(.start)
        }
    }
    func dinNou() { start(mod == .tutorial ? .normal : mod) }

    /// Treapta aleasă de jucător sau de testul automat.
    var calitateAleasa: Int { max(0, (p.setari.calitate ?? p.setari.calitateMasurata ?? 1) - Termic.reducere) }

    // MARK: Comenzi

    func atinge(_ x: Double, _ y: Double, inceput: Bool) {
        if inceput { gest.incepe(x: x, y: y); return }
        if let c = gest.misca(x: x, y: y) { comanda(c) }
    }
    func ridica() { gest.termina() }
    func coroana(_ v: Double) { if p.setari.coroana, let c = volan.roteste(la: v) { comanda(c) } }
    func comanda(_ c: Comanda) {
        guard faza == .alearga, test == nil else { return }
        motor.cere { ($0.spectacol as? Partida)?.comanda(c) }
    }

    // MARK: Pauza

    func pauza() {
        guard faza == .alearga || isNumara else { return }
        numaratoare?.cancel()
        faza = .pauza; motor.cere { $0.oprit = true }
        sunet.opreste(true); magazin.salveaza()
    }
    private var isNumara: Bool { if case .numara = faza { true } else { false } }
    func reia() { guard faza == .pauza else { return }; sunet.opreste(false); numara() }
    /// 3-2-1, apoi lumea pornește din nou.
    private func numara() {
        numaratoare?.cancel()
        faza = .numara(3)
        numaratoare = Task { [self] in
            for i in [3, 2, 1] {
                faza = .numara(i); sunet.canta("numara"); vibreaza(.click)
                try? await Task.sleep(for: .milliseconds(620))
                if Task.isCancelled { return }
            }
            faza = .alearga; sunet.canta("start"); motor.cere { $0.oprit = false; $0.uitaTimpul() }
        }
    }
    func paraseste() { incheie(abandon: true); ecran = .acasa; sunet.opreste(false); sunet.muzica("meniu", volum: 0.4) }
    func inapoiAcasa() { ecran = .acasa; privire = .acasa; sunet.muzica("meniu", volum: 0.4); pregatesteCursa() }

    /// Aplicația pierde ecranul: pauză și salvare.
    func inFundal() { if ecran == .cursa { pauza() } else { sunet.opreste(true) }; magazin.salveaza(); magazin.goleste() }
    func inPrimPlan() { if ecran != .cursa || faza == .rezumat { sunet.opreste(false) }; if test != nil { reia() }; if magazin.terminaLucrari() > 0 { arataVitrina() } }

    // MARK: Lovit, continuare, final

    func continua() {
        guard case .lovit(let cost?) = faza, magazin.schimba({ $0.platesteContinuare(cost) }) else { sunet.canta("nu"); return }
        motor.cere { m in (m.spectacol as? Partida)?.cursa.continua(); m.oprit = true }
        sunet.canta("putere"); numara()
    }
    func renunta() { incheie(abandon: false); faza = .rezumat }

    private func incheie(abandon: Bool) {
        guard let c = cursa else { return }
        cursa = nil; numaratoare?.cancel()
        motor.cere { _ in c.renunta() }
        guard mod != .test else { return }
        rezumat = magazin.schimbaCuZar { p, z in p.incheie(c, zi: Magazin.zi, zar: &z) }
        if !abandon { sunet.canta(rezumat.record ? "record" : "sfarsit"); sunet.muzica("meniu", volum: 0.4) }
    }

    // MARK: Cumpărături

    func ridicaParte(_ f: Facilitate, _ parte: Int) {
        guard let d = magazin.schimba({ $0.construieste(f, parte, acum: Magazin.acum) }) else { refuza(); return }
        if d == 0 { gataParte(f, parte) } else { sunet.canta("ciocan"); vibreaza(.click); arataVitrina() }
    }
    func ridicaPremium(_ f: Facilitate, _ parte: Int) { if magazin.schimba({ $0.construiestePremium(f, parte) }) { gataParte(f, parte) } else { refuza() } }
    func grabeste(_ f: Facilitate, _ parte: Int) { if magazin.schimba({ $0.grabeste(f, parte, acum: Magazin.acum) }) { gataParte(f, parte) } else { refuza() } }
    private func gataParte(_ f: Facilitate, _ parte: Int) {
        sunet.canta("construit"); vibreaza(.success)
        arataVitrina(construit: (Facilitate.din(f.lume).firstIndex { $0.id == f.id }!, parte))
    }
    func putere(_ q: Putere) { if magazin.schimba({ $0.amelioreaza(q) }) { sunet.canta("putere"); vibreaza(.success) } else { refuza() } }
    func deschideLumea() {
        guard let l = magazin.schimba({ $0.deschideLumea() }) else { refuza(); return }
        magazin.schimba { _ = $0.alegePersonaj(l.rawValue) }
        sunet.canta("lume"); vibreaza(.success); lumePrivita = nil; privit = nil
        ecran = .acasa; privire = .acasa; arataVitrina(); pregatesteCursa()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.bucuraPersonajul() }
    }
    func rebirth() {
        guard let i = magazin.schimba({ $0.rebirth() }) else { refuza(); return }
        insignaNoua = i; sunet.canta("lume"); vibreaza(.success); arataVitrina(); pregatesteCursa()
    }
    func inchideInsigna() { insignaNoua = nil }
    func alege(lume l: Lume) { if magazin.schimba({ $0.alegeLume(l) }) { sunet.canta("buton"); lumePrivita = nil; arataVitrina(); pregatesteCursa() } else { refuza() } }
    func alege(personaj i: Int, costum c: Int) {
        let nou = !p.costume[i][c]
        guard magazin.schimba({ $0.costum(i, c) && $0.alegePersonaj(i) }) else { refuza(); return }
        sunet.canta(nou ? "cufar" : "buton"); vibreaza(nou ? .success : .click); bucuraPersonajul(); pregatesteCursa()
    }
    func deschide(_ c: Cufar) -> Recompensa? {
        let r = magazin.schimbaCuZar { $0.deschide(c, acum: Magazin.acum, zi: Magazin.zi, zar: &$1) }
        if r != nil { sunet.canta("cufar"); vibreaza(.success) } else { refuza() }
        return r
    }
    func refuza() { sunet.canta("nu"); vibreaza(.failure) }
    func apasa() { sunet.canta("buton", 0.5); vibreaza(.click) }
    func vibreaza(_ h: WKHapticType) { if p.setari.vibratii { WKInterfaceDevice.current().play(h) } }

    // MARK: De pe firul de randare

    @ObservationIgnored nonisolated(unsafe) private var ceas = 0.0
    @ObservationIgnored nonisolated(unsafe) private var ultimSfat = -1

    nonisolated private func dupaCadru(_ m: Motor, _ dt: Double) {
        guard let s = m.spectacol as? Partida else { return }
        let c = s.cursa
        if !m.oprit, !s.semnale.isEmpty { let e = Array(s.semnale); DispatchQueue.main.async { self.primeste(e, c) } }
        ceas += dt
        guard ceas >= 0.1 else { return }
        ceas = 0
        let aur = Int(c.aur), scor = Int(c.scor), metri = Int(c.distanta), put = (0..<5).map { min(1, c.puteri[$0] / c.durate[$0]) }, ter = (0..<5).map { c.puteri[$0] > 0 && c.puteri[$0] <= Reglaje.avertizarePutere }
        let sef = c.sef.activ ? c.sef.viata : nil
        var sfat: Int?
        if c.pregatire.mod == .tutorial { sfat = Cursa.pasiTutorial.lastIndex { $0.z <= c.distanta && c.distanta < $0.z + 40 } ?? -1 }
        let gata = c.pregatire.mod == .tutorial && c.distanta >= Cursa.sfarsitTutorial || c.faza == .terminat
        DispatchQueue.main.async { [self] in
            guard cursa === c else { return }
            let a = afisaj
            if a.aur != aur { a.aur = aur }; if a.scor != scor { a.scor = scor }; if a.metri != metri { a.metri = metri }
            if a.puteri != put { a.puteri = put }; if a.peTerminate != ter { a.peTerminate = ter }; if a.sef != sef { a.sef = sef }
            if let i = sfat, i != ultimSfat { ultimSfat = i; a.sfat = i >= 0 ? Cursa.pasiTutorial[i].text : nil; a.sageata = i >= 0 ? Cursa.pasiTutorial[i].comanda : nil }
            if gata, faza == .alearga, test == nil { renunta() }
        }
    }

    private func mesaj(_ t: String, mare: Bool = false) {
        numarMesaj += 1; let i = numarMesaj
        afisaj.mesaj = .init(id: i, text: t, mare: mare)
        DispatchQueue.main.asyncAfter(deadline: .now() + (mare ? 1.7 : 1.1)) { if self.afisaj.mesaj?.id == i { self.afisaj.mesaj = nil } }
    }

    private func primeste(_ e: [Eveniment], _ c: Cursa) {
        guard cursa === c else { return }
        var aur = false
        for x in e {
            switch x {
            case .moneda: if !aur { aur = true; sunet.aur() }
            case .banda: sunet.canta("banda", 0.5); vibreaza(.click)
            case .saritura: sunet.canta("sari", 0.6); vibreaza(.click)
            case .alunecare: sunet.canta("aluneca", 0.6); vibreaza(.click)
            case .aterizare: sunet.canta("ateriz", 0.4)
            case .trambulina: sunet.canta("salt"); vibreaza(.directionUp)
            case .vant: sunet.canta("banda"); vibreaza(.directionUp)
            case .atingere: sunet.canta("atinge"); vibreaza(.retry)
            case .cascaSparta: sunet.canta("casca"); vibreaza(.retry); mesaj("Casca te-a salvat!")
            case .impact: sunet.canta("impact", 1); vibreaza(.failure); lovit(c)
            case .continuare: break
            case .putere(let p): sunet.canta("putere"); vibreaza(.directionUp); mesaj(p.nume + "!")
            case .putereSeTermina: sunet.canta("avert"); vibreaza(.directionDown)
            case .putereGata: sunet.canta("gata", 0.5)
            case .cheie: sunet.canta("cheie"); vibreaza(.directionUp); mesaj("+1 cheie")
            case .diamant: sunet.canta("diamant"); vibreaza(.directionUp); mesaj("+1 diamant")
            case .punctControl(let m): sunet.canta("punct"); vibreaza(.click); mesaj("\(m) m!", mare: true)
            case .hotApare: sunet.canta("hot"); vibreaza(.notification); mesaj("Prinde hoțul!", mare: true)
            case .hotArunca: break
            case .hotLovit(let n, let k, let q): sunet.canta("prins"); vibreaza(.success); mesaj("Prins! +\(Int(Double(n) * c.pregatire.inmultireAur)) aur" + (k ? " +cheie" : "") + (q ? " +cufăr" : ""), mare: true)
            case .hotScapa: sunet.canta("ras"); mesaj("Ciordilă a scăpat…")
            case .sefApare: sunet.canta("sef"); sunet.muzica("sef"); vibreaza(.start); mesaj("ȘEF: \(c.pregatire.lume.sef)", mare: true); if p.victoriiSef.allSatisfy({ $0 == 0 }) { DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { self.mesaj("Intră în bombele albastre!", mare: true) } }
            case .sefArunca: sunet.canta("bomba")
            case .bombaLovita: sunet.canta("sut"); vibreaza(.directionUp)
            case .sefLovit(let r): sunet.canta("lovit"); vibreaza(.success); if r > 0 { mesaj("Lovit! Încă \(r)") }
            case .sefInvins(let a, let d): sunet.canta("invins"); vibreaza(.success); mesaj("Învins! +\(Int(Double(a) * c.pregatire.inmultireAur)) aur +\(d) ♦", mare: true); sunet.muzica("lume\(c.pregatire.lume.rawValue)")
            case .sefPleaca: mesaj("Șeful a fugit"); sunet.muzica("lume\(c.pregatire.lume.rawValue)")
            case .bonusIntrare: sunet.canta("portal"); vibreaza(.success); afisaj.fulger += 1; mesaj("ZONA BONUS!", mare: true)
            case .bonusIesire: sunet.canta("portal", 0.6); afisaj.fulger += 1
            case .decolare: sunet.canta("avion"); vibreaza(.directionUp)
            case .parasuta: sunet.canta("gata")
            }
        }
    }

    private func lovit(_ c: Cursa) {
        guard faza == .alearga else { return }
        let cost = c.costContinuare
        if mod == .tutorial {       // te ridici singur, gratis
            faza = .lovit(cost: 0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { self.mesaj("Mai încearcă!"); self.continua() }
            return
        }
        faza = .lovit(cost: nil)
        let arata = cost != nil && (cost == 0 || p.chei >= cost!)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { [self] in
            guard cursa === c, case .lovit = faza else { return }
            if arata { faza = .lovit(cost: cost) } else { renunta() }
        }
    }
}
