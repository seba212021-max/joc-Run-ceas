import Foundation

/// Oasele personajelor, în aceeași ordine ca în `unelte/modele/personaje.py`.
enum Os: Int { case corp, cap, urecheS, urecheD, bratS, manaS, bratD, manaD, coapsaS, piciorS, coapsaD, piciorD, coada1, coada2, coada3, spate, pleoape, gura }

/// Felul de a se mișca al unui personaj.
struct Stil: Sendable {
    enum Alunecare { case peSpate, peBurta, ghem, ghemuit }
    enum Salt { case strans, rasucire, aripi, plutire }
    var pas: Float = 1          // amplitudinea picioarelor
    var salt: Float = 0.08      // cât saltă corpul
    var leganat: Float = 0.05
    var aplecat: Float = 0.16
    var brate: Float = 1        // amplitudinea brațelor
    var bratLateral: Float = 0.12
    var lungimePas: Float = 1
    var coada: Float = 1
    var urechi: Float = 1
    var alunecare = Alunecare.peSpate
    var saritura = Salt.strans
    /// Gestul pe care îl face din când în când în meniu (vezi `Animator.gest`).
    var gest = -1

    static let personaje: [Stil] = [
        Stil(gest: 0),
        Stil(pas: 0.8, salt: 0.13, leganat: 0.09, aplecat: 0.10, brate: 0.35, bratLateral: 0.75, lungimePas: 0.85, urechi: 1.5, alunecare: .peBurta, saritura: .aripi, gest: 1),
        Stil(pas: 0.95, salt: 0.07, leganat: 0.12, aplecat: 0.08, brate: 0.8, bratLateral: 0.35, coada: 1.3, alunecare: .ghemuit, saritura: .strans, gest: 2),
        Stil(pas: 1.05, salt: 0.06, leganat: 0.03, aplecat: 0.26, brate: 1.1, lungimePas: 0.72, alunecare: .ghem, saritura: .rasucire, gest: 3),
        Stil(pas: 0.85, salt: 0.05, leganat: 0.10, aplecat: 0.22, brate: 0.9, bratLateral: 0.25, lungimePas: 0.8, alunecare: .ghem, saritura: .strans, gest: 4),
        Stil(pas: 0.6, salt: 0.12, leganat: 0.20, aplecat: 0.05, brate: 0.5, bratLateral: 0.55, lungimePas: 0.7, alunecare: .peBurta, saritura: .strans, gest: 5),
        Stil(pas: 1.15, salt: 0.05, leganat: 0.06, aplecat: 0.42, brate: 1.2, lungimePas: 1.1, coada: 1.9, alunecare: .peBurta, saritura: .rasucire, gest: 6),
        Stil(pas: 0.8, salt: 0.07, leganat: 0.13, aplecat: 0.12, brate: 0.7, bratLateral: 0.2, lungimePas: 0.85, urechi: 1.8, alunecare: .peSpate, saritura: .strans, gest: 7),
        Stil(pas: 0.95, salt: 0.09, leganat: 0.14, aplecat: 0.06, brate: 0.25, bratLateral: 0.95, lungimePas: 0.9, alunecare: .peBurta, saritura: .aripi, gest: 8),
        Stil(pas: 1.0, salt: 0.17, leganat: 0.05, aplecat: 0.14, brate: 0.7, bratLateral: 0.3, lungimePas: 1.35, coada: 1.3, urechi: 1.6, alunecare: .peSpate, saritura: .plutire, gest: 9),
    ]
    static let ciordila = Stil(pas: 1.0, salt: 0.16, leganat: 0.12, aplecat: 0.2, brate: 0.5, bratLateral: 0.7, lungimePas: 1.25)
}

/// Amestecă pozele și calculează locul fiecărui os. Nu alocă memorie după creare.
final class Animator {
    static let parinti: [Int] = [-1, 0, 1, 1, 0, 4, 0, 6, 0, 8, 0, 10, 0, 12, 13, 0, 1, 1]
    typealias Poza = ContiguousArray<V3>

    let pivoti: [V3], stil: Stil
    private var poza = Poza(repeating: .zero, count: 18), alta = Poza(repeating: .zero, count: 18)
    private var pozitii = ContiguousArray<V3>(repeating: .zero, count: 18), rotatii = ContiguousArray<Q4>(repeating: .unu, count: 18)
    private(set) var faza: Float = 0
    private var ceas: Float = 0
    private var aer: Float = 0, aluneca: Float = 0, zbor: Float = 0, cazut: Float = 0
    private var inclinare: Float = 0, rasucire: Float = 0, turtire: Float = 0, clipire: Float = 2
    /// 0…1: cât de deschisă este gura.
    var rade: Float = 0
    var priveste = V3.zero

