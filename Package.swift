// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "CodexQuota", platforms: [.macOS(.v12)], products: [
    .executable(name: "QuotaBar", targets: ["QuotaBar"])
], targets: [
    .target(name: "TouchBarBridge", publicHeadersPath: "include", linkerSettings: [.linkedFramework("AppKit")]),
    .executableTarget(name: "QuotaBar", dependencies: ["TouchBarBridge"])
])
