// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "NetworkingCore",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "NetworkingCore",
            targets: ["NetworkingCore"]
        )
    ],
    targets: [
        .target(
            name: "NetworkingCore"
        ),
        .testTarget(
            name: "NetworkingCoreTests",
            dependencies: ["NetworkingCore"]
        )
    ]
)
