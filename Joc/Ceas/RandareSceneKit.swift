import Regie
import SceneKit
import simd
import UIKit

/// Desenează un `Cadru` cu SceneKit. Toate nodurile se creează la încărcare; în cursă doar se mută, se arată sau se ascund.
final class RandareSceneKit: GameRenderer {
    let scena = SCNScene()
    let camera = SCNNode()
    /// Nodurile pregătite pentru un catalog. Se construiește pe orice fir, apoi se folosește cu `foloseste`.
    final class Set: @unchecked Sendable {
        let catalog: Catalog
        fileprivate let radacina = SCNNode()
        fileprivate var noduri: [[SCNNode]] = []
        fileprivate var folosite: [Int] = [], aratate: [Int] = []
        fileprivate struct Mobil { var nod: SCNNode; var oase: [SCNNode]; var vizibil = false }
        fileprivate var mobile: [Mobil?] = []
        fileprivate var incalzire = 3
        init(_ c: Catalog, _ materiale: Materiale) {
            catalog = c
            for e in c.intrari {
                let g = RandareSceneKit.geometrie(e.model), ordine = [Strat.cer: -30, .drum: -20, .groapa: -10, .obisnuit: 0, .transparent: 10][e.strat]!
                g.materials = [materiale[e]]
                if e.copii > 0 {
                    mobile.append(nil)
                    noduri.append((0..<e.copii).map { _ in
                        let n = SCNNode(geometry: g); n.isHidden = true; n.renderingOrder = ordine; n.castsShadow = false; radacina.addChildNode(n); return n
                    })
                } else {
                    noduri.append([])
                    let oase = e.model.oase.map { _ in SCNNode() }, n = SCNNode()
                    for o in oase { n.addChildNode(o) }
                    let piele = RandareSceneKit.cuOase(g, e.model, oase)
                    piele.renderingOrder = ordine; piele.castsShadow = false; n.addChildNode(piele)
                    n.isHidden = true; radacina.addChildNode(n)
                    mobile.append(Mobil(nod: n, oase: oase))
                }
            }
            folosite = [Int](repeating: 0, count: c.intrari.count); aratate = folosite
        }
    }
    /// Șase materiale, folosite de toate modelele.
    struct Materiale: @unchecked Sendable {
        fileprivate let toate: [SCNMaterial] = [(Strat.cer, false), (.drum, false), (.groapa, false), (.obisnuit, false), (.transparent, false), (.obisnuit, true)].map(RandareSceneKit.material)
        subscript(_ e: Catalog.Intrare) -> SCNMaterial {
            switch e.strat { case .cer: toate[0]; case .drum: toate[1]; case .groapa: toate[2]; case .transparent: toate[4]; case .obisnuit: e.personaj ? toate[5] : toate[3] }
        }
    }
    let materiale = Materiale()
    private var set: Set?
    private var atmosferaVeche: Atmosfera?
    private(set) var desene = 0

    init() {
        let c = SCNCamera()
        c.zNear = 0.25; c.zFar = 260; c.fieldOfView = 60; c.projectionDirection = .vertical
        c.wantsHDR = false; c.wantsDepthOfField = false; c.motionBlurIntensity = 0
        camera.camera = c
        scena.rootNode.addChildNode(camera)
    }

    // MARK: Shaderele

