//
//  FocusTimerState.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// Whether a focus session is limiting how long the ambience plays.
enum FocusTimerState: Equatable {
    /// No limit ("Always on"): only the timer button shows.
    case off
    /// Counts down while the ambience plays and holds still while it's paused.
    case counting(remaining: Int, total: Int)

    var remainingSeconds: Int? {
        if case let .counting(remaining, _) = self { remaining } else { nil }
    }

    /// Share of the session already played, from 0 to 1, for the ring.
    var elapsedFraction: Double {
        guard case let .counting(remaining, total) = self, total > 0 else { return 0 }
        return min(1, max(0, Double(total - remaining) / Double(total)))
    }
}
