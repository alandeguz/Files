/**
 *  Files
 *
 *  Copyright (c) 2017-2019 John Sundell. Licensed under the MIT license, as follows:
 *
 *  Permission is hereby granted, free of charge, to any person obtaining a copy
 *  of this software and associated documentation files (the "Software"), to deal
 *  in the Software without restriction, including without limitation the rights
 *  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 *  copies of the Software, and to permit persons to whom the Software is
 *  furnished to do so, subject to the following conditions:
 *
 *  The above copyright notice and this permission notice shall be included in all
 *  copies or substantial portions of the Software.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 *  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 *  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 *  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 *  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 *  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 *  SOFTWARE.
 */

import Foundation
import Testing
import Files

@Suite(.serialized)
final class FilesTests {
    private let folder: Folder

    init() throws {
        folder = try Folder.home.createSubfolder(named: ".filesTest-\(UUID().uuidString)")
    }

    deinit {
        try? folder.delete()
    }
    
    // MARK: - Tests
    
    @Test
    func creatingAndDeletingFile() {
        performTest {
            // Verify that the file doesn't exist
            #expect(!folder.containsFile(named: "test.txt"))

            // Create a file and verify its properties
            let file = try folder.createFile(named: "test.txt")
            #expect(file.name == "test.txt")
            #expect(file.path == folder.path + "test.txt")
            #expect(file.extension == "txt")
            #expect(file.nameExcludingExtension == "test")
            try #expect(file.read() == Data())
            
            // You should now be able to access the file using its path and through the parent
            _ = try File(path: file.path)
            #expect(folder.containsFile(named: "test.txt"))

            try file.delete()
            
            // Attempting to read the file should now throw an error
            try assert(file.read(), throwsErrorOfType: ReadError.self)
            
            // Attempting to create a File instance with the path should now also fail
            try assert(File(path: file.path), throwsErrorOfType: LocationError.self)
        }
    }

    @Test
    func creatingFileAtPath() {
        performTest {
            let path = "a/b/c.txt"

            #expect(!folder.containsFile(at: path))
            try folder.createFile(at: path, contents: Data("Hello".utf8))

            #expect(folder.containsFile(at: path))
            #expect(folder.containsSubfolder(named: "a"))
            #expect(folder.containsSubfolder(at: "a/b"))

            let file = try folder.createFileIfNeeded(at: path)
            #expect(try file.readAsString() == "Hello")
        }
    }

    @Test
    func creatingFileIfNeededAtPath() {
        performTest {
            let path = "a/b/c.txt"

            #expect(!folder.containsFile(at: path))
            var file = try folder.createFileIfNeeded(at: path, contents: Data("Hello".utf8))

            #expect(folder.containsFile(at: path))
            #expect(folder.containsSubfolder(named: "a"))
            #expect(folder.containsSubfolder(at: "a/b"))

            file = try folder.createFileIfNeeded(at: path, contents: Data())
            #expect(try file.readAsString() == "Hello")
        }
    }

    @Test
    func droppingLeadingSlashWhenCreatingFileAtPath() {
        performTest {
            let path = "/a/b/c.txt"

            #expect(!folder.containsFile(at: path))
            try folder.createFile(at: path, contents: Data("Hello".utf8))

            #expect(folder.containsFile(at: path))
            #expect(folder.containsSubfolder(named: "a"))
            #expect(folder.containsSubfolder(at: "/a/b"))

            let file = try folder.createFileIfNeeded(at: path)
            #expect(try file.readAsString() == "Hello")
        }
    }
    
    @Test
    func creatingAndDeletingFolder() {
        performTest {
            // Verify that the folder doesn't exist
            #expect(!folder.containsSubfolder(named: "folder"))

            // Create a folder and verify its properties
            let subfolder = try folder.createSubfolder(named: "folder")
            #expect(subfolder.name == "folder")
            #expect(subfolder.path == folder.path + "folder/")
            
            // You should now be able to access the folder using its path and through the parent
            _ = try Folder(path: subfolder.path)
            #expect(folder.containsSubfolder(named: "folder"))
            
            // Put a file in the folder
            let file = try subfolder.createFile(named: "file")
            try #expect(file.read() == Data())
            
            try subfolder.delete()
            
            // Attempting to create a Folder instance with the path should now fail
            try assert(Folder(path: subfolder.path), throwsErrorOfType: LocationError.self)
            
            // The file contained in the folder should now also be deleted
            try assert(file.read(), throwsErrorOfType: ReadError.self)
        }
    }