    struct Stare {
        var viteza: Float = 0, vitezaLaterala: Float = 0, vy: Float = 0
        var peSol = true, aluneca = false, zboara = false, parasuta = false, cazut = false, aAterizat = false
        /// 0 = aleargă, 1 = stă în meniu, 2 = se bucură.
        var acasa = 0
    }

    init(pivoti: [V3], stil: Stil) { self.pivoti = pivoti; self.stil = stil }

    func pas(_ s: Stare, dt: Float) {
        ceas += dt
        faza += s.viteza * dt / (1.35 + 0.075 * s.viteza) / stil.lungimePas * 3.1
        if faza > 1000 * .pi { faza -= 1000 * .pi }
        func spre(_ v: inout Float, _ t: Float, _ k: Float) { v += (t - v) * min(1, dt * k) }
        spre(&aer, s.peSol || s.zboara ? 0 : 1, 16); spre(&aluneca, s.aluneca ? 1 : 0, 18); spre(&zbor, s.zboara ? 1 : 0, 8); spre(&cazut, s.cazut ? 1 : 0, 9)
        spre(&inclinare, limita(s.vitezaLaterala / 14, -1, 1), 20)
        if s.peSol || s.zboara { rasucire = 0 } else { rasucire += dt }
        if s.aAterizat { turtire = 1 }
        turtire = max(0, turtire - dt * 6)
        clipire -= dt; if clipire < 0 { clipire = 2.4 + 1.3 * sin(ceas * 7) }

        if s.acasa == 0 { alearga(&poza) } else { stai(&poza, bucuros: s.acasa == 2) }
        if s.acasa == 1, stil.gest >= 0, Grafica.are(.gesturi) {
            let c = ceas.truncatingRemainder(dividingBy: 6.5), e = limita((c - 1.4) / 0.45) * limita((5 - c) / 0.45)
            if e > 0.01 { for i in 0..<18 { alta[i] = poza[i] }; gest(&alta); amesteca(e) }
        }
        if aer > 0.01 { sare(&alta, vy: s.vy); amesteca(aer) }
        if aluneca > 0.01 { aluneca(&alta); amesteca(aluneca) }
        if zbor > 0.01 { zboara(&alta, s.parasuta); amesteca(zbor) }
        if cazut > 0.01 { cade(&alta); amesteca(cazut) }
    }

    private func amesteca(_ t: Float) { let k = neted(t); for i in 0..<18 { poza[i] += (alta[i] - poza[i]) * k } }

    private func alearga(_ p: inout Poza) {
        let f = faza, s = sin(f), A = stil.pas
        p[0] = V3(-stil.aplecat, 0.12 * s, 0)
        p[1] = V3(stil.aplecat * 0.75 + 0.05 * sin(2 * f + 0.6), -0.09 * s, 0)
        for (semn, c, b, u) in [(Float(-1), 8, 4, 2), (1, 10, 6, 3)] {
            let q = sin(f + (semn > 0 ? 0 : .pi)), k = cos(f + (semn > 0 ? 0 : .pi) + 0.35)
            p[c] = V3(0.28 + 1.0 * A * q, 0, 0); p[c + 1] = V3(-0.25 - 1.35 * A * max(0, k), 0, 0)
            p[b] = V3(0.1 - 0.95 * stil.brate * q, 0, semn * stil.bratLateral); p[b + 1] = V3(0.55 + 0.75 * min(1, stil.brate) - 0.3 * q, 0, 0)
            p[u] = V3(0.22 * stil.urechi * sin(2 * f + 0.9 + semn * 0.3), 0, semn * 0.08 * stil.urechi * sin(2 * f))
        }
        for i in 0..<3 { let l = Float(i) * 0.75; p[12 + i] = V3((0.10 * sin(2 * f - l) + (i == 0 ? 0.12 : -0.05)), 0.22 * stil.coada * sin(f - l - 0.4), 0) }
        p[15] = V3(0.07 * sin(2 * f + 1.2), 0, 0.05 * s)
    }

