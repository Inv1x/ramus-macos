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
        ),
        .executable(
            name: "ramusrsfinspect",
            targets: ["RamusRSFInspect"]
        )
    ],
    targets: [
        .target(
            name: "RamusDomainKit"
        ),
        .executableTarget(
            name: "RamusRSFInspect",
            dependencies: ["RamusDomainKit"],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        ),
        .testTarget(
            name: "RamusDomainKitTests",
            dependencies: ["RamusDomainKit"]
        )
    ]
)
