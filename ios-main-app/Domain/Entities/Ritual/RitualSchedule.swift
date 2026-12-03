//
//  RitualSchedule.swift
//  ios-main-app
//
//  Created by Danniel on 23/10/26.
//

import Foundation

/// A ritual that starts a preset at a time of day, optionally repeating.
struct RitualSchedule: Identifiable, Hashable {
    var id = UUID()
    var name: String
    /// Only the hour and minute are used.
    var time: Date
    /// Calendar weekday numbers, where 1 is Sunday. Empty means it never repeats.
    var weekdays: Set<Int>
    var presetName: String
    var duration: Duration
    var isEnabled: Bool
}
