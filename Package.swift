// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "Common",
    platforms: [.iOS(.v16), .macOS(.v14)],
    products: [
        .library(name: "Common", targets: ["Common"]),
    ],
    targets: [
        .target(name: "Common"),
        .testTarget(name: "CommonTests", dependencies: ["Common"]),
    ]
)
