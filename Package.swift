// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Xophie",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    dependencies: [
        .package(url: "https://github.com/livekit/client-sdk-swift", from: "2.0.0")
    ],
    targets: [
        .target(
            name: "Xophie",
            dependencies: [
                .product(name: "LiveKit", package: "client-sdk-swift")
            ]
        )
    ]
)
