import Foundation
import RunnerCore

/// O cursă care se vede: ține simularea cu pas fix, interpolează și compune fiecare cadru. Jucătorul stă mereu la z = 0, deci nu apar erori la distanțe mari.
public final class Partida: Spectacol {
    public let cursa: Cursa
    public let cadru = Cadru()
    public let catalog: Catalog
    /// Evenimentele de la ultimul cadru, pentru sunet, vibrații și HUD.
    public private(set) var semnale = ContiguousArray<Eveniment>()
    public var bot: Bot?
    /// 0 = Echilibrat, 1 = Înalt, 2 = Ultra.
    /// Cadru foarte aglomerat: decorul din față trece la varianta simplă până se eliberează, ca să nu depășim bugetul de triunghiuri.
    private var incarcat = false
    public var calitate = 2 { didSet { praf.densitate = [0.4, 0.75, 1][calitate] } }
    public private(set) var triunghiuri = 0
    /// Câte instanțe nu au mai avut loc; testele cer să fie mereu 0.
    public private(set) var peste = 0

    private let animator: Animator, animHot: Animator
    /// Efectele cu cost în cursă apar numai pe Ultra.
    private var stralucesc: Bool { calitate == 2 && Grafica.are(.monede) && cadru.grupuri[G.moale.rawValue].model >= 0 }
    private var grafica = Grafica.pornite
    private var praf = Particule(confeti: false), confeti = Particule(confeti: true)
    private var rest = 0.0
    private var sV = 0.0, xV = 0.0, yV = 0.0
    private var timp: Float = 0, timpLovit: Float = 0
    private var camX: Float = 0, camY: Float = 0, camSef: Float = 0, camZbor: Float = 0, tremur: Float = 0, fulger: Float = 0
    private var vxNeted: Float = 0, xCadru: Float = 0
    private var aterizat = false, urmaPas: Float = 0
    private var hotPlecat: Float = 9, hotPoz = V3.zero, hotLovit = false
    private var sefCade: Float = 0, sefX: Float = 0
    private var numere = ContiguousArray<Int>()
    private var umbra = 0
    private var atmLume: Atmosfera
    private let capCentru: V3, capRaza: Float

    // modele, căutate o singură dată
    private struct M {
        var cer = -1, cerBonus = -1, drum = [Int](), drumD = [Int](), bonus = [Int](), bonusD = [Int]()
        var obstacole = [[Int]](), rampa = -1, platforma = -1, groapa = -1, semafor = -1, plinRitm = -1
        var bomba = -1, sefJos = -1, sefInalt = -1, sefPlin = -1, tinta = -1, obiecte = [Int](), punct = -1, casca = -1, parasuta = -1, scut = -1
    }
    private var m = M()
    /// Pentru fiecare model, varianta lui de departe (sau tot el, dacă nu are).
    private var simplu = ContiguousArray<Int>()
    private enum G: Int { case personaj, aur, aur2, particule, confeti, hot, sef, portal, avion, umbre, linii, moale, vechi }

