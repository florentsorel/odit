// swift-tools-version: 6.2

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "OditCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "OditCore", targets: ["OditCore"]),
    ],
    targets: [
        .target(
            name: "OditCore",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "OditCoreTests",
            dependencies: ["OditCore"],
            swiftSettings: swiftSettings
        ),
    ]
)
