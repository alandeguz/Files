//
//  Utilities.swift
//
//  Copyright (c) 2026 Alan DeGuzman
//  Copyright (c) 2017-2019 John Sundell
//

import Foundation

func existingOrCreate<T> (existing: () throws -> T, create: () throws -> T) throws -> T {
    do {
        return try existing()
    } catch let error as LocationError {
        guard case .missing = error.reason else { throw error }
        return try create()
    }
}

extension FileManager {
    
    func locationExists(at path: String, kind: LocationKind) -> Bool {
        var isFolder: ObjCBool = false

        guard fileExists(atPath: path, isDirectory: &isFolder) else {
            return false
        }

        switch kind {
        case .file:
            return !isFolder.boolValue
        case .folder:
            return isFolder.boolValue
        }
    }
    
}

extension String {
    
    func removingPrefix(_ prefix: String) -> String {
        guard hasPrefix(prefix) else { return self }
        return String(dropFirst(prefix.count))
    }

    func removingSuffix(_ suffix: String) -> String {
        guard hasSuffix(suffix) else { return self }
        return String(dropLast(suffix.count))
    }

    func appendingSuffixIfNeeded(_ suffix: String) -> String {
        guard !hasSuffix(suffix) else { return self }
        return appending(suffix)
    }
    
}
