//
//  FileManager+Extension.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Convenience extension for retrieving directory contents in a predictable order.
extension FileManager {

    /// Returns the contents of a directory filtered by file extension and
    /// sorted by file creation date (newest first).
    ///
    /// - Parameters:
    ///   - url: Directory URL whose contents should be listed.
    ///   - extension: File extension to filter by (without the dot).
    /// - Returns: An array of file URLs sorted by creation date (descending).
    /// - Throws: An error if the directory contents or file attributes
    ///           cannot be accessed.
    ///
    /// Notes:
    /// - Files without a readable creation date are treated as very old.
    /// - Sorting uses file creation date, not modification date.
    func contentsOfDirectorySorted(at url: URL,
                                   forExtension extension: String) throws -> [URL] {
        return try contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == `extension` }
            .sorted {
                let leftCreationDate =
                    try? attributesOfItem(atPath: $0.path)[.creationDate] as? Date
                let rightCreationDate =
                    try? attributesOfItem(atPath: $1.path)[.creationDate] as? Date

                return leftCreationDate ?? .distantPast
                    >= rightCreationDate ?? .distantPast
            }
    }
}
