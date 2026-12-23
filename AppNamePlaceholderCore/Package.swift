// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let package = Package(
    name: "AppNamePlaceholderCore",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v26),
        .iOS(.v26),
    ],
    products: [
        .library(
            name: "AppNamePlaceholderCore",
            targets: ["AppNamePlaceholderCore"],
        ),
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "AppNamePlaceholderCore",
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "AppNamePlaceholderCoreTests",
            dependencies: ["AppNamePlaceholderCore"],
            swiftSettings: swiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
