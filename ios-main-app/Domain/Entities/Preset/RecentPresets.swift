//
//  RecentPresets.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// Rules for the recently used presets list.
enum RecentPresets {
    /// How many presets the list keeps, newest first. Each one is a card in
    /// the library's carousel, and every card plays its scene's animation.
    static let limit = 3
}
