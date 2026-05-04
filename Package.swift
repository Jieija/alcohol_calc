// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "alcohol_calc",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "alcohol_calc",
            targets: ["alcohol_calc"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "alcohol_calc"
        ),
        .testTarget(
            name: "alcohol_calcTests",
            dependencies: ["alcohol_calc"]
        ),
    ]
)