    public init(_ c: Cursa, catalog k: Catalog, personaj: Int, costum: Int) {
        cursa = c; catalog = k
        simplu = ContiguousArray(k.intrari.indices.map { let i = k[k.intrari[$0].nume + "_d"]; return i >= 0 ? i : $0 })
        let w = "l\(c.pregatire.lume.rawValue)_", nume = "p\(personaj)_\(costum)"
        atmLume = Teme.atmosfera(c.pregatire.lume)
        func model(_ i: Int) -> ModelZM? { i >= 0 ? k.intrari[i].model : nil }
        let pivoti = model(k[nume])?.oase ?? [V3](repeating: .zero, count: 18)
        animator = Animator(pivoti: pivoti, stil: Stil.personaje[personaj])
        animHot = Animator(pivoti: model(k["ciordila"])?.oase ?? pivoti, stil: .ciordila)
        (capCentru, capRaza) = Self.masoaraCap(model(k[nume]), pivoti)
        m.cer = k[w + "cer"]; m.cerBonus = k["cer_bonus"]
        for v in 0..<6 { m.drum.append(k[w + "drum_\(v)"]); m.drumD.append(k[w + "drum_\(v)_d"]) }
        for v in 0..<3 { m.bonus.append(k["bonus_\(v)"]); m.bonusD.append(k["bonus_\(v)_d"]) }
        for f in Resurse.feluri {
            m.obstacole.append((0..<10).map { v in
                if v == 8 { return k["o_\(f)_8"] }
                let i = k[w + "\(f)_\(v)"]; return i >= 0 ? i : k[w + "\(f)_0"]
            })
        }
        m.rampa = k[w + "rampa"]; m.platforma = k[w + "platforma"]; m.groapa = k[w + "groapa"]; m.semafor = k[w + "semafor"]; m.plinRitm = k[w + "plin_1r"]
        m.bomba = k["bomba"]; m.sefJos = k["sef_jos"]; m.sefInalt = k["sef_inalt"]; m.sefPlin = k["sef_plin"]; m.tinta = k["tinta"]
        m.obiecte = ["put_magnet", "put_casca", "put_aurDublu", "put_avion", "put_scorDublu", "cheie", "diamant", "", "bomba_albastra"].map { k[$0] }
        m.punct = k["punct"]; m.casca = k["casca"]; m.parasuta = k["parasuta"]; m.scut = k["scut"]
        for n in [nume, "aur", "aur2", k["scantei"] >= 0 ? "scantei" : "particule", "confeti", "ciordila", w + "sef", "portal", "avion", "umbre", "linii", "praf_\(c.pregatire.lume.rawValue)", "praf_vechi"] {
            cadru.grupuri.append(Grup(model: k[n], oase: ContiguousArray(repeating: .ascuns, count: model(k[n])?.oase.count ?? 1), vizibil: false))
        }
        numere = ContiguousArray(repeating: 0, count: k.intrari.count)
        semnale.reserveCapacity(64)
        sV = c.distanta; xV = c.alergator.x
        compune(0, dt: 0)
    }

    private static func masoaraCap(_ z: ModelZM?, _ p: [V3]) -> (V3, Float) {
        guard let z else { return (V3(0, 0.3, 0), 0.35) }
        let d = z.desfacut(); var a = V3(repeating: 9), b = V3(repeating: -9)
        for i in 0..<z.varfuri where d.oase[i] == 1 { let v = V3(d.pozitii[i * 3], d.pozitii[i * 3 + 1], d.pozitii[i * 3 + 2]); a = pointwiseMin(a, v); b = pointwiseMax(b, v) }
        let r = min(b.x - a.x, b.z - a.z) / 2
        return (V3(0, max(a.y + r, b.y - r) - p[1].y, (a.z + b.z) / 2 - p[1].z + 0.02), r * 1.02)
    }

    // MARK: Timpul

    public func comanda(_ c: Comanda) { cursa.comanda(c); culege() }

    /// Înaintează cu timpul real scurs și compune cadrul următor.
    public func pas(_ dt: Double) {
        semnale.removeAll(keepingCapacity: true)
        culege()
        rest += min(dt, 0.1)
        while rest >= Reglaje.pas {
            rest -= Reglaje.pas
            sV = cursa.distanta; xV = cursa.alergator.x; yV = cursa.alergator.y
            bot?.pas(cursa)
            cursa.pas(); culege()
        }
        compune(rest / Reglaje.pas, dt: Float(min(dt, 0.1)))
    }
    /// Cât ține numărătoarea de la reluare, lumea stă pe loc.
    public func stai() { semnale.removeAll(keepingCapacity: true); compune(1, dt: 0) }

    private func culege() {
        for e in cursa.evenimente { semnale.append(e); efect(e) }
        cursa.golesteEvenimente()
    }

    private var jucator: V3 { V3(Float(cursa.alergator.x), Float(cursa.alergator.y), 0) }

