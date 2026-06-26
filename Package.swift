// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GambitScreenshotKit",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .library(
            name: "GambitScreenshotKit",
            targets: ["GambitScreenshotKit"]
        )
    ],
    targets: [
        .target(
            name: "GambitScreenshotKit",
            path: "Sources/GambitScreenshotKit"
        )
    ]
)
