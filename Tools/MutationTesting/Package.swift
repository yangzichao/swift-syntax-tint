// swift-tools-version: 6.2
import PackageDescription

let swiftSyntax: [Target.Dependency] = [
    .product(name: "SwiftParser", package: "swift-syntax"),
    .product(name: "SwiftSyntax", package: "swift-syntax"),
]

let strictSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("ImmutableWeakCaptures"),
    .strictMemorySafety(),
    .treatAllWarnings(as: .error),
]

let package = Package(
    name: "mutation-testing",
    platforms: [.macOS(.v15)],
    products: [.executable(name: "mutation-test", targets: ["MutationTesting"])],
    dependencies: [.package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")],
    targets: [.executableTarget(name: "MutationTesting", dependencies: swiftSyntax, swiftSettings: strictSettings)],
    swiftLanguageModes: [.v6]
)
