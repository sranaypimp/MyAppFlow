//
//  Date+StringExtension.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Convenience extensions for working with `Date` values.
public extension Date {

    /// Number of seconds in one minute.
    static let secondsPerMinute: TimeInterval = 60.0

    /// Number of minutes in one hour.
    static let minutesPerHour: TimeInterval = 60.0

    /// Number of seconds in one hour.
    static let secondsPerHour: TimeInterval =
        minutesPerHour * secondsPerMinute

    /// Number of hours in one day.
    static let hoursPerDay: TimeInterval = 24.0

    /// Number of minutes in one day.
    static let minutesPerDay: TimeInterval =
        hoursPerDay * minutesPerHour

    /// Number of seconds in one day.
    static let secondsPerDay: TimeInterval =
        minutesPerDay * secondsPerMinute

    /// Converts the date into a formatted string.
    ///
    /// - Parameters:
    ///   - format: Date format string (e.g. `"MM/dd/yyyy"`, `"HH:mm"`).
    ///   - locale: Locale used for formatting (default: `.current`).
    ///   - timezone: Time zone used for formatting (default: `.current`).
    /// - Returns: A string representation of the date using the provided format.
    func string(withFormat format: String,
                locale: Locale = .current,
                timezone: TimeZone = .current) -> String {

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        dateFormatter.locale = locale
        dateFormatter.timeZone = timezone
        return dateFormatter.string(from: self)
    }
}

