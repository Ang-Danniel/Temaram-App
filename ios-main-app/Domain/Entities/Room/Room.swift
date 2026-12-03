//
//  Room.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// A room the user groups their devices into, e.g. "Bedroom".
struct Room: Identifiable, Hashable {
    let id: String
    var name: String

    /// The room made for a user who has none yet.
    static let defaultName = "My First Room"
}
