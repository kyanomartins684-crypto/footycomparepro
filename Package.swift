// swift-tools-version: 5.9
//
//  Package.swift — DEVELOPMENT ONLY.
//
//  This package exists so the app source can be typechecked and tested from the
//  command line (`swift build`, `swift test`) without opening Xcode. It is NOT
//  used to ship the app. To build the Mac App Store product, create an Xcode
//  project and add the folders listed in the README.
//
//  It compiles every source folder except `App/FootyCompareProApp.swift`, which
//  contains the `@main` entry point that only makes sense inside an app target.

import PackageDescription

let package = Package(
    name: "FootyComparePro",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .target(
            name: "FootyComparePro",
            path: ".",
            sources: [
                "App/AppContainer.swift",
                "App/AppState.swift",
                "App/MainWindowView.swift",
                "Models",
                "Persistence",
                "Services",
                "ViewModels",
                "Views",
                "Utilities"
            ]
        ),
        .testTarget(
            name: "FootyCompareProTests",
            dependencies: ["FootyComparePro"],
            path: "Tests"
        )
    ]
)