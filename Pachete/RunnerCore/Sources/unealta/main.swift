import Foundation
import Regie
import RunnerCore

// FARA=praf,contur unealta … : aceeași comandă, fără îmbunătățirile numite
if let f = ProcessInfo.processInfo.environment["FARA"] { Grafica.faraCele(f) }
let arg = CommandLine.arguments
switch arg.count > 1 ? arg[1] : "" {
case "trasee":      // unealta trasee <câte> [lumea]
    let n = Int(arg[2])!, lumi = arg.count > 3 ? [Lume(rawValue: Int(arg[3])!)!] : Lume.allCases
    for l in lumi {
        var rele = 0, exemplu = ""
        for i in 0..<n {
            var z = Zar(UInt64(i) &* 7919 &+ 13)
            let start = z.real(0, Reglaje.distantaMaxim + 1500)
            var g = Generator(samanta: UInt64(i), lume: l, greutate: Double(i % 4), start: start), c = Camp()
            let mod: Generator.Mod = i % 5 == 4 ? .sef : i % 5 == 3 ? .hot : .normal
            g.umple(panaLa: start + 260, mod: mod, sefNivel: i % 11, in: &c)
            let r = Verificator.verifica(c, lume: l, de: start, la: start + 250, banda: 1)
            if !r.trece { rele += 1; if exemplu.isEmpty { exemplu = "sămânța \(i), mod \(mod), blocat la +\(Int(r.blocatLa - start)) m, pași \(r.pasi)" } }
        }
        print("\(l.nume): \(n - rele)/\(n) trasee bune \(exemplu)")
        if rele > 0 { exit(1) }
    }
case "arata":       // unealta arata <lumea> <sămânța>
    let l = Lume(rawValue: Int(arg[2])!)!, i = Int(arg[3])!
    var z = Zar(UInt64(i) &* 7919 &+ 13)
    let start = z.real(0, Reglaje.distantaMaxim + 1500)
    var g = Generator(samanta: UInt64(i), lume: l, greutate: Double(i % 4), start: start), c = Camp()
    g.umple(panaLa: start + 260, mod: i % 5 == 4 ? .sef : i % 5 == 3 ? .hot : .normal, sefNivel: i % 11, in: &c)
    let r = Verificator.verifica(c, lume: l, de: start, la: start + 250, banda: 1)
    print("v=\(Reglaje.viteza(la: start)) trece=\(r.trece) blocat=\(r.blocatLa - start)")
    for o in c.obstacole where o.z - start < r.blocatLa - start + 15 && o.sfarsit - start > r.blocatLa - start - 260 {
        print(String(format: "  %6.1f…%6.1f", o.z - o.rampa - start, o.sfarsit - start), "banda \(o.banda) \(o.fel) \(o.miscare) dir \(o.directie)")
    }
case "curse":       // unealta curse <neatenție> <câte>: cum se descurcă botul
    for l in Lume.allCases {
        var m = 0, aur = 0.0, sefi = 0, hoti = 0, t = 0.0, bonus = 0, putere = 0, limita = 0
        let n = Int(arg[3])!
        for i in 0..<n {
            let c = Cursa(Pregatire(samanta: UInt64(i), lume: l)); var b = Bot(neatentie: Double(arg[2])!, reactie: 0.15, samanta: UInt64(i))
            while c.faza == .alearga, c.timp < 600 { b.pas(c); c.pas(); c.golesteEvenimente(); limita = max(limita, c.camp.obstacole.count) }
            m += Int(c.distanta); aur += c.aur; sefi += c.contor(.sefi); hoti += c.contor(.hoti); t += c.timp; bonus += c.contor(.bonusuri); putere += c.contor(.puteri)
        }
        print("\(l.nume): \(m / n) m, \(Int(t) / n) s, aur/min \(Int(aur / t * 60)), șefi \(Double(sefi) / Double(n)), hoți \(Double(hoti) / Double(n)), bonus \(Double(bonus) / Double(n)), puteri \(putere / n), obst max \(limita)")
    }
case "economie":    // unealta economie <slab|mediu|bun>: de la zero până la prestigiu
    let profil: (start: Double, final: Double, reactie: Double, continua: Double) = ["slab": (0.45, 0.22, 0.32, 0.2), "mediu": (0.3, 0.1, 0.24, 0.35), "bun": (0.15, 0.04, 0.17, 0.5)][arg[2]]!
    var p = Progres(), t = 0.0, z = Zar(7), ultim = 0.0, curse = 0, metri = 0.0, gataLa = 0.0
    let pePagina = 45.0 * 60                 // joacă 45 de minute pe zi
    print("Jucător \(arg[2])")
    while p.prestigiu == 0, t < 200 * 3600 {
        let zi = 1 + Int(t / pePagina), acum = Double(zi) * 86_400 + t.truncatingRemainder(dividingBy: pePagina) / pePagina * 13 * 3600
        for c in [Cufar.gratuit, .zilnic, .diamant] { if p.deschide(c, acum: acum, zi: zi, zar: &z) != nil { t += 6 } }
        let c = Cursa(p.pregatire(samanta: z.urmator()))
        var b = Bot(neatentie: profil.final + (profil.start - profil.final) * exp(-Double(curse) / 120), reactie: profil.reactie, samanta: z.urmator())
        while true {
            while c.faza == .alearga, c.timp < 900 { b.pas(c); c.pas(); c.golesteEvenimente() }
            guard c.timp < 900, let k = c.costContinuare, p.chei - k >= 3, z.sansa(profil.continua), p.platesteContinuare(k) else { break }
            c.continua()
        }
        _ = p.incheie(c, zi: zi, zar: &z)
        t += c.timp + 11; curse += 1; metri += c.distanta
        // cheltuiește: întâi upgrade-uri ieftine, apoi clădirea lumii celei mai noi
        for k in [Putere.magnet, .aurDublu, .casca, .avion] { if let c = Economie.costPutere(k, nivel: p.niveluri[k.rawValue]), Double(c.aur) < 0.02 * Double(Economie.totalLume[p.lumi - 1]) { if p.amelioreaza(k) { t += 4 } } }
        p.terminaLucrari(acum: acum)
        let l = Lume(rawValue: p.lumi - 1)!, fs = Facilitate.din(l)
        while let ales = fs.flatMap({ f in f.parti.indices.compactMap { i in p.costParte(f, i).map { ($0, f, i) } } }).min(by: { $0.0 < $1.0 }), p.construieste(ales.1, ales.2, acum: acum) != nil { t += 4 }
        // jucătorul bun și cel mediu grăbesc lucrările dacă le rămân diamante de rezervă
        for f in fs { for i in f.parti.indices { if arg[2] != "slab", let k = p.costGrabire(f, i, acum: acum), p.diamante - k > (p.lumi < 10 ? Economie.costLumeUrmatoare[p.lumi - 1] : Economie.costRebirth(0)) { _ = p.grabeste(f, i, acum: acum) } } }
        func raport(_ ce: String) {
            print(String(format: "  %-22@ %6.1f h (+%5.1f min), ziua %d, %d curse, medie %d m, multiplicator %.1f, ♦%d, chei %d, aur %d", ce as NSString, t / 3600, (t - ultim) / 60, zi, curse, Int(metri / Double(max(1, curse))), p.multiplicator, p.diamante, p.chei, p.aur))
            ultim = t; curse = 0; metri = 0
        }
        if p.terminata(l), gataLa == 0 { gataLa = t }
        if let n = p.deschideLumea() { raport("deschide \(n.nume)"); print(String(format: "        a așteptat diamantele %.0f min", (t - gataLa) / 60)); gataLa = 0; _ = p.alegePersonaj(n.rawValue) }
        if p.rebirth() != nil { raport("REBIRTH"); print(String(format: "        a așteptat diamantele %.0f min", (t - gataLa) / 60)) }
    }
    print("Total: \(Int(t / 3600)) h \(Int(t / 60) % 60) min, rebirth: \(p.prestigiu), niveluri power-up \(p.niveluri)")
case "cadre": cadre(Array(arg.dropFirst(2)))
case "vitrina": vitrina(Array(arg.dropFirst(2)))
case "buget": buget(Array(arg.dropFirst(2)))
case "alocari": alocari(Array(arg.dropFirst(2)))
default: print("unealta trasee <câte> [lumea]")
}
