// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LoopLabCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "LoopLabCore", targets: ["LoopLabCore"])
    ],
    targets: [
        .target(name: "LoopLabCore"),
        .testTarget(name: "LoopLabCoreTests", dependencies: ["LoopLabCore"])
    ]
)
