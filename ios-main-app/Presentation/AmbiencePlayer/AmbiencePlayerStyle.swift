//
//  AmbiencePlayerStyle.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Colours for the Ambience Player, named after the design tokens in Figma.
enum AmbiencePlayerColor {

    // MARK: - Surfaces & Text

    /// `bg/surface/base`: the wall around the window.
    static let wall = Color(red: 0.07, green: 0.09, blue: 0.10)
    /// `bg/surface/inset`: header, preset pill and the focus timer sheet.
    static let surfaceInset = Color(red: 0.18, green: 0.20, blue: 0.21)
    /// `bg/surface/pressed`: the empty part of the focus timer ring.
    static let surfacePressed = Color(red: 0.29, green: 0.31, blue: 0.32)
    /// Translucent fill behind the timer symbol and the Room Control pill.
    static let glassButton = Color(red: 0.18, green: 0.20, blue: 0.21).opacity(0.5)
    /// `bg/primary/default`: Humie purple.
    static let primary = Color(red: 0.60, green: 0.53, blue: 0.94)
    /// Lavender of the preset elements while the preset plays, and of the
    /// Home Sync toggle. `#8799EF` in the design.
    static let lavender = Color(red: 0.53, green: 0.60, blue: 0.94)
    /// `border/default`: card outlines and the automation hint bubble.
    static let borderDefault = Color(red: 0.29, green: 0.31, blue: 0.32)
    /// The close button on the automation hint. `#F18783` in the design.
    static let hintClose = Color(red: 0.95, green: 0.53, blue: 0.51)

    /// `text/default`
    static let textDefault = Color(red: 0.96, green: 0.96, blue: 0.96)
    /// `text/subtle`
    static let textSubtle = Color(red: 0.73, green: 0.74, blue: 0.75)
    /// `text/secondary`: the focus countdown.
    static let textSecondary = Color(red: 0.91, green: 0.69, blue: 0.62)
    /// `text/disabled`: preset elements in the pill.
    static let textDisabled = Color(red: 0.51, green: 0.52, blue: 0.53)
    /// Dark text on the white play and Apply buttons.
    static let textOnLight = Color(red: 0.06, green: 0.07, blue: 0.09)
    /// Elapsed part of the focus timer ring.
    static let timerRing = Color(red: 0.94, green: 0.50, blue: 0.45)

    // MARK: - Scene

    /// Shown in the window while the scene image loads, or if it fails.
    static let sky = Color(red: 0.95, green: 0.88, blue: 0.72)
    /// Warm light the window throws on the wall.
    static let windowGlow = Color(red: 0.96, green: 0.72, blue: 0.38)
    /// Window bars between the panes.
    static let windowFrame = Color(red: 0.13, green: 0.15, blue: 0.16)
    /// Lit and shaded ends of the desk top.
    static let deskLight = Color(red: 0.89, green: 0.71, blue: 0.38)
    static let deskDark = Color(red: 0.69, green: 0.48, blue: 0.19)
    /// Brushed metal of the alarm clock, light to dark.
    static let clockMetal = [
        Color(red: 0.95, green: 0.95, blue: 0.95),
        Color(red: 0.76, green: 0.76, blue: 0.77),
        Color(red: 0.55, green: 0.56, blue: 0.57)
    ]
    /// Alarm clock display and its digits.
    static let clockScreen = Color(red: 0.07, green: 0.09, blue: 0.10)
    static let clockDigits = Color(red: 0.80, green: 0.80, blue: 0.80)

    // MARK: Home Sync sheet

    /// Background of the Home Sync sheet and its cards: `bg/surface/inset`.
    static let homeSyncSheet = surfaceInset
    /// `bg/surface/inverse`: the ticked checkbox.
    static let homeSyncChecked = Color(red: 0.96, green: 0.96, blue: 0.96)
    /// `icon/subtle`: the outline of an empty checkbox.
    static let homeSyncUnchecked = Color(red: 0.73, green: 0.74, blue: 0.75)
}

/// Text styles for the Ambience Player. Each keeps the design size at the
/// default text size and scales with Dynamic Type.
extension Font {

    // MARK: - Header

    /// Synced room name in the header, e.g. "Super Room".
    static var ambienceHomeName: Font {
        .scaledSystem(size: 13, weight: .semibold, relativeTo: .footnote)
    }

    /// "Room Control" pill and its symbol.
    static var ambienceHomeControl: Font {
        .scaledSystem(size: 13, weight: .medium, relativeTo: .footnote)
    }

    // MARK: - Preset

    /// Preset name under the scene, e.g. "The Jabodetabek".
    static var ambiencePresetTitle: Font {
        .baskerville(size: 20, weight: .semibold, relativeTo: .title3)
    }

    /// Line under the preset name, e.g. "Recommended for Overtime".
    static var ambiencePresetSubtitle: Font {
        .scaledSystem(size: 13, relativeTo: .footnote)
    }

    // MARK: - Controls

    /// Timer symbol inside the focus timer ring.
    static var ambienceTimerIcon: Font {
        .scaledSystem(size: 17, weight: .medium, relativeTo: .body)
    }

    /// Focus countdown, e.g. "00:45:37".
    static var ambienceCountdown: Font {
        .scaledSystem(size: 20, weight: .black, relativeTo: .title3)
    }

    /// Symbol of a preset element in the pill.
    static var ambienceElementIcon: Font {
        .scaledSystem(size: 11, weight: .semibold, relativeTo: .caption2)
    }

    /// Name of a preset element in the pill, e.g. "Lo-Fi Music".
    static var ambienceElementLabel: Font {
        .scaledSystem(size: 13, relativeTo: .footnote)
    }

    /// Play / pause symbol on the white button.
    static var ambiencePlayIcon: Font {
        .scaledSystem(size: 22, weight: .semibold, relativeTo: .title2)
    }

    /// "click here to create automation" over the alarm clock. A fixed size
    /// like the clock's digits: the whole scene scales it.
    static var ambienceAutomationHint: Font {
        .system(size: 11)
    }

    /// Swipe-up chevrons above Humie.
    static var ambienceDockChevron: Font {
        .scaledSystem(size: 12, weight: .bold, relativeTo: .caption)
    }

    // MARK: - Focus Timer Sheet

    /// "Apply" on the focus timer sheet.
    static var ambienceApply: Font {
        .scaledSystem(size: 16, relativeTo: .callout)
    }
}
