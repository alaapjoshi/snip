// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "Snip",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "SnipCore", targets: ["SnipCore"]),
        .executable(name: "Snip", targets: ["Snip"])
    ],
    targets: [
        .target(name: "SnipCore"),
        .executableTarget(name: "Snip", dependencies: ["SnipCore"]),
        .testTarget(name: "SnipCoreTests", dependencies: ["SnipCore"])
    ]
)