    private func efect(_ e: Eveniment) {
        let p = jucator
        switch e {
        case .moneda(let x, let y) where stralucesc: praf.arunca(.clipire, 1, la: V3(Float(x), Float(y) + 0.25, 0.45), viteza: 0, sus: 0, marime: 0.5, viata: 0.24, greutate: 0)
        case .moneda(let x, let y): praf.arunca(.scanteie, 2, la: V3(Float(x), Float(y), -0.6), viteza: 2.2, sus: 3, marime: 0.11, viata: 0.32)
        case .aterizare: aterizat = true; praf.arunca(.praf, 6, la: p + V3(0, 0.1, 0.1), viteza: 2.6, sus: 1.2, marime: 0.13, viata: 0.4, greutate: 2, creste: 1.2)
        case .saritura, .trambulina: praf.arunca(.praf, 4, la: p + V3(0, 0.1, 0.2), viteza: 1.6, sus: 0.8, marime: 0.12, viata: 0.35, greutate: 1, creste: 1.2)
        case .atingere: tremur = max(tremur, 0.5); praf.arunca(.scanteie, 6, la: p + V3(0, 0.8, 0), viteza: 3, sus: 3, marime: 0.1, viata: 0.35)
        case .impact: tremur = 1; timpLovit = 0; praf.arunca(.scanteie, 10, la: p + V3(0, 0.9, -0.4), viteza: 4, sus: 4, marime: 0.14, viata: 0.6); praf.arunca(.praf, 8, la: p + V3(0, 0.2, 0), viteza: 3, sus: 1.5, marime: 0.2, viata: 0.6, greutate: 1, creste: 1.5)
        case .cascaSparta: tremur = 0.8; praf.arunca(.scanteie, 14, la: p + V3(0, 1.3, 0), viteza: 4, sus: 4, marime: 0.14, viata: 0.6)
        case .putere, .cheie, .diamant, .continuare: praf.arunca(.scanteie, 12, la: p + V3(0, 0.9, -0.3), viteza: 3, sus: 4.5, marime: 0.13, viata: 0.55)
        case .punctControl: confeti.arunca(.praf, 22, la: V3(0, 4.2, -3), viteza: 4, sus: 3.5, marime: 0.13, viata: 1.4, greutate: 7)
        case .hotLovit: hotPlecat = 0; hotLovit = true; tremur = 0.6
            praf.arunca(.scanteie, 16, la: hotPoz + V3(0, 1.4, 0), viteza: 5, sus: 6, marime: 0.2, viata: 0.8); praf.arunca(.fum, 4, la: hotPoz + V3(0, 1, 0), viteza: 1.5, sus: 2, marime: 0.35, viata: 0.7, greutate: 0, creste: 1.5)
        case .hotScapa: hotPlecat = 0; hotLovit = false
        case .bombaLovita: tremur = 0.4; praf.arunca(.scanteie, 8, la: p + V3(0, 0.8, -0.5), viteza: 3, sus: 3, marime: 0.12, viata: 0.4)
        case .sefLovit(let r): tremur = 0.7; explozie(V3(sefX, 2.6, -Float(cursa.sef.decalaj) + 1.5), mare: r == 0)
        case .sefInvins: sefCade = 0.001; confeti.arunca(.praf, 40, la: V3(0, 4.5, -4), viteza: 5, sus: 5, marime: 0.15, viata: 1.8, greutate: 7)
        case .bonusIntrare, .bonusIesire: fulger = 1
        default: break
        }
    }
    private func explozie(_ p: V3, mare: Bool) {
        praf.arunca(.foc, 10, la: p, viteza: mare ? 7 : 4, sus: 4, marime: mare ? 0.9 : 0.55, viata: 0.55, greutate: 3, creste: 0.8)
        praf.arunca(.fum, 6, la: p, viteza: 2.5, sus: 3, marime: mare ? 0.9 : 0.6, viata: 0.9, greutate: 0, creste: 1.3)
        praf.arunca(.scanteie, 12, la: p, viteza: 7, sus: 6, marime: 0.2, viata: 0.8)
    }

    // MARK: Cadrul

    private func pune(_ i: Int, _ l: Loc) {
        guard i >= 0 else { return }
        if numere[i] >= catalog.intrari[i].copii { peste += 1; return }
        numere[i] += 1; cadru.pune(i, l); triunghiuri += catalog.intrari[i].model.triunghiuri
    }
    /// Alege varianta simplă dincolo de o distanță care depinde de treapta de calitate.
    private func pune(_ i: Int, _ l: Loc, departe d: Double) { pune(i >= 0 && d > (incarcat ? 9 : [10, 16, 22][calitate]) ? simplu[i] : i, l) }
    private func umbra(_ x: Float, _ z: Float, _ rx: Float, _ rz: Float, _ y: Float = 0, sol: Float = 0) {
        guard umbra < 24 else { return }
        let k = max(0.35, 1 - (y - sol) * 0.14)
        cadru.grupuri[G.umbre.rawValue].oase[umbra] = Loc(V3(x, sol + 0.03, z), .unu, V3(rx * k, 1, rz * k)); umbra += 1
    }

