// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// This is used instead of Package.swift from Swift 6.4 (Xcode 27). It is the same, with the OpenFeature provider
// added, and for the OS versions it needs. A change to one nearly always has to be made to the other.

let package = Package(
        name: "featurehub_swift_sdk",
        platforms: [
            // these are OpenFeature's, and the oldest that Xcode 27 can build for
            .iOS(.v15),
            .macOS(.v12),
            .tvOS(.v15),
            .watchOS(.v9),
        ],
        products: [
            .library(name: "featurehub_swift_sdk", targets: ["featurehub_swift_sdk"]),
            .library(name: "FeatureHubOpenFeature", targets: ["FeatureHubOpenFeature"]),
        ],
        dependencies: [
            .package(url: "https://github.com/Flight-School/AnyCodable", .upToNextMajor(from: "0.6.7")),
            .package(url: "https://github.com/apple/swift-log.git", .upToNextMajor(from: "1.5.2")),
            .package(url: "https://github.com/Quick/Nimble", .upToNextMajor(from: "11.2.1")),
            .package(url: "https://github.com/Brightify/Cuckoo.git", .upToNextMajor(from: "1.9.1")),
            .package(url: "https://github.com/Quick/Quick", .upToNextMajor(from: "6.1.0")),
            // before 1.0 a minor version can change the API
            .package(url: "https://github.com/open-feature/swift-sdk.git", .upToNextMinor(from: "0.7.1")),
        ],

        targets: [
            // Targets are the basic building blocks of a package. A target can define a module or a test suite.
            // Targets can depend on other targets in this package, and on products in packages which this package depends on.
            .target(
                    name: "featurehub_swift_sdk",
                    dependencies: ["AnyCodable", .product(name: "Logging", package: "swift-log") ],
                    exclude: ["pom.xml", "swift-api/Cartfile", "swift-api/README.md"]
            ),
            .testTarget(
                    name: "featurehub_swift_sdkTests",
                    dependencies: ["featurehub_swift_sdk", "Nimble", "Cuckoo", "Quick"],
                    resources: [.copy("Fixtures")]),
            .target(
                    name: "FeatureHubOpenFeature",
                    dependencies: ["featurehub_swift_sdk", .product(name: "OpenFeature", package: "swift-sdk")]),
            .testTarget(
                    name: "FeatureHubOpenFeatureTests",
                    dependencies: ["FeatureHubOpenFeature", "featurehub_swift_sdk", .product(name: "OpenFeature", package: "swift-sdk")]),
        ]
)
