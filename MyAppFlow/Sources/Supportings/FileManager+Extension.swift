//
//  FileManager+Extension.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Convenience extensions for common `FileManager` checks.
public extension FileManager {

    /// Determines whether a file or directory exists and is reachable.
    ///
    /// This method wraps `URL.checkResourceIsReachable()` to provide
    /// a safe, boolean-based API without requiring callers to handle errors.
    ///
    /// - Parameter url: URL of the file or directory to check.
    /// - Returns: `true` if the item exists and is reachable;
    ///            `false` if it does not exist or cannot be accessed.
    func isReachableItem(at url: URL) -> Bool {
        do {
            return try url.checkResourceIsReachable()
        } catch {
            return false
        }
    }
}

