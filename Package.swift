// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "desktop-widget-timer",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "TimerCore"),
        .executableTarget(name: "AnimalTimer", dependencies: ["TimerCore"]),
        .executableTarget(name: "TimerChecks", dependencies: ["TimerCore"], path: "Tests")
    ]
)
