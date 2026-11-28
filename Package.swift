// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "EPNnav",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        // An xtool project should contain exactly one library product,
        // representing the main app.
        .library(
            name: "EPNnav",
            targets: ["EPNnav"]
        ),
    ],
    targets: [
        .target(
            name: "EPNnav"
        ),
    ]
)
