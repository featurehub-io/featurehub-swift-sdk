// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "TodoServerTests",
    platforms: [.macOS(.v12)],
    dependencies: [
        // the FeatureHub SDK from the root of this repository
        .package(name: "featurehub-swift-sdk", path: "../.."),
    ],
    targets: [
        .testTarget(
            name: "TodoServerTests",
            dependencies: [.product(name: "featurehub_swift_sdk", package: "featurehub-swift-sdk")]),
    ]
)
