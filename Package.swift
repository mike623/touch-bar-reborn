// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TouchBarReborn",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "TouchBarReborn", targets: ["TouchBarReborn"])
    ],
    targets: [
        .executableTarget(
            name: "TouchBarReborn"
        ),
        .testTarget(
            name: "TouchBarRebornTests",
            dependencies: ["TouchBarReborn"]
        )
    ]
)
