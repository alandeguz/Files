<p align="center">
    <img src="logo.png" width="300" max-width="50%" alt="Files" />
</p>

<p align="center">
    <img src="https://img.shields.io/badge/Swift-6.2-orange.svg" alt="Swift 6.2" />
    <a href="https://swift.org/package-manager">
        <img src="https://img.shields.io/badge/spm-compatible-brightgreen.svg?style=flat" alt="Swift Package Manager" />
    </a>
    <a href="https://x.com/johnsundell">
        <img src="https://img.shields.io/badge/twitter-@johnsundell-blue.svg?style=flat" alt="Twitter: @johnsundell" />
    </a>
    <a href="https://x.com/alan_deguzman">
        <img src="https://img.shields.io/badge/twitter-@alan_deguzman-blue.svg?style=flat" alt="Twitter: @alan_deguzman" />
    </a>
</p>

Welcome to **Files**, a compact library that provides a nicer way to handle *files* and *folders* in Swift. It’s primarily aimed at Swift scripting and tooling, but can also be embedded in applications that need to access the file system. It's essentially a thin wrapper around the `FileManager` APIs that `Foundation` provides.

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
Folder.home.subfolders.recursive.forEach { folder in
    print("Name : \(folder.name), parent: \(folder.parent)")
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
Folder.current
Folder.root
Folder.library
Folder.temporary
Folder.home
Folder.documents
```

`Folder.library` and `Folder.documents` are optional because those locations might not be available on every platform or system configuration.

## Installation

Files can be easily used in either a Swift script, a command line tool, or in an app for iOS, macOS, tvOS or Linux.

Files requires Swift 6.2 or later and supports iOS, macOS, tvOS, and Linux.

### Using the Swift Package Manager

To install Files for use in a Swift Package Manager-powered tool, script or server-side application, add Files as a package dependency and add the `Files` product to your target. For more information, see the [Swift Package Manager documentation](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/).

```swift
dependencies: [
    .package(
        url: "https://github.com/alandeguz/Files.git",
        from: "4.4.0"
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

### As a file

Since all of Files is implemented within a single file, you can easily use it in any project by simply dragging the file `Files.swift` into your Xcode project.

## Backstory

So, why was this made? As I've migrated most of my build tools and other scripts from languages like Bash, Ruby and Python to Swift, I've found myself lacking an easy way to deal with the file system. Sure, `FileManager` has a quite nice API, but it can be quite cumbersome to use because of its string-based nature, which makes simple scripts that move or rename files quickly become quite complex.

So, I made **Files**, to enable me to quickly handle files and folders, in an expressive way. And, since I love open source, I thought - why not package it up and share it with the community? :)