    private func compune(_ f: Double, dt: Float) {
        let c = cursa, a = c.alergator
        let s = sV + (c.distanta - sV) * f, x = Float(xV + (a.x - xV) * f), y = Float(yV + (a.y - yV) * f)
        let v = Float(c.faza == .alearga ? c.viteza : 0)
        let inainte = dt > 0 ? v * dt : 0
        timp += dt; if c.faza != .alearga { timpLovit += dt }
        incarcat = triunghiuri > (incarcat ? 16_000 : 17_800)
        triunghiuri = 0; umbra = 0
        for i in numere.indices { numere[i] = 0 }
        cadru.instante.removeAll(keepingCapacity: true)

        // --- atmosfera
        if grafica != Grafica.pornite { grafica = Grafica.pornite; atmLume = Teme.atmosfera(cursa.pregatire.lume) }
        var atm = c.inBonus ? Teme.bonus : atmLume
        atm.curba.x = 0.00085 * sin(Float(s.truncatingRemainder(dividingBy: 1200)) / 1200 * 4 * .pi)
        if calitate == 2 {
            if Grafica.are(.contur) { atm.conturPersonaj = atm.contur > 0.5 ? 2.8 : 1.3; atm.contrast = 0.22 }
            if Grafica.are(.monede) { atm.luciu = 0.55 }
        }
        cadru.atmosfera = atm
        fulger = max(0, fulger - dt * 2.2); cadru.fulger = fulger

        if !c.inBonus {
            let p = (s / Reglaje.punctControl).rounded(.up) * Reglaje.punctControl
            for q in [p, p - Reglaje.punctControl] where q > 0 && q - s < 80 && q - s > -6 { pune(m.punct, Loc(V3(0, 0, -Float(q - s)))) }
        }

        // --- personajul
        umbra(x, 0.02, a.zboara ? 1.1 : 0.55, a.zboara ? 0.9 : 0.5, y, sol: a.peSol ? y : 0)
        if dt > 0 { vxNeted += ((x - xCadru) / dt - vxNeted) * min(1, dt * 25) }; xCadru = x
        var st = Animator.Stare(viteza: v, vitezaLaterala: vxNeted, vy: Float(a.vy), peSol: a.peSol, aluneca: a.alunecare > 0 || a.alunecaLaSol, zboara: a.zboara, parasuta: c.parasuta > 0, cazut: c.faza == .lovit || c.faza == .terminat, aAterizat: aterizat)
        if c.pregatire.mod == .contratimp, c.faza == .terminat { st.cazut = false; st.acasa = 2 }
        aterizat = false
        animator.pas(st, dt: dt)
        let inapoi: Float = st.cazut ? 0.9 * neted(timpLovit * 3) : 0
        let saltLovit: Float = st.cazut ? max(0, 1.1 * sin(min(1, timpLovit * 2.6) * .pi)) : 0
        let baza = Loc(V3(x, y + saltLovit + (a.zboara && c.parasuta == 0 ? 0.12 : 0), inapoi))
        let g0 = G.personaj.rawValue
        cadru.grupuri[g0].vizibil = c.invincibil <= 0 || c.puteri[1] > 0 || Int(timp * 12) % 4 != 0
        animator.scrie(&cadru.grupuri[g0].oase, loc: baza)
        if c.puteri[Putere.casca.rawValue] > 0 {
            let t = c.puteri[Putere.casca.rawValue]
            if t > Reglaje.avertizarePutere || Int(timp * 10) % 2 == 0 { let (p, q) = animator.cap; pune(m.casca, Loc(p + q.roteste(capCentru), q, V3(repeating: capRaza))) }
        }
        if c.invincibil > 0 { pune(m.scut, Loc(V3(x, y + 0.85, 0), .unu, V3(repeating: 1.15 + 0.05 * sin(timp * 14)))) }
        let ga = G.avion.rawValue
        cadru.grupuri[ga].vizibil = a.zboara && c.parasuta == 0
        if cadru.grupuri[ga].vizibil {
            let q = Q4(euler: V3(0.05 * sin(timp * 3), 0, -0.05 * vxNeted)), b = V3(x, y - 0.18, 0.05)
            cadru.grupuri[ga].oase[0] = Loc(b, q)
            let e = catalog.intrari[cadru.grupuri[ga].model].model.oase[1]
            cadru.grupuri[ga].oase[1] = Loc(b + q.roteste(e), q.ori(Q4(euler: V3(0, 0, timp * 31))))
            if dt > 0, calitate > 0 { praf.arunca(.praf, 1, la: b + V3(0, 0, 1.2), viteza: 0.3, sus: 0.1, marime: 0.13, viata: 0.4, greutate: 0, creste: 1) }
        }
        if c.parasuta > 0 { pune(m.parasuta, Loc(V3(x, y + 0.2, 0), euler: V3(0, timp, 0.08 * sin(timp * 6)))) }
        // praf la pași
        if a.peSol, c.faza == .alearga, dt > 0 {
            urmaPas += inainte
            let alun = a.alunecare > 0
            if urmaPas > (alun ? 0.7 : 1.9) { urmaPas = 0; praf.arunca(.praf, alun ? 2 : 1, la: V3(x + (alun ? 0 : 0.13 * (Int(timp * 9) % 2 == 0 ? 1 : -1)), y + 0.08, 0.25), viteza: 0.7, sus: 1.0, marime: 0.085, viata: 0.34, greutate: 1, creste: 1.6) }
        }

        obstacole(s); aur(s, y); obiecte(s, dt); hotul(s, dt); seful(dt)

        // --- efecte
        praf.pas(dt, inapoi: inainte, in: &cadru.grupuri, G.particule.rawValue, moale: G.moale.rawValue, vechi: G.vechi.rawValue)
        confeti.pas(dt, inapoi: inainte * 0.55, in: &cadru.grupuri, G.confeti.rawValue)
        linii(v, y)
        for i in umbra..<24 where cadru.grupuri[G.umbre.rawValue].oase[i].poz.y > -100 { cadru.grupuri[G.umbre.rawValue].oase[i] = .ascuns }
        cadru.grupuri[G.umbre.rawValue].vizibil = true
        for g in cadru.grupuri where g.vizibil { triunghiuri += catalog.intrari[g.model].model.triunghiuri }
        // --- drumul și decorul, la urmă: bucata din față e detaliată doar dacă încape în buget
        // camera nu vede nimic la mai mult de 2 m în spatele jucătorului
        let i0 = Int(((s - 2) / 20).rounded(.down)), cer = c.inBonus ? m.cerBonus : m.cer, loc = 19_950 - (cer >= 0 ? catalog.intrari[cer].model.triunghiuri : 0)
        for i in i0..<(i0 + 6) {
            let z = Double(i) * 20 - s, h = Int((UInt32(truncatingIfNeeded: i) &* 2_654_435_761) >> 7 & 0xFFFF)
            let aproape = z < (incarcat ? 0.5 : c.hot.activ || c.sef.activ ? 3 : [2, 8, 14][calitate])
            let v = c.inBonus ? h % 3 : h % 3 + (Int((Double(i) * 20 / Reglaje.punctControl).rounded(.down)) & 1) * 3
            let bun = c.inBonus ? m.bonus[v] : m.drum[v], slab = c.inBonus ? m.bonusD[v] : m.drumD[v]
            let incape = bun >= 0 && triunghiuri + catalog.intrari[bun].model.triunghiuri + (i0 + 5 - i) * 1_100 <= loc
            pune(aproape && incape ? bun : slab, Loc(V3(0, 0, -Float(z))))
        }

        // --- camera
        func spre(_ q: inout Float, _ t: Float, _ k: Float) { q += (t - q) * min(1, dt * k) }
        spre(&camX, x * 0.62, 9); spre(&camY, max(0, y - (a.peSol ? 0 : 0.6)) * (a.zboara ? 0.85 : 0.5), a.zboara ? 5 : 7)
        spre(&camSef, c.sef.activ ? 1 : 0, 2.5); spre(&camZbor, a.zboara ? 1 : 0, 3)
        tremur = max(0, tremur - dt * 2.4)
        let t = tremur * tremur * 0.22, tx = t * sin(timp * 71), ty = t * sin(timp * 83 + 1)
        let alerg = limita((Float(c.viteza) - 9) / 13)
        cadru.ochi = V3(camX + tx, 3.55 + camY + ty + 0.35 * camZbor, 5.3 + 0.35 * alerg)
        cadru.tinta = V3(camX * 0.86 + x * 0.05 + tx, 1.05 + camY * 0.92 + 0.75 * camSef, -6.5)
        cadru.unghi = 57 + 7 * alerg + 3 * camZbor + 3 * camSef
        cadru.ruliu = -0.0022 * vxNeted
        pune(cer, Loc(V3(cadru.ochi.x, cadru.ochi.y - 3, cadru.ochi.z)))
    }

