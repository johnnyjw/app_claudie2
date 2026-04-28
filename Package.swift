// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ChecklistApp",
    platforms: [.iOS(.v16)],
    targets: [
        .executableTarget(
            name: "ChecklistApp",
            path: "Sources"
        )
    ]
)
