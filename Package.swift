// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FilmTriangle",
    platforms: [
        .macOS(.v26)
    ],
    products: [
        .executable(name: "FilmTriangle", targets: ["FilmTriangle"])
    ],
    targets: [
        .executableTarget(
            name: "FilmTriangle",
            path: "Sources/FilmTriangle",
            resources: [
                .copy("Resources/film_luts.json"),
                .copy("Resources/BundledLUTs")
            ]
        )
    ]
)
