// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Xiuxiu",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Xiuxiu",
            path: "Sources/Xiuxiu",
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("Vision"),
                .linkedFramework("Carbon"),
                .linkedFramework("ApplicationServices"),
            ]
        )
    ]
)
