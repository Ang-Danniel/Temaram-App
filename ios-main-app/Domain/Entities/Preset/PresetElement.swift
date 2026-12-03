//
//  PresetElement.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// One part of a preset: what it plays on the light, the speaker or the
/// scent diffuser.
struct PresetElement: Identifiable, Hashable {
    enum Kind {
        case light
        case music
        case scent
    }

    let kind: Kind
    /// What's playing for this part, e.g. "Lo-Fi Music".
    let label: String

    var id: Kind { kind }
}
