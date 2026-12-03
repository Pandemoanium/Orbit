// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "OrbitCore", products: [.library(name: "OrbitCore", targets: ["OrbitCore"])], targets: [.target(name: "OrbitCore"), .testTarget(name: "OrbitCoreTests", dependencies: ["OrbitCore"])])
