// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "setup",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Setup", targets: ["Setup"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/plist", branch: "main"),
        .package(url: "https://github.com/rule-codes/process", branch: "main", traits: ["Interface"]),
    ],
    targets: [
        .target(
            name: "Setup",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Plist", package: "plist"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Interface", package: "process"),
            ]
        ),
        .testTarget(
            name: "Setup Tests",
            dependencies: [
                .target(name: "Setup"),
                .product(name: "File System", package: "file-system"),
                .product(name: "File System Test Support", package: "file-system"),
                .product(name: "Plist", package: "plist"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Interface", package: "process"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
