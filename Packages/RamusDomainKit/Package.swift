// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "RamusDomainKit",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "RamusDomainKit",
            targets: ["RamusDomainKit"]
        )
    ],
    targets: [
        .target(
            name: "RamusDomainKit"
        ),
        .testTarget(
            name: "RamusDomainKitTests",
            dependencies: ["RamusDomainKit"]
        )
    ]
)
