// swift-tools-version:6.2

//
//  Package.swift
//  Files
//
//  Copyright (c) 2026 Alan DeGuzman
//  Copyright (c) 2017-2019 John Sundell
//

import PackageDescription

let package = Package(
    name: "Files",
    products: [
        .library(name: "Files", targets: ["Files"])
    ],
    targets: [
        .target(
            name: "Files"
        ),
        .testTarget(
            name: "FilesTests",
            dependencies: ["Files"]
        )
    ]
)