    /// Toată lumina se calculează pe vârfuri: curbura lumii, cerul, soarele, luciul, conturul și ceața. Pixelii doar interpolează.
    private static let argumente = """
    #pragma arguments
    float4 u_curba;
    float4 u_ceata;
    float4 u_soare;
    float4 u_sus;
    float4 u_jos;
    float4 u_cul;
    #pragma varyings
    float4 zc;
    #pragma body

    """
    private static func geometrie(_ s: Strat, _ contur: Bool) -> String {
        let inceput = argumente + """
        float4 zv = scn_node.modelViewTransform * _geometry.position;
        float zd = max(0.0, -zv.z - u_curba.z);
        float zad = -zv.z;
        float4 zm = _geometry.color;

        """
        let sfarsit = """

        zv.x += u_curba.x * zd * zd;
        zv.y += u_curba.y * zd * zd;
        _geometry.position = scn_node.inverseModelViewTransform * zv;
        """
        switch s {
        case .cer: return argumente + "out.zc = float4(_geometry.color.rgb, 1.0);"
        case .transparent: return inceput + "out.zc = float4(zm.rgb * zm.a, zm.a);" + sfarsit
        default:
            return inceput + """
            float4 zw = scn_node.modelTransform * _geometry.position;
            float3 zn = normalize((scn_node.modelTransform * float4(_geometry.normal, 0.0)).xyz);
            float3 ze = normalize(scn_frame.inverseViewTransform[3].xyz - zw.xyz);
            float za = zm.a * 255.0;
            float zlum = za > 127.5 ? (za - 128.0) / 127.0 : 0.0;
            float zluc = za > 127.5 ? 0.3 : za / 127.0;
            float3 zl = mix(u_jos.rgb, u_sus.rgb, zn.y * 0.5 + 0.5) + u_cul.rgb * smoothstep(0.38, 0.82, dot(zn, u_soare.xyz) * 0.5 + 0.5);
            float3 zr = zm.rgb * zl;
            \(contur ? "zr = mix(zr, zr * zr * (3.0 - 2.0 * zr), u_jos.w);" : "zr += u_cul.rgb * (pow(max(0.0, dot(zn, normalize(u_soare.xyz + ze))), 7.0) * step(0.97, zluc) * u_cul.w);")
            float zs = max(0.0, dot(zn, normalize(u_soare.xyz + ze)));
            zr += u_cul.rgb * (pow(zs, 28.0) * zluc * 0.85);
            float zo = 1.0 - max(0.0, dot(zn, ze));
            zr += u_sus.rgb * (zo * zo * zo * \(contur ? "u_sus.w" : "u_curba.w")) * (0.35 + 0.65 * zm.rgb);
            zr = mix(zr, zm.rgb * 1.06, zlum);
            float zf = clamp((zad - u_ceata.w) * u_soare.w, 0.0, 1.0);
            zf = zf * zf * (3.0 - 2.0 * zf);
            out.zc = float4(clamp(mix(zr, u_ceata.rgb, zf), 0.0, 1.0), 1.0);
            """ + sfarsit
        }
    }

