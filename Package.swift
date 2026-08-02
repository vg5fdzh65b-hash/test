// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CloserCore",
    defaultLocalization: "de",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "CloserCore", targets: ["CloserCore"])
    ],
    targets: [
        .target(
            name: "CloserCore",
            path: "CloserApp",
            exclude: ["Assets.xcassets", "CloserApp.swift", "Views"],
            sources: ["Models", "Data", "Services"]
        ),
        .testTarget(
            name: "CloserCoreTests",
            dependencies: ["CloserCore"]
        )
    ]
)