    private func linii(_ v: Float, _ y: Float) {
        let g = G.linii.rawValue, pe = calitate > 0 && (v > 14.5 || cursa.alergator.zboara) && cursa.faza == .alearga
        cadru.grupuri[g].vizibil = pe
        guard pe else { return }
        for i in 0..<12 {
            let q = Float(i), u = (q * 0.618).truncatingRemainder(dividingBy: 1) * 2 * .pi, r: Float = 3.4 + (q * 0.37).truncatingRemainder(dividingBy: 1) * 2.4
            let z = 6 - (timp * (30 + v) + q * 17.3).truncatingRemainder(dividingBy: 60)
            cadru.grupuri[g].oase[i] = Loc(V3(camX + cos(u) * r, 2.6 + y * 0.8 + abs(sin(u)) * r * 0.9, z - 54 + 60 * limita((timp * 0.5 + q * 0.3).truncatingRemainder(dividingBy: 1))), .unu, V3(0.022, 0.022, 3.2 + v * 0.09))
        }
    }

    private func obstacole(_ s: Double) {
        var ultimSemafor = -1.0
        for o in cursa.camp.obstacole {
            let d = o.z - s
            guard d < 78, o.sfarsit - s > -4 else { continue }
            let p = o.poza(s: s), x = Float(p.x), z = -Float(p.z - s), y = Float(p.y), l = Float(o.lungime)
            switch o.fel {
            case .platforma:
                pune(m.rampa, Loc(V3(x, 0, z + Float(o.rampa))), departe: d)
                let n = max(1, Int((l / 8).rounded())), k = l / Float(n)
                for i in 0..<n where Double(i) * Double(k) + d > -k0(k) && Double(i) * Double(k) + d < 78 { pune(m.platforma, Loc(V3(x, 0, z - Float(i) * k), .unu, V3(1, 1, k / 8)), departe: d + Double(Float(i) * k)) }
                umbra(x, z - l / 2 + 1.5, 1.25, l / 2 + 2.4)
                continue
            case .groapa:
                if o.miscare == .dispare {
                    if p.stare <= 0 { if d < 60, Int(timp * 6) % 2 == 0 { pune(m.tinta, Loc(V3(x, 0.02, z - l * 0.3))) }; continue }
                    let k = neted(Float(p.stare))
                    pune(m.groapa, Loc(V3(x, 0, z - l / 2 + l / 2 * k), .unu, V3(k, 1, l * k)))
                } else { pune(m.groapa, Loc(V3(x, 0, z), .unu, V3(1, 1, l))) }
                continue
            case .gheata: pune(m.obstacole[6][0], Loc(V3(0, 0, z), .unu, V3(1, 1, l))); continue
            case .vant:
                pune(m.obstacole[7][0], Loc(V3(0, 0.1 * sin(timp * 5), z), .unu, V3(Float(o.directie), 1, 1))); continue
            default: break
            }
            var idx = m.obstacole[Int(o.fel.rawValue)][Int(min(9, o.model))]
            var loc = Loc(V3(x, y, z)), lat: Float = 0.95, lung = max(0.55, min(3, l / 2 + 0.25))
            if o.model == 9 {
                if o.miscare == .cade {
                    idx = m.bomba; loc.poz.y += 0.55; loc.poz.z -= 0.5; loc.rot = Q4(euler: V3(0, 0, 0.15 * sin(timp * 9 + z)))
                    if p.stare < 1 || Int(timp * 8) % 2 == 0 { pune(m.tinta, Loc(V3(x, 0.02, z - 0.5), euler: V3(0, timp * 2, 0))) }
                    if p.stare <= 0 { continue }
                } else {
                    idx = o.fel == .jos ? m.sefJos : o.fel == .inalt ? m.sefInalt : m.sefPlin
                    if d > o.avertizare + 4 { continue }
                }
            } else if o.miscare == .cade {
                if p.stare <= 0 { continue }
                if p.stare < 1, d < 60 { pune(m.tinta, Loc(V3(x, 0.02, z - 0.6))) }
                if o.model == 3 { loc.rot = Q4(euler: V3(y * 0.4, y * 0.3, 0)) }
                if o.model == 8 {       // aruncat de hoț: iese repede din dreptul scorului, se rotește și aterizează la aceeași clipă
                    let f = 1 - Float(p.stare); loc.poz.y = 11 * f * f; loc.rot = Q4(euler: V3(f * 1.6, 0, f * 1.1 * (o.banda == 0 ? 1 : -1)))
                    loc.scara = V3(repeating: min(1, 0.35 + Float(p.stare) * 3))
                }
            } else if o.miscare == .ritm {
                if o.fel == .plin, m.plinRitm >= 0 { idx = m.plinRitm }
                if p.stare == 0 { loc.scara = V3(1, 0.07, 1); lat = 0 }
            } else if o.miscare == .vine {
                if o.fel == .jos { loc.poz.y += 0.42; loc.poz.z -= 0.42; loc.rot = Q4(euler: V3(Float(p.z - s) * -2.4, 0, 0)) }      // buștean care se rostogolește
                if o.model == 3, m.semafor >= 0, ultimSemafor != o.z { ultimSemafor = o.z; pune(m.semafor, Loc(V3(0, 0, z + 1))) }
                lung = min(3.4, l / 2 + 0.3)
            } else if o.miscare == .traverseaza {
                loc.poz.y += 0.12 * sin(timp * 6); loc.scara = V3(o.directie < 0 ? 1 : -1, 1, l / 6); lat = 0
            }
            pune(idx, loc, departe: d)
            if lat > 0 { umbra(x, z - min(2.2, l / 2), lat, lung, min(y, loc.poz.y)) }
        }
    }
    @inline(__always) private func k0(_ k: Float) -> Double { Double(k) + 5 }