    fileprivate static func material(_ s: Strat, _ contur: Bool) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = UIColor.white
        m.isDoubleSided = false
        m.shaderModifiers = [.geometry: geometrie(s, contur), .fragment: "#pragma varyings\nfloat4 zc;\n#pragma body\n_output.color = in.zc;"]
        switch s {
        case .cer, .groapa: m.readsFromDepthBuffer = false; m.writesToDepthBuffer = false
        case .transparent: m.writesToDepthBuffer = false; m.blendMode = .alpha; m.transparencyMode = .aOne; m.transparency = 0.999
        default: break
        }
        return m
    }

    // MARK: Încărcarea

    func incarca(_ c: Catalog) { foloseste(Set(c, materiale)) }
    /// Pe firul de randare: schimbă tot ce este pe scenă.
    func foloseste(_ s: Set) {
        guard s !== set else { return }
        set?.radacina.removeFromParentNode()
        set = s; atmosferaVeche = nil
        scena.rootNode.addChildNode(s.radacina)
    }

    fileprivate static func geometrie(_ m: ModelZM) -> SCNGeometry {
        let d = m.desfacut(), pas = 10 * 4
        var v = [Float](); v.reserveCapacity(m.varfuri * 10)
        for i in 0..<m.varfuri { for k in 0..<3 { v.append(d.pozitii[i * 3 + k]) }; for k in 0..<3 { v.append(d.normale[i * 3 + k]) }; for k in 0..<4 { v.append(d.culori[i * 4 + k]) } }
        let date = v.withUnsafeBufferPointer { Data(buffer: $0) }
        func sursa(_ s: SCNGeometrySource.Semantic, _ n: Int, _ o: Int) -> SCNGeometrySource {
            SCNGeometrySource(data: date, semantic: s, vectorCount: m.varfuri, usesFloatComponents: true, componentsPerVector: n, bytesPerComponent: 4, dataOffset: o * 4, dataStride: pas)
        }
        let g = SCNGeometry(sources: [sursa(.vertex, 3, 0), sursa(.normal, 3, 3), sursa(.color, 4, 6)], elements: [SCNGeometryElement(indices: d.indici, primitiveType: .triangles)])
        // ce se vede hotărăște regia; lumea curbată ar păcăli eliminarea automată
        g.boundingBox = (SCNVector3(-300, -300, -300), SCNVector3(300, 300, 300))
        return g
    }

    fileprivate static func cuOase(_ g: SCNGeometry, _ m: ModelZM, _ oase: [SCNNode]) -> SCNNode {
        let d = m.desfacut()
        var pondere = [Float](), index = [UInt16]()
        for i in 0..<m.varfuri { pondere += [1, 0, 0, 0]; index += [UInt16(d.oase[i]), 0, 0, 0] }
        let p = SCNGeometrySource(data: pondere.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: m.varfuri, usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
        let x = SCNGeometrySource(data: index.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneIndices, vectorCount: m.varfuri, usesFloatComponents: false, componentsPerVector: 4, bytesPerComponent: 2, dataOffset: 0, dataStride: 8)
        let inverse = m.oase.map { NSValue(scnMatrix4: SCNMatrix4MakeTranslation(-$0.x, -$0.y, -$0.z)) }
        let n = SCNNode(geometry: g)
        n.skinner = SCNSkinner(baseGeometry: g, bones: oase, boneInverseBindTransforms: inverse, boneWeights: p, boneIndices: x)
        return n
    }

    // MARK: Fiecare cadru

    @inline(__always) private static func matrice(_ l: Loc) -> simd_float4x4 {
        var m = simd_float4x4(simd_quatf(vector: l.rot))
        m.columns.0 *= l.scara.x; m.columns.1 *= l.scara.y; m.columns.2 *= l.scara.z
        m.columns.3 = simd_float4(l.poz, 1)
        return m
    }

    func aplica(_ c: Cadru) {
        guard let q = set else { return }
        for i in q.folosite.indices { q.folosite[i] = 0 }
        desene = c.instante.count
        for x in c.instante {
            let k = q.folosite[x.model]
            guard k < q.noduri[x.model].count else { continue }
            let n = q.noduri[x.model][k]
            n.simdTransform = Self.matrice(x.loc)
            if k >= q.aratate[x.model] { n.isHidden = false }
            q.folosite[x.model] = k + 1
        }
        for i in q.folosite.indices {
            if q.folosite[i] < q.aratate[i] { for k in q.folosite[i]..<q.aratate[i] { q.noduri[i][k].isHidden = true } }
            q.aratate[i] = q.folosite[i]
        }
        for g in c.grupuri where g.model >= 0 && q.mobile[g.model] != nil {
            if q.mobile[g.model]!.vizibil != g.vizibil { q.mobile[g.model]!.vizibil = g.vizibil; q.mobile[g.model]!.nod.isHidden = !g.vizibil }
            guard g.vizibil else { continue }
            desene += 1
            for i in g.oase.indices { q.mobile[g.model]!.oase[i].simdTransform = Self.matrice(g.oase[i]) }
        }
        if q.incalzire > 0 { incalzeste(q, c) }
        let f = simd_normalize(c.tinta - c.ochi), d = simd_normalize(simd_cross(f, simd_float3(0, 1, 0))), s = simd_cross(d, f), (sn, cs) = (sin(c.ruliu), cos(c.ruliu))
        camera.simdTransform = simd_float4x4(simd_float4(d * cs + s * sn, 0), simd_float4(s * cs - d * sn, 0), simd_float4(-f, 0), simd_float4(c.ochi, 1))
        camera.camera!.fieldOfView = CGFloat(c.unghi)
        atmosfera(c.atmosfera)
    }

    /// În primele cadre fiecare model se desenează o dată, cât un punct, ca placa grafică să îl aibă gata înainte de cursă.
    private func incalzeste(_ q: Set, _ c: Cadru) {
        q.incalzire -= 1
        let gata = q.incalzire == 0, loc = Self.matrice(Loc(c.tinta, .unu, V3(repeating: 0.0005)))
        for i in q.noduri.indices where q.folosite[i] == 0 {
            if let n = q.noduri[i].first { n.simdTransform = loc; n.isHidden = gata }
            if let m = q.mobile[i], !m.vizibil { m.nod.isHidden = gata; for o in m.oase { o.simdTransform = loc } }
        }
    }

    private func atmosfera(_ a: Atmosfera) {
        // curbura se schimbă încet; materialele se ating doar când diferența s-ar vedea
        let noua = atmosferaVeche.map { $0.ceata != a.ceata || $0.luciu != a.luciu || $0.contrast != a.contrast || $0.sus != a.sus } ?? true
        if !noua, let v = atmosferaVeche, abs(v.curba.x - a.curba.x) < 0.000004 { return }
        atmosferaVeche = a
        func pune(_ k: String, _ x: SIMD4<Float>) { let v = NSValue(scnVector4: SCNVector4(x.x, x.y, x.z, x.w)); for m in materiale.toate { m.setValue(v, forKey: k) } }
        pune("u_curba", SIMD4(a.curba.x, a.curba.y, 0, a.contur))
        guard noua else { return }
        pune("u_ceata", SIMD4(a.ceata, a.ceataDeLa)); pune("u_soare", SIMD4(simd_normalize(a.directieSoare), 1 / (a.ceataPanaLa - a.ceataDeLa)))
        pune("u_sus", SIMD4(a.sus, a.conturPersonaj)); pune("u_jos", SIMD4(a.jos, a.contrast)); pune("u_cul", SIMD4(a.soare, a.luciu))
        scena.background.contents = UIColor(red: CGFloat(a.ceata.x), green: CGFloat(a.ceata.y), blue: CGFloat(a.ceata.z), alpha: 1)
    }
}
