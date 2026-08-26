<p align="center">
    <img src="logo.png" width="300" max-width="50%" alt="Files" />
</p>

<p align="center">
    <img src="https://img.shields.io/badge/Swift-6.2-orange.svg" alt="Swift 6.2" />
    <a href="https://swift.org/package-manager">
        <img src="https://img.shields.io/badge/spm-compatible-brightgreen.svg?style=flat" alt="Swift Package Manager" />
    </a>
    <a href="https://x.com/alan_deguzman">
        <img src="https://img.shields.io/badge/twitter-@alan_deguzman-blue.svg?style=flat" alt="Twitter: @alan_deguzman" />
    </a>
</p>

Welcome to **Files**, a library that provides a nicer way to handle *files* and *folders* in Swift. It's essentially a thin wrapper around the `FileManager` APIs that `Foundation` provides.

## Forked

This project is a fork of the original upstream [Files](https://github.com/JohnSundell/Files). 

## Features

- [X] Modern, object-oriented API for accessing, reading and writing files & folders.
- [X] Unified, simple `do, try, catch` error handling.
- [X] Easily construct recursive and flat sequences of files and folders.

## Examples

Iterate over the files contained in a folder:

```swift
import Files

for file in try Folder(path: "MyFolder").files {
    print(file.name)
}
```

Rename all files contained in a folder:

```swift
try Folder(path: "MyFolder").files.enumerated().forEach { (index, file) in
    try file.rename(to: file.nameExcludingExtension + "\(index)")
}
```

Recursively iterate over all folders in a tree:

```swift
try Folder.home.subfolders.recursive.forEach { folder in
    print("Name: \(folder.name), parent: \(String(describing: folder.parent))")
}
```

Create, write and delete files and folders:

```swift
let folder = try Folder(path: "/Users/john/folder")
let file = try folder.createFile(named: "file.json")
try file.write("{\"hello\": \"world\"}")
try file.delete()
try folder.delete()
```

Move all files in a folder to another:

```swift
let originFolder = try Folder(path: "/Users/john/folderA")
let targetFolder = try Folder(path: "/Users/john/folderB")
try originFolder.files.move(to: targetFolder)
```

Easy access to system folders:

```swift
try Folder.current
try Folder.root
try Folder.library
try Folder.temporary
try Folder.home
try Folder.documents
```

System-folder getters throw `LocationError` when the requested location cannot be resolved or accessed.

## Installation

Files requires Swift 6.2 or later and supports iOS, macOS, tvOS, and Linux.

### Using the Swift Package Manager

To install Files for use in a Swift Package Manager-powered tool, script or server-side application, add Files as a package dependency and add the `Files` product to your target. For more information, see the [Swift Package Manager documentation](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/).

```swift
dependencies: [
    .package(
        url: "https://github.com/alandeguz/Files.git",
        from: "5.0.0"
    )
],
targets: [
    .target(
        name: "MyTarget",
        dependencies: [
            .product(name: "Files", package: "Files")
        ]
    )
]
```