    private func aur(_ s: Double, _ y: Float) {
        let dublu = cursa.puteri[Putere.aurDublu.rawValue] > 0
        let g = dublu ? G.aur2.rawValue : G.aur.rawValue
        cadru.grupuri[dublu ? G.aur.rawValue : G.aur2.rawValue].vizibil = false
        var aproape = 0, departe = 10
        cadru.grupuri[g].oase.withUnsafeMutableBufferPointer { oase in
            for q in cursa.camp.monede {
                let d = q.z - s
                guard d < 64, d > -3, !(cursa.alergator.zboara && d > 30 && q.y < 3) else { continue }
                let i: Int
                if d < 16, aproape < 10 { i = aproape; aproape += 1 } else if departe < 40 { i = departe; departe += 1 } else { continue }
                let u = timp * 3.4 + Float(q.z) * 0.3
                oase[i] = Loc(V3(Float(q.x), Float(q.y) + 0.06 * sin(u * 1.3), -Float(d)), Q4(0, sin(u / 2), 0, cos(u / 2)), .one)
            }
            for i in aproape..<10 where oase[i].poz.y > -100 { oase[i] = .ascuns }
            for i in departe..<40 where oase[i].poz.y > -100 { oase[i] = .ascuns }
        }
        cadru.grupuri[g].vizibil = aproape > 0 || departe > 10
    }

