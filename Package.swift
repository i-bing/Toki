// swift-tools-version: 6.0
import Foundation
import PackageDescription

let cltTestingPluginPath = "/Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing"
let isGitHubActions = ProcessInfo.processInfo.environment["GITHUB_ACTIONS"] == "true"
let useCLTTestingPlugin = !isGitHubActions
    && !FileManager.default.fileExists(atPath: "/Applications/Xcode.app")
    && FileManager.default.fileExists(atPath: cltTestingPluginPath)

let package = Package(
    name: "Toki",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .library(name: "TokiKit", targets: ["TokiKit"]),
        .executable(name: "Toki", targets: ["Toki"])
    ],
    targets: [
        .target(
            name: "TokiKit",
            resources: [
                .copy("Resources/Holidays")
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("EventKit"),
                .linkedFramework("Carbon"),
                .linkedFramework("ServiceManagement")
            ]
        ),
        .executableTarget(
            name: "Toki",
            dependencies: ["TokiKit"]
        ),
        .testTarget(
            name: "TokiTests",
            dependencies: ["TokiKit"],
            swiftSettings: useCLTTestingPlugin
                ? [.unsafeFlags(["-plugin-path", cltTestingPluginPath])]
                : []
        )
    ]
)
