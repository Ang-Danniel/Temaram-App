//
//  PresetModel+Display.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// Text the screens show for a preset.
extension PresetModel {
    /// The line under the title in the player and the library,
    /// e.g. "Recommended for Overtime". `nil` when the preset has no activity.
    var subtitle: String? {
        activity.map { String(localized: "Recommended for \($0)") }
    }

    /// Everything it plays in one line, e.g. "Warm Light, Lo-Fi Music and
    /// Green Earthy Scent", as on Humie's cards.
    var elementSummary: String {
        elements.map(\.label).formatted(.list(type: .and))
    }
}
