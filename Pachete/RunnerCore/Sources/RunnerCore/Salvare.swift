import Foundation

/// Formatul fișierului: o linie „ZORI <versiune> <crc32>”, apoi progresul în JSON.
public enum Salvare {
    public enum Eroare: Error, Equatable { case stricat, versiuneMaiNoua }

    public static func scrie(_ p: Progres) throws -> Data {
        let e = JSONEncoder(); e.outputFormatting = .sortedKeys
        let corp = try e.encode(p)
        return Data("ZORI \(Progres.versiune) \(crc32(corp))\n".utf8) + corp
    }

    public static func citeste(_ d: Data) throws -> Progres {
        guard let rand = d.firstIndex(of: 10) else { throw Eroare.stricat }
        let antet = String(decoding: d[d.startIndex..<rand], as: UTF8.self).split(separator: " ")
        var corp = Data(d[d.index(after: rand)...])
        guard antet.count == 3, antet[0] == "ZORI", let v = Int(antet[1]), let suma = UInt32(antet[2]), suma == crc32(corp) else { throw Eroare.stricat }
        guard v <= Progres.versiune else { throw Eroare.versiuneMaiNoua }
        if v < Progres.versiune {
            guard var j = try JSONSerialization.jsonObject(with: corp) as? [String: Any] else { throw Eroare.stricat }
            for pas in v..<Progres.versiune { migrari[pas - 1](&j) }
            corp = try JSONSerialization.data(withJSONObject: j)
        }
        do { return try JSONDecoder().decode(Progres.self, from: corp) } catch { throw Eroare.stricat }
    }

    /// `migrari[i]` duce de la versiunea i+1 la i+2.
    static let migrari: [(inout [String: Any]) -> Void] = [
        { j in  // 1 → 2: nivelurile clădirilor stăteau într-un singur șir de 60 de numere
            if let plat = j["cladiri"] as? [Int] { j["cladiri"] = stride(from: 0, to: plat.count, by: 6).map { Array(plat[$0..<min($0 + 6, plat.count)]) } }
        },
        { j in  // 2 → 3: câte o clădire pe lume; acum sunt 23 de facilități, iar cele vechi devin cele principale
            guard let vechi = j["cladiri"] as? [[Int]] else { return }
            j["cladiri"] = Facilitate.toate.map { f in f.principala && f.lume.rawValue < vechi.count ? vechi[f.lume.rawValue] : [] }
        },
    ]

    public static func crc32(_ d: Data) -> UInt32 {
        var c: UInt32 = 0xFFFF_FFFF
        for b in d { c ^= UInt32(b); for _ in 0..<8 { c = c >> 1 ^ (c & 1 == 1 ? 0xEDB8_8320 : 0) } }
        return ~c
    }
}

/// Scrie atomic, cu versiunea anterioară păstrată ca rezervă.
public final class Depozit: @unchecked Sendable {
    public let folder: URL
    public var principal: URL { folder.appendingPathComponent("progres.zori") }
    public var rezerva: URL { folder.appendingPathComponent("progres.rezerva") }
    var temporar: URL { folder.appendingPathComponent("progres.nou") }
    private let lacat = NSLock()

    public init(folder: URL) { self.folder = folder }

    public enum Sursa: Equatable, Sendable { case principal, rezerva, nou, versiuneMaiNoua }

    public func incarca() -> (Progres, Sursa) {
        lacat.lock(); defer { lacat.unlock() }
        var maiNoua = false
        for (u, s) in [(principal, Sursa.principal), (rezerva, .rezerva)] {
            guard let d = try? Data(contentsOf: u) else { continue }
            do { return (try Salvare.citeste(d), s) } catch { if error as? Salvare.Eroare == .versiuneMaiNoua { maiNoua = true } }
        }
        return (Progres(), maiNoua ? .versiuneMaiNoua : .nou)
    }

    public func scrie(_ p: Progres) throws {
        lacat.lock(); defer { lacat.unlock() }
        let fm = FileManager.default
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        try Salvare.scrie(p).write(to: temporar)
        guard (try? Salvare.citeste(Data(contentsOf: temporar))) != nil else { throw Salvare.Eroare.stricat }
        // doar un fișier bun devine rezervă
        if let vechi = try? Data(contentsOf: principal), (try? Salvare.citeste(vechi)) != nil {
            _ = try? fm.removeItem(at: rezerva)
            try fm.moveItem(at: principal, to: rezerva)
        } else { _ = try? fm.removeItem(at: principal) }
        try fm.moveItem(at: temporar, to: principal)
    }
}

/// Citește data de expirare din profilul de semnare (un plist aflat în interiorul unui fișier semnat).
public enum Profil {
    public static func expirare(_ d: Data) -> Date? {
        guard let a = d.range(of: Data("<?xml".utf8)), let b = d.range(of: Data("</plist>".utf8), in: a.lowerBound..<d.endIndex) else { return nil }
        let p = try? PropertyListSerialization.propertyList(from: d[a.lowerBound..<b.upperBound], options: [], format: nil) as? [String: Any]
        return p?["ExpirationDate"] as? Date
    }
}
