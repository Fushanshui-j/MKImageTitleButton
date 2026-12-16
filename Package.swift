// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKImageTitleButton",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKImageTitleButton", targets: ["MKImageTitleButton"])],
    dependencies: [],
    targets: [
        .target(name: "MKImageTitleButton", dependencies: [])
    ]
)
