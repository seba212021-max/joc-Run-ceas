import RunnerCore
import SwiftUI
import WatchConnectivity

@main
struct JocTelefonApp: App {
    @State private var t = Telefon()
    @Environment(\.scenePhase) private var faza
    var body: some Scene { WindowGroup { Principal(t: t).preferredColorScheme(.dark).tint(Lux.aur).fontDesign(.rounded) }.onChange(of: faza) { _, f in if f == .active { t.acum = Date() } } }
}

/// O copie a progresului, așa cum a venit de pe ceas.
struct Copie: Codable, Identifiable { var id: Double, date: Data }
struct RaportPrimit: Identifiable { var id: String, text: String, titlu: String }

/// Primește de pe ceas copiile și rapoartele și le păstrează în fișiere.
@Observable
final class Telefon: NSObject, WCSessionDelegate {
    var copii: [Copie] = []
    var rapoarte: [RaportPrimit] = []
    var stare = ""
    var acum = Date()
    @ObservationIgnored private let folder = URL.applicationSupportDirectory.appending(path: "Zori")
    private var fisierCopii: URL { folder.appending(path: "copii.json") }
    private var folderRapoarte: URL { folder.appending(path: "Rapoarte") }

    override init() {
        super.init()
        try? FileManager.default.createDirectory(at: folderRapoarte, withIntermediateDirectories: true)
        copii = (try? JSONDecoder().decode([Copie].self, from: Data(contentsOf: fisierCopii))) ?? []
        incarcaRapoarte()
        if UserDefaults.standard.bool(forKey: "captura") { exemplu(); return }
        if WCSession.isSupported() { WCSession.default.delegate = self; WCSession.default.activate() }
        Avertizare.programeaza()
    }
    /// Date de probă pentru captura din simulator; nu se scrie nimic pe disc.
    private func exemplu() {
        var p = Progres(); p.aur = 48_600; p.diamante = 277
        if let d = try? Salvare.scrie(p) { copii = [Copie(id: acum.timeIntervalSince1970, date: d), Copie(id: acum.timeIntervalSince1970 - 90_000, date: d)] }
        rapoarte = [RaportPrimit(id: "exemplu.json", text: "{}", titlu: "Sample report")]
    }
    private func incarcaRapoarte() {
        let f = (try? FileManager.default.contentsOfDirectory(at: folderRapoarte, includingPropertiesForKeys: nil)) ?? []
        rapoarte = f.filter { $0.pathExtension == "json" }.sorted { $0.lastPathComponent > $1.lastPathComponent }.compactMap { u in
            guard let d = try? Data(contentsOf: u), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return nil }
            let t = j["total"] as? [String: Any], fps = t?["fps"] as? Double ?? 0, s = t?["secunde"] as? Double ?? 0
            return RaportPrimit(id: u.lastPathComponent, text: String(decoding: d, as: UTF8.self), titlu: "\(String(format: "%.1f", fps)) fps · \(Int(s)) s · \(j["treapta"] as? String ?? "")" + ((j["simulator"] as? Bool ?? false) ? " · simulator" : ""))
        }
    }
    private func primesteCopie(_ d: Data, _ cand: Double) {
        guard (try? Salvare.citeste(d)) != nil, copii.first?.date != d else { return }
        copii.insert(Copie(id: cand, date: d), at: 0)
        // ultimele 10, plus câte una pe zi pentru ultimele două săptămâni
        var zile = Set<Int>()
        copii = copii.enumerated().filter { i, c in let noua = zile.insert(Int(c.id / 86_400)).inserted; return i < 10 || noua }.prefix(24).map(\.element)
        if let e = try? JSONEncoder().encode(copii) { try? e.write(to: fisierCopii, options: .atomic) }
    }
    func trimite(_ c: Copie) {
        let s = WCSession.default
        guard WCSession.isSupported(), s.activationState == .activated, s.isPaired, s.isWatchAppInstalled else { stare = "The watch isn't connected or the game isn't installed on it."; return }
        s.transferUserInfo(["restaureaza": c.date]); stare = "Sent. Open Zori on the watch and confirm there."
    }
    private func ia(_ m: [String: Any]) {
        DispatchQueue.main.async { [self] in
            if let d = m["progres"] as? Data { primesteCopie(d, m["data"] as? Double ?? Date().timeIntervalSince1970) }
            if let r = m["raport"] as? Data {
                let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd_HH-mm-ss"
                try? r.write(to: folderRapoarte.appending(path: "zori_\(f.string(from: Date())).json"), options: .atomic); incarcaRapoarte()
            }
        }
    }
    func session(_ s: WCSession, activationDidCompleteWith a: WCSessionActivationState, error: Error?) { if a == .activated, !s.receivedApplicationContext.isEmpty { ia(s.receivedApplicationContext) } }
    func sessionDidBecomeInactive(_ s: WCSession) {}
    func sessionDidDeactivate(_ s: WCSession) { s.activate() }
    func session(_ s: WCSession, didReceiveApplicationContext c: [String: Any]) { ia(c) }
    func session(_ s: WCSession, didReceiveUserInfo u: [String: Any]) { ia(u) }
}

