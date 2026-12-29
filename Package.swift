// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "OneClikSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "OneClik", targets: ["OneClik"])
    ],
    targets: [
        .binaryTarget(
            name: "OneClik",
            path: "OneClik.xcframework.zip"
        )
    ]
)
