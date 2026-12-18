// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ActuarialToolkit",
    products: [
        .library(name: "ActuarialCore", targets: ["ActuarialCore"]),
        .executable(name: "actuarial-demo", targets: ["ActuarialDemo"])
    ],
    targets: [
        .target(name: "ActuarialCore"),
        .executableTarget(name: "ActuarialDemo", dependencies: ["ActuarialCore"]),
        .testTarget(name: "ActuarialCoreTests", dependencies: ["ActuarialCore"])
    ]
)
