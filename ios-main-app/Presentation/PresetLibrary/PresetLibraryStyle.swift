//
//  PresetLibraryStyle.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Colours for the preset library, named after the design tokens in Figma.
enum PresetLibraryColor {
    /// `bg/surface/gradient`, top and bottom.
    static let backgroundTop = Color(red: 0.07, green: 0.09, blue: 0.10)
    static let backgroundBottom = Color(red: 0.13, green: 0.15, blue: 0.17)
    /// `bg/surface/inset`: list rows and the edit button.
    static let surfaceInset = Color(red: 0.18, green: 0.20, blue: 0.21)
    /// Translucent fill behind the Favorite button on a scene.
    static let glassButton = Color(red: 0.18, green: 0.20, blue: 0.21).opacity(0.5)
    static let card = Color.white

    /// `text/default`
    static let textDefault = Color(red: 0.96, green: 0.96, blue: 0.96)
    /// `text/inverse`: text on white.
    static let textInverse = Color(red: 0.07, green: 0.09, blue: 0.10)
    /// `text/disabled`
    static let textDisabled = Color(red: 0.51, green: 0.52, blue: 0.53)
    /// Text on the white Play button.
    static let textOnLight = Color(red: 0.06, green: 0.07, blue: 0.09)

    /// `border/secondary`: dashed outline of the preset values.
    static let borderSecondary = Color(red: 0.88, green: 0.45, blue: 0.30)
    /// `border/default`: rings around the device icons.
    static let borderDefault = Color(red: 0.29, green: 0.31, blue: 0.32)
    /// Behind the light bulb icon.
    static let lightIcon = Color(red: 0.89, green: 0.47, blue: 0.11)
    /// Shown while a scene loads, or if it fails.
    static let sky = Color(red: 0.95, green: 0.88, blue: 0.72)

    static let pageDotActive = Color.white
    static let pageDotInactive = Color.white.opacity(0.3)
}

/// How each collection color draws on a folder.
extension PresetCollectionColor {
    var fill: Color {
        switch self {
        case .periwinkle: Color(red: 0.53, green: 0.60, blue: 0.94)
        case .coral: Color(red: 0.88, green: 0.45, blue: 0.30)
        case .slate: Color(red: 0.18, green: 0.20, blue: 0.21)
        case .sage: Color(red: 0.50, green: 0.66, blue: 0.55)
        case .sand: Color(red: 0.89, green: 0.75, blue: 0.48)
        case .rose: Color(red: 0.79, green: 0.44, blue: 0.55)
        }
    }

    /// Text on the folder's tab: dark on the light fills, white otherwise.
    var label: Color {
        switch self {
        case .periwinkle, .sage, .sand: PresetLibraryColor.textInverse
        case .coral, .slate, .rose: .white
        }
    }

    /// The colors offered for a new collection. Slate is left out: it's the
    /// All Saved folder at the front of the stack, and a slate collection
    /// right behind it would blend in.
    static let selectable: [PresetCollectionColor] = allCases.filter { $0 != .slate }

    /// Read out by VoiceOver in the color picker.
    var name: LocalizedStringKey {
        switch self {
        case .periwinkle: "Periwinkle"
        case .coral: "Coral"
        case .slate: "Slate"
        case .sage: "Sage"
        case .sand: "Sand"
        case .rose: "Rose"
        }
    }
}

/// Text styles for the preset library. Each keeps the design size at the
/// default text size and scales with Dynamic Type.
extension Font {
    /// Page titles, e.g. "Recently Used".
    static var presetLibraryTitle: Font {
        .lora(size: 22, weight: .bold, relativeTo: .title2)
    }

    /// Preset name, e.g. "The Jabodetabek".
    static var presetLibraryPresetName: Font {
        .lora(size: 20, weight: .semibold, relativeTo: .title3)
    }

    /// Body text: the line under a name on large cards, notes, the preset count.
    static var presetLibraryBody: Font {
        .satoshi(size: 17, relativeTo: .body)
    }

    /// A device setting, e.g. "Amber Light • 70% Brightness".
    static var presetLibraryBodyEmphasized: Font {
        .satoshi(size: 17, weight: .medium, relativeTo: .body)
    }

    /// Folder tabs and section headings.
    static var presetLibraryHeadline: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// What a device setting does.
    static var presetLibrarySubheadline: Font {
        .satoshi(size: 15, relativeTo: .subheadline)
    }

    /// "Favorite" on a scene.
    static var presetLibraryCallout: Font {
        .satoshi(size: 16, weight: .medium, relativeTo: .callout)
    }

    /// Preset values in the pill and the line under a name in lists.
    static var presetLibraryFootnote: Font {
        .satoshi(size: 13, relativeTo: .footnote)
    }

    /// "Play" on the white button.
    static var presetLibraryPlay: Font {
        .scaledSystem(size: 16, relativeTo: .callout)
    }
}
