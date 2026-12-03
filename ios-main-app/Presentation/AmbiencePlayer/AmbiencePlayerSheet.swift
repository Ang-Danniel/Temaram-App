//
//  AmbiencePlayerSheet.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// The sheet the Ambience Player is showing. Only one can be open at a time.
enum AmbiencePlayerSheet: String, Identifiable {
    /// Rooms the playing preset is synced to, opened from the home name.
    case roomSync
    /// Focus duration picker, opened from the timer button.
    case focusTimer
    /// Humie chat, opened from the dock or by swiping up.
    case humieChat

    var id: String { rawValue }
}
