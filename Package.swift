// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Copi",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Copi", path: "Sources/Copi")
    ]
)