    @Test
    func creatingSubfolderAtPath() {
        performTest {
            let path = "a/b/c"

            #expect(!folder.containsSubfolder(at: path))
            try folder.createSubfolder(at: path).createFile(named: "d.txt")

            #expect(folder.containsSubfolder(at: path))
            #expect(folder.containsSubfolder(named: "a"))
            #expect(folder.containsSubfolder(at: "a/b"))
            #expect(folder.containsFile(at: "a/b/c/d.txt"))

            let subfolder = try folder.createSubfolderIfNeeded(at: path)
            #expect(subfolder.files.names() == ["d.txt"])
        }
    }

    @Test
    func droppingLeadingSlashWhenCreatingSubfolderAtPath() {
        performTest {
            let path = "a/b/c"

            #expect(!folder.containsSubfolder(at: path))
            try folder.createSubfolder(at: path).createFile(named: "d.txt")

            #expect(folder.containsSubfolder(at: path))
            #expect(folder.containsSubfolder(named: "a"))
            #expect(folder.containsSubfolder(at: "/a/b"))
            #expect(folder.containsFile(at: "/a/b/c/d.txt"))

            let subfolder = try folder.createSubfolderIfNeeded(at: path)
            #expect(subfolder.files.names() == ["d.txt"])
        }
    }

    @Test
    func readingFileAsString() {
        performTest {
            let file = try folder.createFile(named: "string", contents: "Hello".data(using: .utf8)!)
            try #expect(file.readAsString() == "Hello")
        }
    }

    @Test
    func readingFileAsInt() {
        performTest {
            let intFile = try folder.createFile(named: "int", contents: "\(7)".data(using: .utf8)!)
            try #expect(intFile.readAsInt() == 7)

            let nonIntFile = try folder.createFile(named: "nonInt", contents: "Not an int".data(using: .utf8)!)
            try assert(nonIntFile.readAsInt(), throwsErrorOfType: ReadError.self)
        }
    }
    
    @Test
    func renamingFile() {
        performTest {
            let file = try folder.createFile(named: "file.json")
            try file.rename(to: "renamedFile")
            #expect(file.name == "renamedFile.json")
            #expect(file.path == folder.path + "renamedFile.json")
            #expect(file.extension == "json")
            
            // Now try renaming the file, replacing its extension
            try file.rename(to: "other.txt", keepExtension: false)
            #expect(file.name == "other.txt")
            #expect(file.path == folder.path + "other.txt")
            #expect(file.extension == "txt")
        }
    }
    
    @Test
    func renamingFileWithNameIncludingExtension() {
        performTest {
            let file = try folder.createFile(named: "file.json")
            try file.rename(to: "renamedFile.json")
            #expect(file.name == "renamedFile.json")
            #expect(file.path == folder.path + "renamedFile.json")
            #expect(file.extension == "json")
        }
    }
    
    @Test
    func readingFileWithRelativePath() {
        performTest {
            try folder.createFile(named: "file")
            
            // Make sure we're not already in the file's parent directory
            #expect(FileManager.default.currentDirectoryPath != folder.path)
            
            #expect(FileManager.default.changeCurrentDirectoryPath(folder.path))
            let file = try File(path: "file")
            try #expect(file.read() == Data())
        }
    }
    
    @Test
    func readingFileWithTildePath() {
        performTest {
            try folder.createFile(named: "File")
            let file = try File(path: "~/\(folder.name)/File")
            try #expect(file.read() == Data())
            #expect(file.path == folder.path + "File")
        }
    }

