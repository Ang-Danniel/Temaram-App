//
//  ScheduleFormatter.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import Foundation
import SwiftUI

/// Utility namespace for time formatting, duration formatting, date calculations, and weekday set conversions.
enum ScheduleFormatter {
    
    // MARK: - Time Formatting
    
    /// Converts a `Date` object into a localized time string with hour and minute components (e.g., "14:30").
    ///
    /// ## Usage:
    /// ```swift
    /// let timeString = ScheduleFormatter.time(Date())
    /// ```
    ///
    /// - Parameter date: The `Date` object to format.
    /// - Returns: A string representation of the hour and minute.
    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute())
    }
    
    // MARK: - Duration Swift Native Helpers

    /// Converts a `Duration` instance to seconds as a `TimeInterval`.
    ///
    /// ## Usage:
    /// ```swift
    /// let seconds = ScheduleFormatter.seconds(from: duration)
    /// ```
    ///
    /// - Parameter duration: The Swift `Duration` value.
    /// - Returns: The total seconds represented as a `TimeInterval`.
    static func seconds(from duration: Duration) -> TimeInterval {
        TimeInterval(duration.components.seconds)
    }

    /// Converts a `TimeInterval` (seconds) into a Swift `Duration` instance.
    ///
    /// ## Usage:
    /// ```swift
    /// let duration = ScheduleFormatter.duration(from: 3600)
    /// ```
    ///
    /// - Parameter seconds: The total seconds as a `TimeInterval`.
    /// - Returns: A Swift `Duration` instance.
    static func duration(from seconds: TimeInterval) -> Duration {
        .seconds(seconds)
    }
    
    // MARK: - Duration Formatting
    
    /// Converts a native Swift `Duration` type into a formatted string containing hours, minutes, and seconds.
    ///
    /// ## Usage:
    /// ```swift
    /// let durationText = ScheduleFormatter.duration(.seconds(3600)) // "1 hr"
    /// ```
    ///
    /// - Parameter duration: The Swift `Duration` value to format.
    /// - Returns: A formatted string containing hours, minutes, and seconds.
    static func duration(_ duration: Duration) -> String {
        duration.formatted(.units(allowed: [.hours, .minutes, .seconds]))
    }
    
    /// Converts a native Swift `Duration` type into a shortened string format (hours and minutes only).
    ///
    /// ## Usage:
    /// ```swift
    /// let text = ScheduleFormatter.shortDuration(.seconds(5400)) // "1 hr 30 min"
    /// ```
    ///
    /// - Parameter duration: The Swift `Duration` value to format.
    /// - Returns: A formatted string containing hours and minutes.
    static func shortDuration(_ duration: Duration) -> String {
        duration.formatted(.units(allowed: [.hours, .minutes]))
    }
    
    /// Primary formatter that converts a `TimeInterval` (in seconds) into a compact string representation (e.g., "1h 30m" or "45m").
    ///
    /// Handles cross-day wrap-around calculations automatically.
    ///
    /// ## Usage:
    /// ```swift
    /// let text = ScheduleFormatter.durationText(from: 5400) // "1h 30m"
    /// ```
    ///
    /// - Parameter seconds: The duration value in seconds (`TimeInterval`).
    /// - Returns: A compact formatted string (e.g., "1h 30m", "2h", or "45m").
    static func durationText(from seconds: TimeInterval) -> String {
        let actualDiff = seconds < 0 ? seconds + 86400 : seconds
        let hours = Int(actualDiff) / 3600
        let minutes = (Int(actualDiff) % 3600) / 60
        
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Convenience overload that calculates and formats duration text between two `Date` instances.
    ///
    /// Reuses `calculateDuration(from:to:)` and `durationText(from:)` to avoid logic duplication.
    ///
    /// ## Usage:
    /// ```swift
    /// let label = ScheduleFormatter.durationText(from: startDate, to: finishDate)
    /// ```
    ///
    /// - Parameters:
    ///   - start: The starting `Date`.
    ///   - finish: The ending `Date`.
    /// - Returns: A compact formatted duration string in hours and minutes (e.g., "7h 30m").
    static func durationText(from start: Date, to finish: Date) -> String {
        let seconds = calculateDuration(from: start, to: finish)
        return durationText(from: seconds)
    }
    
    // MARK: - Date Calculation Helpers (for Dumb Views & Pickers)
    
    /// Calculates the duration difference in seconds (`TimeInterval`) between two date objects.
    ///
    /// Handles cross-day wrap-around when `finish` is past midnight.
    ///
    /// ## Usage:
    /// ```swift
    /// let seconds = ScheduleFormatter.calculateDuration(from: detail.startTime, to: detail.finishTime)
    /// ```
    ///
    /// - Parameters:
    ///   - start: The starting date (`Date`).
    ///   - finish: The ending date (`Date`).
    /// - Returns: The duration difference in seconds (`TimeInterval`).
    static func calculateDuration(from start: Date, to finish: Date) -> TimeInterval {
        let diff = finish.timeIntervalSince(start)
        return diff < 0 ? diff + 86400 : diff
    }
    
    /// Calculates a new `finishTime` based on a starting date and a duration offset in seconds.
    ///
    /// ## Usage:
    /// ```swift
    /// detail.finishTime = ScheduleFormatter.calculateFinishTime(from: detail.startTime, duration: 3600)
    /// ```
    ///
    /// - Parameters:
    ///   - start: The starting date (`Date`).
    ///   - duration: The duration offset to add, in seconds (`TimeInterval`).
    /// - Returns: A new `Date` object resulting from adding the duration to the start date.
    static func calculateFinishTime(from start: Date, duration: TimeInterval) -> Date {
        start.addingTimeInterval(duration)
    }
    
    // MARK: - Domain Helpers
    
    /// Retrieves a human-readable summary string for a schedule's repetition pattern.
    ///
    /// ## Usage:
    /// ```swift
    /// let summary = ScheduleFormatter.repeatSummary(for: detail.repeatPattern)
    /// ```
    ///
    /// - Parameter repeatPattern: The raw repeat pattern string.
    /// - Returns: A formatted string summarizing the repetition schedule.
    static func repeatSummary(for repeatPattern: String) -> String {
        repeatPattern.isEmpty ? "Never" : repeatPattern
    }
    
    // MARK: - Weekday Conversion Helpers

    /// Converts a set of weekday integers (1 = Sun, 2 = Mon, ..., 7 = Sat) into a formatted repeat pattern string.
    ///
    /// ## Usage:
    /// ```swift
    /// let pattern = ScheduleFormatter.repeatPattern(from: [1, 2, 3, 4, 5, 6, 7]) // "SunMonTueWedThuFriSat"
    /// ```
    ///
    /// - Parameter days: A `Set<Int>` containing weekday indexes (1 for Sunday through 7 for Saturday).
    /// - Returns: A string representation of the pattern (e.g., "SunMonTueWedThuFriSat", "MonWedFri", or "Never").
    static func repeatPattern(from days: Set<Int>) -> String {
        if days.isEmpty { return "Never" }
        
        if days == [1, 2, 3, 4, 5, 6, 7] { return "Everyday" }
        if days == [2, 3, 4, 5, 6] { return "Weekdays" }
        if days == [1, 7] { return "Weekends" }
        
        let dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let sortedDays = days.sorted().compactMap { day -> String? in
            guard day >= 1 && day <= 7 else { return nil }
            return dayNames[day - 1]
        }
        
        // Digabung tanpa koma sesuai kebutuhan Endpoint
        return sortedDays.joined(separator: "")
    }

    /// Converts a repeat pattern string back into a set of weekday integers.
    ///
    /// ## Usage:
    /// ```swift
    /// let days = ScheduleFormatter.weekdays(from: "Weekdays") // [2, 3, 4, 5, 6]
    /// ```
    ///
    /// - Parameter pattern: The repeat pattern string (e.g., "Everyday", "Weekdays", "Mon, Fri").
    /// - Returns: A `Set<Int>` representing weekday indexes (1 = Sun, ..., 7 = Sat).
    static func weekdays(from pattern: String) -> Set<Int> {
        // The server keeps whatever text it's sent, so accept any case and
        // separator: "MonWedFri", "MON,WED,FRI" and "mon wed fri" all match.
        let letters = pattern.lowercased().filter(\.isLetter)
        switch letters {
        case "everyday", "daily": return [1, 2, 3, 4, 5, 6, 7]
        case "weekdays": return [2, 3, 4, 5, 6]
        case "weekends": return [1, 7]
        case "never", "": return []
        default:
            let dayNames = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
            var result = Set<Int>()

            for (index, name) in dayNames.enumerated() where letters.contains(name) {
                result.insert(index + 1)
            }

            return result
        }
    }
    
    /// Converts a raw repeat pattern string into a human-readable UI display string.
    ///
    /// This function transforms concatenated endpoint data into natural English phrasing,
    /// utilizing the Oxford comma for lists of three or more days.
    ///
    /// ## Examples:
    /// - "MonTueWed" -> "Mon, Tue, and Wed"
    /// - "MonWed" -> "Mon and Wed"
    /// - "Mon" -> "Every Mon"
    ///
    /// - Parameter pattern: The raw repeat pattern string from the endpoint (e.g., "SunMonTue").
    /// - Returns: A formatted, human-readable string for UI presentation.
    static func displayRepeatSummary(weekdays: String) -> String {
        let days = ScheduleFormatter.weekdays(from: weekdays)

        // Named sets read as their alias, whichever way the server spelled them.
        switch days {
        case [1, 2, 3, 4, 5, 6, 7]: return "Everyday"
        case [2, 3, 4, 5, 6]: return "Weekdays"
        case [1, 7]: return "Weekends"
        default: break
        }
        
        let dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let selectedNames = days.sorted().compactMap { day -> String? in
            guard day >= 1 && day <= 7 else { return nil }
            return dayNames[day - 1]
        }
        
        switch selectedNames.count {
        case 0:
            return "Once"
        case 1:
            // Single day selection
            return "Every \(selectedNames[0])"
        case 2:
            // Two days: separated by 'and' without a comma
            return "\(selectedNames[0]) and \(selectedNames[1])"
        default:
            // Three or more days: separated by commas with an Oxford comma at the end
            let allButLast = selectedNames.dropLast().joined(separator: ", ")
            let last = selectedNames.last ?? ""
            return "\(allButLast), and \(last)"
        }
    }
}
