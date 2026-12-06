// swift-tools-version: 5.10
// MyGo Music iOS 版 Swift Package 配置

import PackageDescription

let package = Package(
    name: "MyGoMusic",
    defaultLocalization: "zh-Hans",
    platforms: [
        .iOS(.v16),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "MyGoMusicCore",
            targets: ["MyGoMusicCore"]
        ),
        .library(
            name: "MyGoMusicUI",
            targets: ["MyGoMusicUI"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/LeoNatan/LNPopupController.git", from: "4.0.0")
    ],
    targets: [
        .target(name: "MyGoMusicCore", resources: [.copy("Resources/MyGoTypeScript.js")]),
        .target(
            name: "MyGoMusicUI",
            dependencies: [
                "MyGoMusicCore",
                .product(
                    name: "LNPopupController-Static",
                    package: "LNPopupController",
                    condition: .when(platforms: [.iOS])
                )
            ]
        ),
        .executableTarget(
            name: "MyGoMusicVerifier",
            dependencies: ["MyGoMusicCore", "MyGoMusicUI"]
        ),
        .testTarget(
            name: "MyGoMusicTests",
            dependencies: ["MyGoMusicCore", "MyGoMusicUI"]
        )
    ]
)