    private func obiecte(_ s: Double, _ dt: Float) {
        let gp = G.portal.rawValue
        cadru.grupuri[gp].vizibil = false
        for o in cursa.camp.obiecte {
            let d = o.z - s
            guard d < 72, d > -4 else { continue }
            let x = Float(o.x), z = -Float(d)
            if o.fel == .portal {
                guard cadru.grupuri[gp].model >= 0 else { continue }
                cadru.grupuri[gp].vizibil = true
                cadru.grupuri[gp].oase[0] = Loc(V3(x, 0, z))
                cadru.grupuri[gp].oase[1] = Loc(V3(x, 1.55, z), euler: V3(0, 0, timp * 1.8))
                continue
            }
            let bomba = o.fel == .bombaAlbastra
            pune(m.obiecte[Int(o.fel.rawValue)], Loc(V3(x, Float(o.y) + (bomba ? -0.3 : 0.15 + 0.12 * sin(timp * 3)), z), euler: V3(0, 0.45 * sin(timp * 2.2), 0), bomba ? 1.05 + 0.08 * sin(timp * 10) : 1))
            umbra(x, z, 0.55, 0.4, 0.5)
        }
        if cursa.sef.bombaZbor > 0 {      // bomba șutată înapoi
            let f = 1 - Float(cursa.sef.bombaZbor / 0.45), z = -Float(cursa.sef.decalaj) * f
            pune(m.obiecte[8], Loc(V3(Float(cursa.alergator.x) * (1 - f) + Float(cursa.sef.x) * f, 0.8 + 3 * sin(f * .pi) + 1.4 * f, z), euler: V3(timp * 20, 0, 0)))
        }
    }

