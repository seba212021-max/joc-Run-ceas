// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RunnerCore",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [.library(name: "RunnerCore", targets: ["RunnerCore", "Regie"])],
    targets: [
        .target(name: "RunnerCore"),
        // Ce se vede: camera, animațiile, efectele. Tot Swift pur, ca să poată fi testat și previzualizat fără Mac.
        .target(name: "Regie", dependencies: ["RunnerCore"]),
        .executableTarget(name: "unealta", dependencies: ["RunnerCore", "Regie"]),
        .testTarget(name: "RunnerCoreTests", dependencies: ["RunnerCore", "Regie"]),
    ]
)