    private func stai(_ p: inout Poza, bucuros: Bool) {
        let t = ceas, r = sin(t * 2.1)
        p[0] = V3(0, bucuros ? 0.25 * sin(t * 6) : 0.10 * sin(t * 0.7), 0); p[1] = V3(0.04 * r, 0.25 * sin(t * 0.55), 0.06 * sin(t * 0.9))
        for (semn, c, b, u) in [(Float(-1), 8, 4, 2), (1, 10, 6, 3)] {
            p[c] = V3(0, 0, semn * 0.06); p[c + 1] = .zero
            p[b] = bucuros ? V3(2.7 + 0.25 * sin(t * 12 + semn), 0, semn * 0.35) : V3(0.08 * r, 0, semn * (0.22 + 0.04 * r) * (stil.bratLateral > 0.5 ? 1.6 : 1)); p[b + 1] = V3(bucuros ? 0.3 : 0.35, 0, 0)
            p[u] = V3(0.05 * sin(t * 1.7), 0, semn * 0.05 * sin(t * 2.3 + semn) - (t.truncatingRemainder(dividingBy: 3.7) < 0.2 ? semn * 0.25 : 0))
        }
        for i in 0..<3 { p[12 + i] = V3(0.03 * r, 0.24 * stil.coada * sin(t * (bucuros ? 7 : 1.8) - Float(i) * 0.8), 0) }
        p[15] = .zero
    }

    /// Câte un gest pentru fiecare personaj: numai rotații de oase, peste poza de stat.
    private func gest(_ p: inout Poza) {
        let t = ceas
        switch stil.gest {
        case 0: p[6] = V3(0.2, 0, 2.45 + 0.32 * sin(t * 9)); p[7] = V3(0.25, 0, 0); p[1] = V3(0, 0, 0.16)      // Zori face cu mâna
        case 1: let b = abs(sin(t * 5.2)); p[1] = V3(-0.32 * b, 0.15, 0); p[0] = V3(-0.06 * b, 0.22 * sin(t * 2.6), 0); p[6] = V3(1.7, 0, 0.9); p[7] = V3(1.5 + 0.2 * b, 0, 0); p[4] = V3(1.1 + 0.35 * sin(t * 5.2), 0, -0.4)      // Pixi mixează, cu mâna la cască
        case 2: let q = sin(t * 2.4); p[0] = V3(-0.18, 0.75, 0.16 * q); p[1] = V3(0.1, -0.6, -0.12 * q); p[4] = V3(0.2, 0, -1.45 - 0.2 * q); p[6] = V3(0.2, 0, 1.45 - 0.2 * q); p[8] = V3(0.25, 0, -0.3); p[10] = V3(0.25, 0, 0.3); p[9] = V3(-0.35, 0, 0); p[11] = V3(-0.35, 0, 0)      // Coral își ține echilibrul pe placă
        case 3: let q = sin(t * 1.5); p[6] = V3(2.0, 0, 0.75); p[7] = V3(1.7, 0, 0); p[0] = V3(-0.12, 0.45 * q, 0); p[1] = V3(0.05, 0.4 * q, 0)      // Ghindă cercetează zarea
        case 4: let q = 0.5 + 0.5 * sin(t * 3); p[4] = V3(0.3, 0, -1.5); p[6] = V3(0.3, 0, 1.5); p[5] = V3(1.5 + 0.5 * q, 0, 0); p[7] = V3(1.5 + 0.5 * q, 0, 0); p[0] = V3(0.12 * q, 0, 0); p[1] = V3(0.1, 0.35 * sin(t * 1.5), 0)      // Rocco își arată mușchii
        case 5: let q = sin(t * 4.2); p[0] = V3(0, 0, 0.2 * q); p[1] = V3(0, 0, -0.22 * q); p[4] = V3(0.2, 0, -0.9 - 0.5 * q); p[6] = V3(0.2, 0, 0.9 - 0.5 * q)      // Fulg se leagănă
        case 6: let q = max(0, sin(t * 6)); p[6] = V3(0.9 + 1.5 * q, 0, 0.2); p[7] = V3(0.7 + 0.4 * q, 0, 0); p[4] = V3(1.0, 0, 0.1); p[5] = V3(0.5, 0, 0); p[0] = V3(-0.22 + 0.16 * q, 0, 0); p[1] = V3(0.1, 0, 0)      // Jar bate fierul
        case 7: p[0] = V3(-0.62, 0.3 * sin(t * 1.6), 0); p[1] = V3(0.15 + 0.12 * sin(t * 5), 0.25 * sin(t * 1.6), 0); p[4] = V3(0.7, 0, -0.35); p[6] = V3(1.3, 0, 0.2); p[7] = V3(0.6, 0, 0); p[8] = V3(0.6, 0, -0.1); p[10] = V3(0.6, 0, 0.1)      // Kiko studiază pământul
        case 8: let q = sin(t * 7); p[4] = V3(0.1, 0, -1.5 - 0.5 * q); p[6] = V3(0.1, 0, 1.5 + 0.5 * q); p[0] = V3(0.1, 0, 0); p[1] = V3(0.12, 0.2 * sin(t * 1.4), 0)      // Brisa își încălzește aripile
        case 9: let q = sin(t * 1.3); p[0] = V3(0.1 * q, 0, 0.12 * sin(t * 0.9)); p[1] = V3(0.12, 0.2 * q, 0); p[4] = V3(0.5 + 0.3 * q, 0, -1.15); p[6] = V3(0.5 - 0.3 * q, 0, 1.15); p[8] = V3(0.35 * q, 0, -0.15); p[10] = V3(-0.35 * q, 0, 0.15); p[9] = V3(-0.3, 0, 0); p[11] = V3(-0.3, 0, 0)      // Nova plutește ca în spațiu
        default: break
        }
    }

