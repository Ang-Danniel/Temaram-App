//
//  FocusDuration.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// How long a focus session runs before the ambience stops.
///
/// Cases are in the order the focus timer wheel lists them.
enum FocusDuration: Int, CaseIterable, Identifiable {
    case alwaysOn = 0
    case twoHours = 7200
    case oneHour = 3600
    case fortyFiveMinutes = 2700
    case thirtyMinutes = 1800
    case fifteenMinutes = 900
    case tenMinutes = 600

    var id: Int { rawValue }

    /// Length of the session, or `nil` when it never ends.
    var seconds: Int? {
        self == .alwaysOn ? nil : rawValue
    }

    var title: String {
        switch self {
        case .alwaysOn: "Always on"
        case .twoHours: "2 hours"
        case .oneHour: "1 hour"
        case .fortyFiveMinutes: "45 min"
        case .thirtyMinutes: "30 min"
        case .fifteenMinutes: "15 min"
        case .tenMinutes: "10 min"
        }
    }
}
