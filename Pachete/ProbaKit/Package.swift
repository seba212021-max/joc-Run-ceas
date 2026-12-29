// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ProbaKit",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [.library(name: "ProbaKit", targets: ["ProbaKit"])],
    targets: [
        .target(name: "ProbaKit"),
        .testTarget(name: "ProbaKitTests", dependencies: ["ProbaKit"]),
    ]
)