    private func sare(_ p: inout Poza, vy: Float) {
        let u = limita(vy / 9, -1, 1)      // 1 = urcă, -1 = coboară
        let aripi = stil.saritura == .aripi
        p[0] = V3(-0.12 - 0.12 * u, 0, 0); p[1] = V3(0.18 + 0.2 * u, 0, 0)
        for (semn, c, b, urc) in [(Float(-1), 8, 4, 2), (1, 10, 6, 3)] {
            let fata: Float = semn > 0 ? 1 : 0
            p[c] = V3(0.35 + 0.95 * fata + 0.25 * u, 0, 0); p[c + 1] = V3(-1.35 + 0.45 * (1 - fata) * (1 - u), 0, 0)
            p[b] = aripi ? V3(0.1, 0, semn * (1.35 + 0.55 * sin(ceas * 26))) : V3(0.4 + 1.3 * u * (0.6 + 0.4 * fata), 0, semn * (0.9 - 0.35 * u)); p[b + 1] = V3(aripi ? 0.1 : 0.6, 0, 0)
            p[urc] = V3(-0.35 * u, 0, semn * 0.2 * u)
        }
        for i in 0..<3 { p[12 + i] = V3(0.22 * u + 0.05, 0, 0) }
        p[15] = V3(-0.15 * u, 0, 0)
    }

    private func aluneca(_ p: inout Poza) {
        for i in 0..<18 { p[i] = .zero }
        switch stil.alunecare {
        case .peSpate:
            p[0] = V3(1.12, 0.12, 0.05); p[1] = V3(-0.75, 0, 0)
            p[8] = V3(0.42, 0, -0.08); p[10] = V3(0.62, 0, 0.08); p[9] = V3(-0.15, 0, 0); p[11] = V3(-0.6, 0, 0)
            p[4] = V3(-0.6, 0, -1.0); p[6] = V3(-0.6, 0, 1.0); p[5] = V3(0.4, 0, 0); p[7] = V3(0.4, 0, 0)
            for i in 12..<15 { p[i] = V3(-0.42, 0.12 * sin(ceas * 22 + Float(i)), 0) }
            p[2] = V3(0.4, 0, 0); p[3] = V3(0.4, 0, 0)
        case .peBurta:
            p[0] = V3(-1.38, 0, 0); p[1] = V3(1.15, 0, 0)
            p[4] = V3(2.6, 0, -0.3); p[6] = V3(2.6, 0, 0.3); p[8] = V3(-0.2, 0, -0.15); p[10] = V3(-0.2, 0, 0.15)
            for i in 12..<15 { p[i] = V3(0.4, 0.15 * sin(ceas * 24 + Float(i)), 0) }
            p[15] = .zero
        case .ghem:
            p[0] = V3(-(ceas * 17).truncatingRemainder(dividingBy: 2 * .pi), 0, 0); p[1] = V3(-0.95, 0, 0)
            p[4] = V3(1.5, 0, 0.2); p[6] = V3(1.5, 0, -0.2); p[5] = V3(1.4, 0, 0); p[7] = V3(1.4, 0, 0)
            p[8] = V3(2.0, 0, 0); p[10] = V3(2.0, 0, 0); p[9] = V3(-2.2, 0, 0); p[11] = V3(-2.2, 0, 0)
            p[12] = V3(1.0, 0, 0); p[13] = V3(0.8, 0, 0)
        case .ghemuit:
            p[0] = V3(-0.95, 0.9, 0); p[1] = V3(0.8, -0.8, 0)
            p[4] = V3(0.3, 0, -1.4); p[6] = V3(0.3, 0, 1.4); p[8] = V3(2.0, 0, -0.4); p[10] = V3(2.0, 0, 0.4); p[9] = V3(-2.0, 0, 0); p[11] = V3(-2.0, 0, 0)
            for i in 12..<15 { p[i] = V3(-0.1, 0.2 * sin(ceas * 14 + Float(i)), 0) }
        }
    }

