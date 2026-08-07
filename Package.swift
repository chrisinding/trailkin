// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TrailkinPrototypeCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "TrailkinCore", targets: ["TrailkinCore"])
    ],
    targets: [
        .target(
            name: "TrailkinCore",
            path: "TrailkinPrototype",
            exclude: ["App", "Data", "Features", "Resources", "SpriteKit"],
            sources: [
                "Domain/Models/GameModels.swift",
                "Domain/Content/GameContent.swift",
                "Domain/GameRules/GameRules.swift",
                "Services/WalkingDistance/WalkingDistanceProviding.swift"
            ]
        ),
        .testTarget(
            name: "TrailkinCoreTests",
            dependencies: ["TrailkinCore"],
            path: "PortableTests"
        )
    ]
)
