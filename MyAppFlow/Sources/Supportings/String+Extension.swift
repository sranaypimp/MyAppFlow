//
//  String+Extension.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Convenience extensions for commonly used `String` utilities.
public extension String {

    // MARK: - Common string constants

    /// Empty string (`""`).
    static let empty: String = ""

    /// Single space character.
    static let space: String = " "

    /// Comma character (`,`).
    static let comma: String = ","

    /// Period character (`.`).
    static let period: String = "."

    /// Colon character (`:`).
    static let colon: String = ":"

    /// Hyphen character (`-`).
    static let hyphen: String = "-"

    /// Newline character.
    static let newline: String = "\n"

    /// Comma followed by a space (`, `).
    static let commaSpace: String = ", "

    /// Default timestamp format used for logging.
    static let timestampFormat: String = "hh:mm:ss.SSSS a MM/dd/yyyy"

    /// Dictionary key used for API logging entries.
    static let apiLogDictionary: String = "MDKLoggingAPICalls"

    // MARK: - String state checks

    /// Indicates whether the string is not empty.
    var isNotEmpty: Bool {
        startIndex != endIndex
    }

    /// Indicates whether the string contains only whitespace or newline characters.
    var isWhitespace: Bool {
        let range =
            rangeOfCharacter(from: .whitespacesAndNewlines.inverted)
        return range == nil || range!.isEmpty
    }

    /// Indicates whether the string contains at least one non-whitespace character.
    var isNotWhitespace: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isNotEmpty
    }

    // MARK: - Search utilities

    /// Determines whether the string contains another string.
    ///
    /// - Parameters:
    ///   - string: Substring to search for.
    ///   - caseSensitive: `true` for case-sensitive search;
    ///                    `false` for case-insensitive search.
    /// - Returns: `true` if the substring is found.
    func contains(_ string: String,
                  caseSensitive: Bool) -> Bool {
        caseSensitive
            ? contains(string)
            : range(of: string, options: .caseInsensitive) != nil
    }

    // MARK: - Path utilities

    /// Returns the last path component of the string.
    ///
    /// - Note:
    ///   - Leading and trailing whitespace is ignored.
    ///   - If no valid path component exists, the trimmed string is returned.
    var lastPathComponent: String {
        let source =
            trimmingCharacters(in: .whitespacesAndNewlines)
        let lastComponent =
            (source as NSString).lastPathComponent

        return lastComponent.isNotEmpty
            ? lastComponent
            : source
    }
}
