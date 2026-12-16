// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "PortkeyArchiveKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .tvOS(.v15),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "PortkeyArchiveKit",
            targets: ["PortkeyArchiveKit"]
        ),
    ],
    targets: [
        .target(
            name: "PortkeyArchiveKit"
        ),
        .testTarget(
            name: "PortkeyArchiveKitTests",
            dependencies: ["PortkeyArchiveKit"]
        ),

    ],
    swiftLanguageModes: [.v6]
)
