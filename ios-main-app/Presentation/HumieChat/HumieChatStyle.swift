//
//  HumieChatStyle.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// Colours for the Humie chat, named after the design tokens in Figma.
enum HumieChatColor {
    /// `bg/surface/base`: the sheet behind everything.
    static let surfaceBase = Color(red: 0.071, green: 0.086, blue: 0.102)
    /// `bg/surface/inset`: token pill, chips, the user's bubble and the input panel.
    static let surfaceInset = Color(red: 0.180, green: 0.196, blue: 0.208)
    /// `bg/primary/default`: Humie's reply bubble and the Send button.
    static let primary = Color(red: 0.529, green: 0.600, blue: 0.937)
    /// Translucent fill behind the heart on a preset card.
    static let glassButton = surfaceInset.opacity(0.5)
    /// White pill buttons: Speak and Try.
    static let lightButton = Color.white

    /// `text/default`
    static let textDefault = Color(red: 0.957, green: 0.957, blue: 0.961)
    /// `text/inverse`: text on the primary colour.
    static let textInverse = surfaceBase
    /// `text/disabled`: the input's placeholder.
    static let textDisabled = Color(red: 0.514, green: 0.522, blue: 0.529)
    /// `text/primary`: the input's cursor.
    static let textPrimary = Color(red: 0.725, green: 0.765, blue: 0.949)
    /// Text and symbols on the white pill buttons.
    static let textOnLight = Color(red: 0.059, green: 0.067, blue: 0.090)

    /// `border/default`: dashed outline of the Generate card.
    static let borderDefault = Color(red: 0.294, green: 0.306, blue: 0.318)
    /// Card while it's being generated, outlined in the primary colour.
    static let placeholderBorder = primary.opacity(0.6)

    /// Voice input problems, e.g. the microphone is blocked.
    static let warning = Color(red: 1.00, green: 0.55, blue: 0.55)
    /// The Stop button while listening.
    static let stop = Color(red: 0.90, green: 0.30, blue: 0.32)
}

/// Text styles for the Humie chat. Each keeps the design size at the default
/// text size and scales with Dynamic Type.
extension Font {

    // MARK: - Header & Empty State

    /// "Available Token: 20" pill.
    static var humieTokenLabel: Font {
        .satoshi(size: 12, weight: .medium, relativeTo: .caption)
    }

    /// "How would you like to rest tonight?" question.
    static var humieEmptyTitle: Font {
        .lora(size: 22, relativeTo: .title2)
    }

    /// Emoji and text on a suggestion chip.
    static var humieChip: Font {
        .scaledSystem(size: 13, relativeTo: .footnote)
    }

    /// Paintbrush the mascot waves.
    static var humieMascotBrush: Font {
        .scaledSystem(size: 17, relativeTo: .body)
    }

    // MARK: - Messages

    /// The user's prompt and Humie's reply.
    static var humieMessage: Font {
        .satoshi(size: 17, relativeTo: .body)
    }

    // MARK: - Preset Cards

    /// Preset name at the bottom of a card.
    static var humieCardTitle: Font {
        .lora(size: 20, weight: .semibold, relativeTo: .title3)
    }

    /// What the preset plays, under its name.
    static var humieCardSubtitle: Font {
        .satoshi(size: 13, relativeTo: .footnote)
    }

    /// Heart symbol on a card.
    static var humieFavoriteIcon: Font {
        .scaledSystem(size: 16, weight: .medium, relativeTo: .callout)
    }

    /// "Generate more…" and "Generating…".
    static var humieGenerateLabel: Font {
        .satoshi(size: 17, relativeTo: .body)
    }

    // MARK: - Pill Buttons & Input

    /// "Try", "Speak", "Send" and "Stop".
    static var humiePillLabel: Font {
        .satoshi(size: 13, weight: .medium, relativeTo: .footnote)
    }

    /// Symbol next to a pill label.
    static var humiePillIcon: Font {
        .scaledSystem(size: 12, weight: .semibold, relativeTo: .caption)
    }

    /// Text typed into the input panel.
    static var humieInput: Font {
        .lora(size: 17, relativeTo: .body)
    }

    /// Hint above the buttons, e.g. when the microphone is blocked.
    static var humieVoiceMessage: Font {
        .satoshi(size: 13, relativeTo: .footnote)
    }
}
