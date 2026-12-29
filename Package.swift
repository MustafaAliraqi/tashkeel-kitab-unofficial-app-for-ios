// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TashkeelKitab",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "TashkeelKitabShared", targets: ["TashkeelKitabShared"])
    ],
    targets: [
        .target(
            name: "TashkeelKitabShared",
            path: "Shared"
        ),
        .testTarget(
            name: "TashkeelKitabTests",
            dependencies: ["TashkeelKitabShared"],
            path: "Tests"
        )
    ]
)
