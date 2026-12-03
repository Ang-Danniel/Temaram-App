//
//  PresetOrigin.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// Who made a preset.
enum PresetOrigin: Hashable {
    /// Ships with the app as part of Humie's collection. Can't be edited or
    /// deleted.
    case humie
    /// Saved by the user to their library.
    case user
    /// Published to everyone from the server's community list. Can be
    /// played and scheduled, but not edited or deleted.
    case community
}