    private func hotul(_ s: Double, _ dt: Float) {
        let g = G.hot.rawValue, h = cursa.hot
        hotPlecat += dt
        let pleaca = hotPlecat < 1.7
        cadru.grupuri[g].vizibil = (h.activ || pleaca) && cadru.grupuri[g].model >= 0
        guard cadru.grupuri[g].vizibil else { return }
        var st = Animator.Stare(viteza: Float(cursa.viteza) * 0.9)
        var rot = V3.zero
        if h.activ { hotPoz = V3(Float(h.x), 0, -Float(h.decalaj)) } else {
            let t = hotPlecat
            st.peSol = false; st.vy = 5
            if hotLovit { hotPoz.y = 6 * t - 4 * t * t; hotPoz.z -= dt * 6; rot = V3(0, t * 13, 0.4); if t > 1.4 { hotPoz.y = -500 } } else { hotPoz.y = 3 * t * t + t; hotPoz.z -= dt * (6 + 10 * t) }
        }
        if cursa.faza != .alearga { st.viteza = 0; st.acasa = 2; rot.y = .pi }
        let rade = !hotLovit && (pleaca || cursa.faza != .alearga)
        animHot.rade = rade ? 0.6 + 0.4 * sin(timp * 18) : 0
        animHot.priveste = V3(0, rade && cursa.faza == .alearga ? 2.6 : h.activ && h.decalaj < 14 ? 1.9 * sin(timp * 2) : 0, 0)
        animHot.pas(st, dt: dt)
        animHot.scrie(&cadru.grupuri[g].oase, loc: Loc(hotPoz, euler: rot))
        umbra(hotPoz.x, hotPoz.z, 0.85, 0.75, hotPoz.y)
        if h.activ, dt > 0, Int(timp * 9) % 3 == 0 { praf.arunca(.scanteie, 1, la: hotPoz + V3(0.1, 1.7, 0.7), viteza: 1, sus: 2.5, marime: 0.12, viata: 0.5) }
    }

    private func seful(_ dt: Float) {
        let g = G.sef.rawValue, b = cursa.sef
        if sefCade > 0 { sefCade += dt; if sefCade > 1.6 { sefCade = 0 } }
        let vede = b.activ || b.pleaca > 0 || sefCade > 0
        cadru.grupuri[g].vizibil = vede && cadru.grupuri[g].model >= 0
        guard cadru.grupuri[g].vizibil else { return }
        if b.activ { sefX = Float(b.x) }
        let z = -Float(b.decalaj), lovit = Float(b.lovit)
        var p = V3(sefX, 0.5 + 0.22 * sin(timp * 2.4), z), r = V3(0, 0.05 * sin(timp * 1.3), 0.06 * sin(timp * 1.9))
        if lovit > 0 { r.z += 0.35 * lovit * sin(timp * 40); p.y += lovit }
        if sefCade > 0 {
            p.y -= 2.2 * sefCade * sefCade; r.x -= 0.4 * sefCade; r.z += 0.8 * sefCade
            if dt > 0, Int(timp * 14) % 2 == 0 { praf.arunca(.foc, 2, la: p + V3(0, 3, 0), viteza: 4, sus: 3, marime: 0.7, viata: 0.4, greutate: 2, creste: 0.6); praf.arunca(.fum, 1, la: p + V3(0, 3, 0), viteza: 2, sus: 3, marime: 0.8, viata: 0.8, greutate: 0, creste: 1) }
        } else if b.pleaca > 0 { p.y += 2.5 * pow(1.5 - Float(b.pleaca), 2) }
        let q = Q4(euler: r), piv = catalog.intrari[cadru.grupuri[g].model].model.oase
        func misc(_ i: Int) -> V3 {
            switch i {
            case 1: V3(0, 0, timp * 16)
            case 2: V3(0, 0.35 * sin(timp * 2.2), 0)
            case 3: V3(0.12 * sin(timp * 5), 0, 0)
            default: V3(0.05 * sin(timp * 4), 0.35 * sin(timp * 1.6), 0.1 * sin(timp * 7))
            }
        }
        for i in 0..<min(piv.count, 5) {
            cadru.grupuri[g].oase[i] = Loc(p + q.roteste(piv[i]), i == 0 ? q : q.ori(Q4(euler: misc(i))))
        }
        umbra(p.x, z, 2.1, 2.6, p.y)
        // avariat: fum
        if b.activ, b.viata < 3, dt > 0, Int(timp * 10) % (b.viata == 1 ? 2 : 4) == 0 { praf.arunca(.fum, 1, la: p + V3(0.5, 3.4, 0), viteza: 0.6, sus: 2.4, marime: 0.35, viata: 0.8, greutate: 0, creste: 1.5) }
    }
}
