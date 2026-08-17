// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RandonPharses",
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "RandonPharsesCore",
            path: "Sources/RandonPharsesCore"),
        .executableTarget(
            name: "RandonPharses",
            dependencies: ["RandonPharsesCore"],
            path: "Sources/RandonPharses"),
        .testTarget(
            name: "RandonPharsesCoreTests",
            dependencies: ["RandonPharsesCore"],
            path: "Tests/RandonPharsesCoreTests"),
    ]
)
