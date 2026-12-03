//
//  AmbiencePlayerFormatter.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

enum AmbiencePlayerFormatter {

    /// Focus countdown as hours, minutes and seconds, e.g. "00:45:37".
    static func countdown(_ seconds: Int) -> String {
        let seconds = max(0, seconds)
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    }

    /// The countdown as VoiceOver reads it, e.g. "45 minutes, 37 seconds".
    static func spokenCountdown(_ seconds: Int) -> String {
        Duration.seconds(max(0, seconds))
            .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }

    /// Time on the alarm clock, in 24-hour digits, e.g. "06:00".
    static func clockTime(hour: Int, minute: Int) -> String {
        String(format: "%02d:%02d", hour, minute)
    }

    /// A room's devices in the Home Sync sheet, e.g. "4 Light Devices • 2 Audio Devices".
    static func roomDeviceSummary(lightCount: Int, audioCount: Int) -> AttributedString {
        switch (lightCount, audioCount) {
        case (0, 0):
            AttributedString(localized: "No devices")
        case (_, 0):
            AttributedString(localized: "^[\(lightCount) Light Device](inflect: true)")
        case (0, _):
            AttributedString(localized: "^[\(audioCount) Audio Device](inflect: true)")
        default:
            AttributedString(localized: "^[\(lightCount) Light Device](inflect: true) • ^[\(audioCount) Audio Device](inflect: true)")
        }
    }
}