    private func zboara(_ p: inout Poza, _ parasuta: Bool) {
        let t = ceas
        p[0] = V3(parasuta ? 0.12 : -0.22, 0, 0.05 * sin(t * 3)); p[1] = V3(0.15, 0.12 * sin(t * 1.7), 0)
        for (semn, c, b, u) in [(Float(-1), 8, 4, 2), (1, 10, 6, 3)] {
            p[c] = V3(parasuta ? 0.25 + 0.2 * sin(t * 5 + semn) : 1.35, 0, semn * 0.25); p[c + 1] = V3(parasuta ? -0.3 : -1.2, 0, 0)
            p[b] = parasuta ? V3(2.9, 0, semn * 0.2) : V3(1.2, 0, semn * 0.35); p[b + 1] = V3(0.2, 0, 0)
            p[u] = V3(0.35 + 0.15 * sin(t * 19 + semn), 0, 0)
        }
        for i in 0..<3 { p[12 + i] = V3(0.05, 0.15 * sin(t * 15 - Float(i)), 0) }
        p[15] = .zero
    }

    private func cade(_ p: inout Poza) {
        for i in 0..<18 { p[i] = .zero }
        p[0] = V3(1.25, 0.2, 0); p[1] = V3(-0.35, 0.3 * sin(ceas * 4), 0)
        p[4] = V3(0.3, 0, -1.5); p[6] = V3(0.3, 0, 1.5); p[8] = V3(0.75, 0, -0.35); p[10] = V3(0.55, 0, 0.35); p[9] = V3(-0.3, 0, 0); p[11] = V3(-0.5, 0, 0)
        p[2] = V3(0.3, 0, -0.4); p[3] = V3(0.3, 0, 0.4); p[12] = V3(-0.5, 0.3, 0)
    }

    /// Scrie locul oaselor pentru personajul aflat în `loc`.
    func scrie(_ oase: inout ContiguousArray<Loc>, loc: Loc) {
        var baza = loc
        // corpul saltă la fiecare pas; la alunecare și cădere stă aproape de pământ
        let nemiscat: Float = (1 - aer) * (1 - aluneca) * (1 - zbor) * (1 - cazut)
        let salt: Float = stil.salt * abs(sin(faza)) * nemiscat
        let coborare: Float = switch stil.alunecare { case .peSpate: 0.26; case .peBurta: 0.24; case .ghem: 0.12; case .ghemuit: 0.22 }
        let josAl: Float = coborare * neted(aluneca), josCad: Float = 0.27 * neted(cazut)
        let y: Float = salt - josAl - josCad - 0.06 * turtire
        let scara = loc.scara
        let peJos: Float = (1 - aer) * (1 - aluneca) * (1 - zbor)
        let leg: Float = stil.leganat * cos(faza) * peJos
        baza.rot = loc.rot.ori(Q4(euler: V3(0, -0.32 * inclinare, -0.26 * inclinare - leg)))
        var corpExtra = V3.zero
        if !(rasucire == 0) {
            if stil.saritura == .rasucire { corpExtra.x = -2 * .pi * neted(rasucire / 0.55) }
            if stil.saritura == .plutire { corpExtra.y = 0.5 * sin(rasucire * 4) }
        }
        for i in 0..<18 {
            let p = Self.parinti[i]
            let e = poza[i] + (i == 0 ? corpExtra : i == 1 ? priveste : .zero)
            if p < 0 {
                rotatii[i] = baza.rot.ori(Q4(euler: e))
                pozitii[i] = loc.poz + baza.rot.roteste((pivoti[0] + V3(0, y, 0)) * scara)
            } else {
                rotatii[i] = i >= 16 ? rotatii[p] : rotatii[p].ori(Q4(euler: e))
                pozitii[i] = pozitii[p] + rotatii[p].roteste((pivoti[i] - pivoti[p]) * scara)
            }
            var s = scara
            if i == 0 { s *= V3(1 + 0.12 * turtire, 1 - 0.14 * turtire, 1 + 0.12 * turtire) }
            if i == Os.pleoape.rawValue { s = clipire < 0.12 || cazut > 0.5 ? scara : V3(repeating: 0.0001) }
            if i == Os.gura.rawValue { let g = max(rade, cazut); s = scara * max(0.0001, g) }
            oase[i] = Loc(pozitii[i], rotatii[i], s)
        }
    }
    /// Locul capului, pentru cască.
    var cap: (V3, Q4) { (pozitii[1], rotatii[1]) }
}
