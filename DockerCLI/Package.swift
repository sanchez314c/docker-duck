// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DockerCLI",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "DockerCLI",
            targets: ["DockerCLI"]),
        .executable(
            name: "DockerCLITest",
            targets: ["DockerCLITest"]),
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "DockerCLI",
            dependencies: []),
        .executableTarget(
            name: "DockerCLITest",
            dependencies: ["DockerCLI"]),
        .testTarget(
            name: "DockerCLITests",
            dependencies: ["DockerCLI"]),
    ]
)