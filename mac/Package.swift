// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Lippy",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Lippy",
            path: "Sources/Lippy",
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("Vision"),
                .linkedFramework("Carbon"),
                .linkedFramework("ApplicationServices"),
            ]
        )
    ]
)
