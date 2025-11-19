// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DockerBar",
    platforms: [
        .macOS(.v12)
    ],
    // Author: J. Michaels (https://github.com/sanchez314c)
    products: [
        .executable(
            name: "DockerBar",
            targets: ["DockerBar"]
        ),
    ],
    dependencies: [
        // Add any external dependencies here
        // .package(url: "https://github.com/example/example.git", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "DockerBar",
            dependencies: [],
            path: "Sources/DockerBar",
            linkerSettings: [
                .linkedFramework("SwiftUI"),
                .linkedFramework("AppKit"),
                .linkedFramework("Combine"),
                .linkedFramework("Foundation")
            ]
        ),
        .testTarget(
            name: "DockerBarTests",
            dependencies: ["DockerBar"],
            path: "Tests"
        ),
    ]
)