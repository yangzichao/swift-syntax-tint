// swift-tools-version: 6.0
import PackageDescription

let strictSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "swift-syntax-tint",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
    products: [.library(name: "SyntaxTint", targets: ["SyntaxTint"])],
    targets: [
        .target(name: "SyntaxTint", swiftSettings: strictSettings),
        .testTarget(name: "SyntaxTintTests", dependencies: ["SyntaxTint"], swiftSettings: strictSettings),
    ],
    swiftLanguageModes: [.v6]
)