/// Aceleași culori ca pe ceas.
enum Lux {
    static let fundal = LinearGradient(colors: [Color(red: 0.027, green: 0.027, blue: 0.051), Color(red: 0.071, green: 0.067, blue: 0.114)], startPoint: .top, endPoint: .bottom)
    static let card = Color(red: 0.106, green: 0.102, blue: 0.157), aur = Color(red: 1, green: 0.824, blue: 0.478), gata = Color(red: 0.373, green: 0.851, blue: 0.541), pericol = Color(red: 1, green: 0.42, blue: 0.4)
}
struct Principal: View {
    @Bindable var t: Telefon
    @State private var deTrimis: Copie?
    var body: some View {
        NavigationStack {
            List {
                Group {
                Section("7-day signature") {
                    Label(Semnatura.text, systemImage: (Semnatura.zile ?? 9) <= 1 ? "exclamationmark.triangle.fill" : "checkmark.seal.fill").foregroundStyle((Semnatura.zile ?? 9) <= 1 ? Lux.pericol : .white).id(t.acum)
                    Text("Version \(Semnatura.versiune)").foregroundStyle(.secondary)
                }
                Section("Watch progress") {
                    if t.copii.isEmpty { Text("No copies yet. Open Zori on the watch and play a run.").foregroundStyle(.secondary) }
                    ForEach(t.copii) { c in
                        Button { deTrimis = c } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(Date(timeIntervalSince1970: c.id).formatted(.dateTime.weekday(.wide).day().month(.wide).hour().minute().locale(Locale(identifier: "en_GB")))).foregroundStyle(.primary)
                                if let p = try? Salvare.citeste(c.date) { Text("\(p.lume.nume) · \(p.aur) gold · \(p.diamante) diamonds · gold x\(p.prestigiu + 1)").font(.footnote).foregroundStyle(.secondary) }
                            }
                        }
                    }
                    if !t.stare.isEmpty { Text(t.stare).font(.footnote).foregroundStyle(.secondary) }
                }
                Section {
                    if t.rapoarte.isEmpty { Text("No reports yet.").foregroundStyle(.secondary) }
                    ForEach(t.rapoarte) { r in NavigationLink { DetaliuRaport(r: r) } label: { VStack(alignment: .leading) { Text(r.titlu); Text(r.id).font(.footnote).foregroundStyle(.secondary) } } }
                } header: { Text("Performance tests") } footer: { Text("On the watch: Menu, Settings, Performance test. The report arrives here on its own.") }
                }.listRowBackground(Lux.card)
            }
            .scrollContentBackground(.hidden).background(Lux.fundal.ignoresSafeArea())
            .navigationTitle("Zori")
            .confirmationDialog("Put this copy on the watch? It replaces the progress there once you confirm on the watch.", isPresented: Binding(get: { deTrimis != nil }, set: { if !$0 { deTrimis = nil } }), titleVisibility: .visible) {
                Button("Send to watch") { if let c = deTrimis { t.trimite(c) }; deTrimis = nil }; Button("Cancel", role: .cancel) { deTrimis = nil }
            }
        }
    }
}
struct DetaliuRaport: View {
    let r: RaportPrimit
    var body: some View {
        ScrollView { Text(r.text).font(.system(.footnote, design: .monospaced)).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding() }
            .navigationTitle(r.titlu).navigationBarTitleDisplayMode(.inline)
            .toolbar { ShareLink(item: r.text); Button("Copy", systemImage: "doc.on.doc") { UIPasteboard.general.string = r.text } }
    }
}
