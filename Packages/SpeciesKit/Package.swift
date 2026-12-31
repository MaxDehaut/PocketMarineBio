// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SpeciesKit",
    // macOS is listed only so the tests run from the command line, without a simulator.
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "SpeciesKit", targets: ["SpeciesKit"])],
    targets: [
        .target(name: "SpeciesKit", resources: [
            .copy("Resources/Taxonomy"),
            .copy("Resources/Places.json"),
            .copy("Resources/Taxonomy.json"),
            .copy("Resources/species.json"),
        ]),
        .testTarget(name: "SpeciesKitTests", dependencies: ["SpeciesKit"]),
    ]
)
