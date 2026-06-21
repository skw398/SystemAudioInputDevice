// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "SystemAudioInputDevice",
    platforms: [
        .macOS("14.2")
    ],
    products: [
        .executable(name: "SystemAudioInputDevice", targets: ["SystemAudioInputDevice"])
    ],
    targets: [
        .executableTarget(name: "SystemAudioInputDevice")
    ],
    swiftLanguageModes: [.v6],
)
