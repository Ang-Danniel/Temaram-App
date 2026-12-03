//
//  AmbienceTransitionPace.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// How fast the player ↔ preset library transition plays. Every step is
/// scaled by the same factor, so the phases keep their overlap.
///
/// Stored under `storageKey`, so a settings screen can bind to it with
/// `@AppStorage(AmbienceTransitionPace.storageKey)`.
enum AmbienceTransitionPace: String, CaseIterable, Identifiable {
    case brisk
    case relaxed
    case unhurried
    case slow

    static let storageKey = "ambienceTransitionPace"
    static let standard = AmbienceTransitionPace.unhurried

    var id: Self { self }

    /// Multiplier for every animation's speed; below 1 plays slower.
    var speed: Double {
        switch self {
        case .brisk: 1
        case .relaxed: 0.75
        case .unhurried: 0.55
        case .slow: 0.4
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .brisk: "Brisk"
        case .relaxed: "Relaxed"
        case .unhurried: "Unhurried"
        case .slow: "Slow"
        }
    }
}