    @Test
    func readingFileFromCurrentFoldersParent() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "folder")
            let file = try folder.createFile(named: "file")

            // Move to the subfolder
            #expect(FileManager.default.currentDirectoryPath != subfolder.path)
            #expect(FileManager.default.changeCurrentDirectoryPath(subfolder.path))

            try #expect(File(path: "../file") == file)
        }
    }

    @Test
    func readingFileWithMultipleParentReferencesWithinPath() {
        performTest {
            let subfolderA = try folder.createSubfolder(named: "A")
            try folder.createSubfolder(named: "B")
            let subfolderC = try folder.createSubfolder(named: "C")
            let file = try subfolderC.createFile(named: "file")

            try #expect(File(path: subfolderA.path + "../B/../C/file") == file)
        }
    }
    
    @Test
    func renamingFolder() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "folder")
            try subfolder.rename(to: "renamedFolder")
            #expect(subfolder.name == "renamedFolder")
            #expect(subfolder.path == folder.path + "renamedFolder/")
        }
    }

    @Test
    func accesingFileByPath() {
        performTest {
            let subfolderA = try folder.createSubfolder(named: "A")
            let subfolderB = try subfolderA.createSubfolder(named: "B")
            let file = try subfolderB.createFile(named: "C")
            try #expect(folder.file(at: "A/B/C") == file)
        }
    }

    @Test
    func accessingSubfolderByPath() {
        performTest {
            let subfolderA = try folder.createSubfolder(named: "A")
            let subfolderB = try subfolderA.createSubfolder(named: "B")
            let subfolderC = try subfolderB.createSubfolder(named: "C")
            try #expect(folder.subfolder(at: "A/B/C") == subfolderC)
        }
    }

    @Test
    func emptyingFolder() {
        performTest {
            try folder.createFile(named: "A")
            try folder.createFile(named: "B")
            #expect(folder.files.count() == 2)

            try folder.empty()
            #expect(folder.files.count() == 0)
        }
    }

    @Test
    func emptyingFolderWithHiddenFiles() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "folder")

            try subfolder.createFile(named: "A")
            try subfolder.createFile(named: ".B")
            #expect(subfolder.files.includingHidden.count() == 2)

            // Per default, hidden files should not be deleted
            try subfolder.empty()
            #expect(subfolder.files.includingHidden.count() == 1)

            try subfolder.empty(includingHidden: true)
            #expect(folder.files.count() == 0)
        }
    }
    
    @Test
    func checkingEmptyFolders() {
        performTest {
            let emptySubfolder = try folder.createSubfolder(named: "1")
            #expect(emptySubfolder.isEmpty())
            
            let subfolderWithFile = try folder.createSubfolder(named: "2")
            try subfolderWithFile.createFile(named: "A")
            #expect(!subfolderWithFile.isEmpty())
            
            let subfolderWithHiddenFile = try folder.createSubfolder(named: "3")
            try subfolderWithHiddenFile.createFile(named: ".B")
            #expect(subfolderWithHiddenFile.isEmpty())
            #expect(!subfolderWithHiddenFile.isEmpty(includingHidden: true))
            
            let subfolderWithFolder = try folder.createSubfolder(named: "3")
            try subfolderWithFolder.createSubfolder(named: "4")
            #expect(!subfolderWithFile.isEmpty())
        }
    }

    @Test
    func movingFiles() {
        performTest {
            try folder.createFile(named: "A")
            try folder.createFile(named: "B")
            #expect(folder.files.count() == 2)
            
            let subfolder = try folder.createSubfolder(named: "folder")
            try folder.files.move(to: subfolder)
            _ = try subfolder.file(named: "A")
            _ = try subfolder.file(named: "B")
            #expect(folder.files.count() == 0)
        }
    }
    
    @Test
    func copyingFiles() {
        performTest {
            let file = try folder.createFile(named: "A")
            try file.write("content")
            
            let subfolder = try folder.createSubfolder(named: "folder")
            let copiedFile = try file.copy(to: subfolder)
            _ = try folder.file(named: "A")
            _ = try subfolder.file(named: "A")
            try #expect(file.read() == subfolder.file(named: "A").read())
            try #expect(copiedFile == subfolder.file(named: "A"))
            #expect(folder.files.count() == 1)
        }
    }

    @Test
    func movingFolders() {
        performTest {
            let a = try folder.createSubfolder(named: "A")
            let b = try a.createSubfolder(named: "B")
            _ = try b.createSubfolder(named: "C")

            try b.move(to: folder)
            #expect(folder.containsSubfolder(named: "B"))
            #expect(b.containsSubfolder(named: "C"))
        }
    }
    
    @Test
    func copyingFolders() {
        performTest {
            let copyingFolder = try folder.createSubfolder(named: "A")
            
            let subfolder = try folder.createSubfolder(named: "folder")
            let copiedFolder = try copyingFolder.copy(to: subfolder)
            #expect(folder.containsSubfolder(named: "A"))
            #expect(subfolder.containsSubfolder(named: "A"))
            let expectedFolder = try subfolder.subfolder(named: "A")
            #expect(copiedFolder == expectedFolder)
            #expect(folder.subfolders.count() == 2)
            #expect(subfolder.subfolders.count() == 1)
        }
    }
    
    @Test
    func enumeratingFiles() {
        performTest {
            try folder.createFile(named: "1")
            try folder.createFile(named: "2")
            try folder.createFile(named: "3")
            
            // Hidden files should be excluded by default
            try folder.createFile(named: ".hidden")
            
            #expect(folder.files.names().sorted() == ["1", "2", "3"])
            #expect(folder.files.count() == 3)
        }
    }
    
    @Test
    func enumeratingFilesIncludingHidden() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "folder")
            try subfolder.createFile(named: ".hidden")
            try subfolder.createFile(named: "visible")
            
            let files = subfolder.files.includingHidden
            #expect(files.names().sorted() == [".hidden", "visible"])
            #expect(files.count() == 2)
        }
    }
    
    @Test
    func enumeratingFilesRecursively() {
        performTest {
            let subfolder1 = try folder.createSubfolder(named: "1")
            let subfolder2 = try folder.createSubfolder(named: "2")
            
            let subfolder1A = try subfolder1.createSubfolder(named: "A")
            let subfolder1B = try subfolder1.createSubfolder(named: "B")
            
            let subfolder2A = try subfolder2.createSubfolder(named: "A")
            let subfolder2B = try subfolder2.createSubfolder(named: "B")
            
            try subfolder1.createFile(named: "File1")
            try subfolder1A.createFile(named: "File1A")
            try subfolder1B.createFile(named: "File1B")
            try subfolder2.createFile(named: "File2")
            try subfolder2A.createFile(named: "File2A")
            try subfolder2B.createFile(named: "File2B")
            
            let expectedNames = ["File1", "File1A", "File1B", "File2", "File2A", "File2B"]
            let sequence = folder.files.recursive
            #expect(sequence.names() == expectedNames)
            #expect(sequence.count() == 6)
        }
    }
    
    @Test
    func enumeratingSubfolders() {
        performTest {
            try folder.createSubfolder(named: "1")
            try folder.createSubfolder(named: "2")
            try folder.createSubfolder(named: "3")
            
            #expect(folder.subfolders.names() == ["1", "2", "3"])
            #expect(folder.subfolders.count() == 3)
        }
    }
    
    @Test
    func enumeratingSubfoldersRecursively() {
        performTest {
            let subfolder1 = try folder.createSubfolder(named: "1")
            let subfolder2 = try folder.createSubfolder(named: "2")
            
            try subfolder1.createSubfolder(named: "1A")
            try subfolder1.createSubfolder(named: "1B")
            
            try subfolder2.createSubfolder(named: "2A")
            try subfolder2.createSubfolder(named: "2B")
            
            let expectedNames = ["1", "1A", "1B", "2", "2A", "2B"]
            let sequence = folder.subfolders.recursive
            #expect(sequence.names().sorted() == expectedNames)
            #expect(sequence.count() == 6)
        }
    }

    @Test
    func renamingFoldersWhileEnumeratingSubfoldersRecursively() {
        performTest {
            let subfolder1 = try folder.createSubfolder(named: "1")
            let subfolder2 = try folder.createSubfolder(named: "2")

            try subfolder1.createSubfolder(named: "1A")
            try subfolder1.createSubfolder(named: "1B")

            try subfolder2.createSubfolder(named: "2A")
            try subfolder2.createSubfolder(named: "2B")

            let sequence = folder.subfolders.recursive

            for folder in sequence {
                try folder.rename(to: "Folder " + folder.name)
            }

            let expectedNames = ["Folder 1", "Folder 1A", "Folder 1B", "Folder 2", "Folder 2A", "Folder 2B"]

            #expect(sequence.names().sorted() == expectedNames)
            #expect(sequence.count() == 6)
        }
    }
    
    @Test
    func firstAndLastInFileSequence() {
        performTest {
            try folder.createFile(named: "A")
            try folder.createFile(named: "B")
            try folder.createFile(named: "C")
            
            #expect(folder.files.first?.name == "A")
            #expect(folder.files.last()?.name == "C")
        }
    }

    @Test
    func convertingFileSequenceToRecursive() {
        performTest {
            try folder.createFile(named: "A")
            try folder.createFile(named: "B")

            let subfolder = try folder.createSubfolder(named: "1")
            try subfolder.createFile(named: "1A")

            let names = folder.files.recursive.names()
            #expect(names == ["A", "B", "1A"])
        }
    }

    @Test
    func modificationDate() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "Folder")
            #expect(subfolder.modificationDate.map(Calendar.current.isDateInToday) ?? false)

            let file = try folder.createFile(named: "File")
            #expect(file.modificationDate.map(Calendar.current.isDateInToday) ?? false)
        }
    }
    
    @Test
    func parent() {
        performTest {
            try #expect(folder.createFile(named: "test").parent == folder)
            
            let subfolder = try folder.createSubfolder(named: "subfolder")
            #expect(subfolder.parent == folder)
            try #expect(subfolder.createFile(named: "test").parent == subfolder)
        }
    }
    
    @Test
    func rootFolderParentIsNil() {
        performTest {
            let rootFolder = try Folder(path: "/")
            #expect(rootFolder.parent == nil)
        }
    }
    
    @Test
    func rootSubfolderParentIsRoot() {
        performTest {
            let rootFolder = try Folder(path: "/")
            let subfolder = rootFolder.subfolders.first
            #expect(subfolder?.parent == rootFolder)
        }
    }
    
    @Test
    func openingFileWithEmptyPathThrows() {
        performTest {
            try assert(File(path: ""), throwsErrorOfType: LocationError.self)
        }
    }
    
    @Test
    func deletingNonExistingFileThrows() {
        performTest {
            let file = try folder.createFile(named: "file")
            try file.delete()
            try assert(file.delete(), throwsErrorOfType: LocationError.self)
        }
    }
    
    @Test
    func writingDataToFile() {
        performTest {
            let file = try folder.createFile(named: "file")
            try #expect(file.read() == Data())
            
            let data = "New content".data(using: .utf8)!
            try file.write(data)
            try #expect(file.read() == data)
        }
    }
    
    @Test
    func writingStringToFile() {
        performTest {
            let file = try folder.createFile(named: "file")
            try #expect(file.read() == Data())
            
            try file.write("New content")
            try #expect(file.read() == "New content".data(using: .utf8))
        }
    }

    @Test
    func appendingDataToFile() {
        performTest {
            let file = try folder.createFile(named: "file")
            let data = "Old content\n".data(using: .utf8)!
            try file.write(data)

            let newData = "I'm the appended content 💯\n".data(using: .utf8)!
            try file.append(newData)
            try #expect(file.read() == "Old content\nI'm the appended content 💯\n".data(using: .utf8))
        }
    }

    @Test
    func appendingStringToFile() {
        performTest {
            let file = try folder.createFile(named: "file")
            try file.write("Old content\n")

            let newString = "I'm the appended content 💯\n"
            try file.append(newString)
            try #expect(file.read() == "Old content\nI'm the appended content 💯\n".data(using: .utf8))
        }
    }
    
    @Test
    func fileDescription() {
        performTest {
            let file = try folder.createFile(named: "file")
            #expect(file.description == "File(name: file, path: \(folder.path)file)")
        }
    }
    
    @Test
    func folderDescription() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "folder")
            #expect(subfolder.description == "Folder(name: folder, path: \(folder.path)folder/)")
        }
    }

    @Test
    func filesDescription() {
        performTest {
            let fileA = try folder.createFile(named: "fileA")
            let fileB = try folder.createFile(named: "fileB")
            #expect(folder.files.description == "\(fileA.description)\n\(fileB.description)")
        }
    }

    @Test
    func subfoldersDescription() {
        performTest {
            let folderA = try folder.createSubfolder(named: "folderA")
            let folderB = try folder.createSubfolder(named: "folderB")
            #expect(folder.subfolders.description == "\(folderA.description)\n\(folderB.description)")
        }
    }

    @Test
    func movingFolderContents() {
        performTest {
            let parentFolder = try folder.createSubfolder(named: "parentA")
            try parentFolder.createSubfolder(named: "folderA")
            try parentFolder.createSubfolder(named: "folderB")
            try parentFolder.createFile(named: "fileA")
            try parentFolder.createFile(named: "fileB")

            #expect(parentFolder.subfolders.names() == ["folderA", "folderB"])
            #expect(parentFolder.files.names() == ["fileA", "fileB"])

            let newParentFolder = try folder.createSubfolder(named: "parentB")
            try parentFolder.moveContents(to: newParentFolder)

            #expect(parentFolder.subfolders.names() == [])
            #expect(parentFolder.files.names() == [])
            #expect(newParentFolder.subfolders.names() == ["folderA", "folderB"])
            #expect(newParentFolder.files.names() == ["fileA", "fileB"])
        }
    }
    
    @Test
    func movingFolderHiddenContents() {
        performTest {
            let parentFolder = try folder.createSubfolder(named: "parent")
            try parentFolder.createFile(named: ".hidden")
            try parentFolder.createSubfolder(named: ".folder")
            
            #expect(parentFolder.files.includingHidden.names() == [".hidden"])
            #expect(parentFolder.subfolders.includingHidden.names() == [".folder"])
            
            let newParentFolder = try folder.createSubfolder(named: "parentB")
            try parentFolder.moveContents(to: newParentFolder, includeHidden: true)
            
            #expect(parentFolder.files.includingHidden.names() == [])
            #expect(parentFolder.subfolders.includingHidden.names() == [])
            #expect(newParentFolder.files.includingHidden.names() == [".hidden"])
            #expect(newParentFolder.subfolders.includingHidden.names() == [".folder"])
        }
    }

    @Test
    func accessingHomeFolder() {
        #expect(!Folder.home.path.isEmpty)
    }

    @Test
    func accessingCurrentWorkingDirectory() {
        performTest {
            let folder = try Folder(path: "")
            #expect(FileManager.default.currentDirectoryPath + "/" == folder.path)
            #expect(Folder.current == folder)
        }
    }
    
    @Test
    func nameExcludingExtensionWithLongFileName() {
        performTest {
            let file = try folder.createFile(named: "AVeryLongFileName.png")
            #expect(file.nameExcludingExtension == "AVeryLongFileName")
        }
    }

    @Test
    func nameExcludingExtensionWithoutExtension() {
        performTest {
            let file = try folder.createFile(named: "File")
            let subfolder = try folder.createSubfolder(named: "Subfolder")

            #expect(file.nameExcludingExtension == "File")
            #expect(subfolder.nameExcludingExtension == "Subfolder")
        }
    }

    @Test
    func relativePaths() {
        performTest {
            let file = try folder.createFile(named: "FileA")
            let subfolder = try folder.createSubfolder(named: "Folder")
            let fileInSubfolder = try subfolder.createFile(named: "FileB")

            #expect(file.path(relativeTo: folder) == "FileA")
            #expect(subfolder.path(relativeTo: folder) == "Folder")
            #expect(fileInSubfolder.path(relativeTo: folder) == "Folder/FileB")
        }
    }

    @Test
    func relativePathIsAbsolutePathForNonParent() {
        performTest {
            let file = try folder.createFile(named: "FileA")
            let subfolder = try folder.createSubfolder(named: "Folder")

            #expect(file.path(relativeTo: subfolder) == file.path)
        }
    }

    @Test
    func createFileIfNeeded() {
        performTest {
            let fileA = try folder.createFileIfNeeded(withName: "file", contents: "Hello".data(using: .utf8)!)
            let fileB = try folder.createFileIfNeeded(withName: "file", contents: "World".data(using: .utf8)!)
            try #expect(fileA.readAsString() == "Hello")
            try #expect(fileA.read() == fileB.read())
        }
    }

    @Test
    func createFolderIfNeeded() {
        performTest {
            let subfolderA = try folder.createSubfolderIfNeeded(withName: "Subfolder")
            try subfolderA.createFile(named: "file")
            let subfolderB = try folder.createSubfolderIfNeeded(withName: subfolderA.name)
            #expect(subfolderA == subfolderB)
            #expect(subfolderA.files.count() == subfolderB.files.count())
            #expect(subfolderA.files.first == subfolderB.files.first)
        }
    }

    @Test
    func createSubfolderIfNeeded() {
        performTest {
            let subfolderA = try folder.createSubfolderIfNeeded(withName: "folder")
            try subfolderA.createFile(named: "file")
            let subfolderB = try folder.createSubfolderIfNeeded(withName: "folder")
            #expect(subfolderA == subfolderB)
            #expect(subfolderA.files.count() == subfolderB.files.count())
            #expect(subfolderA.files.first == subfolderB.files.first)
        }
    }
    
    @Test
    func creatingFileWithString() {
        performTest {
            let file = try folder.createFile(named: "file", contents: Data("Hello world".utf8))
            #expect(try file.readAsString() == "Hello world")
        }
    }
    
    @Test
    func usingCustomFileManager() {
        class FileManagerMock: FileManager {
            var noFilesExist = false
            
            override func fileExists(atPath path: String, isDirectory: UnsafeMutablePointer<ObjCBool>?) -> Bool {
                if noFilesExist {
                    return false
                }
                
                return super.fileExists(atPath: path, isDirectory: isDirectory)
            }
        }
        
        performTest {
            let fileManager = FileManagerMock()
            let subfolder = try folder.managedBy(fileManager).createSubfolder(named: UUID().uuidString)
            let file = try subfolder.createFile(named: "file")
            try #expect(file.read() == Data())
        
            // Mock that no files exist, which should call file lookups to fail
            fileManager.noFilesExist = true
            try assert(subfolder.file(named: "file"), throwsErrorOfType: LocationError.self)
        }
    }

    @Test
    func folderContainsFile() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "subfolder")
            let fileA = try subfolder.createFile(named: "A")
            #expect(!folder.contains(fileA))

            let fileB = try folder.createFile(named: "B")
            #expect(folder.contains(fileB))
        }
    }

    @Test
    func folderContainsSubfolder() {
        performTest {
            let subfolder = try folder.createSubfolder(named: "subfolder")
            let subfolderA = try subfolder.createSubfolder(named: "A")
            #expect(!folder.contains(subfolderA))

            let subfolderB = try folder.createSubfolder(named: "B")
            #expect(folder.contains(subfolderB))
        }
    }

    @Test
    func errorDescriptions() {
        let missingError = FilesError(
            path: "/some/path",
            reason: LocationErrorReason.missing
        )

        #expect(missingError.description == """
        Files encountered an error at '/some/path'.
        Reason: missing
        """)

        let encodingError = FilesError(
            path: "/some/path",
            reason: WriteErrorReason.stringEncodingFailed("Hello")
        )

        #expect(encodingError.description == """
        Files encountered an error at '/some/path'.
        Reason: stringEncodingFailed(\"Hello\")
        """)
    }
    
    // MARK: - Utilities
    
    private func performTest(closure: () throws -> Void) {
        do {
            try folder.empty()
            try closure()
        } catch {
            Issue.record("Unexpected error thrown: \(error)")
        }
    }
    
    private func assert<T, E: Error>(_ expression: @autoclosure () throws -> T,
                                     throwsErrorOfType expectedError: E.Type) {
        do {
            _ = try expression()
            Issue.record("Expected error to be thrown")
        } catch {
            #expect(error is E)
        }
    }
    
}

#if os(macOS)
extension FilesTests {
    @Test
    func accessingDocumentsFolder() {
        #expect(Folder.documents != nil, "Documents folder should be available.")
    }
}
#endif

#if os(iOS) || os(tvOS) || os(macOS)
extension FilesTests {
    @Test
    func accessingLibraryFolder() {
        #expect(Folder.library != nil, "Library folder should be available.")
    }

    @Test
    func resolvingFolderMatchingSearchPath() {
        performTest {
            // Real file I/O
            _ = try Folder.matching(.cachesDirectory)
            _ = try Folder.matching(.libraryDirectory)

            // Mocked file I/O
            final class FileManagerMock: FileManager {
                var target: Folder?

                override func urls(
                    for directory: FileManager.SearchPathDirectory,
                    in domainMask: FileManager.SearchPathDomainMask
                ) -> [URL] {
                    return target.map { [$0.url] } ?? []
                }
            }

            let target = try folder.createSubfolder(named: "Target")

            let fileManager = FileManagerMock()
            fileManager.target = target

            let resolved = try Folder.matching(.documentDirectory,
                resolvedBy: fileManager
            )

            #expect(resolved == target)
        }
    }
}
#endif
