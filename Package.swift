// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "optimization-package",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Optimization",
            targets: ["Optimization"]
        )
    ],
    targets: [
        .target(
            name: "Optimization",
            dependencies: [],
            path: "sources/optimization"
        )
    ]
)
