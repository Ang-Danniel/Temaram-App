//
//  ScheduleStyle.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// Colors from the design system used by the schedule screens.
enum ScheduleColor {
    /// The page gradient, top to bottom.
    static let backgroundTop = PresetLibraryColor.backgroundTop
    static let backgroundBottom = PresetLibraryColor.backgroundBottom
    /// `bg/surface/inset`: cards, rows and weekday pills.
    static let surfaceInset = PresetLibraryColor.surfaceInset
    /// `border/default`: card and pill outlines.
    static let border = PresetLibraryColor.borderDefault
    /// `border/subtle`: the line between rows in a card.
    static let separator = PresetLibraryColor.surfaceInset

    static let textDefault = PresetLibraryColor.textDefault
    /// `text/subtle`: row values and the line under a card's time.
    static let textSubtle = Color(red: 0.73, green: 0.74, blue: 0.75)
    static let textDisabled = PresetLibraryColor.textDisabled
    /// `text/primary`: the duration value.
    static let textPrimary = Color(red: 0.73, green: 0.76, blue: 0.95)

    /// Periwinkle: the save button, selected days and the dial's later hours.
    static let accent = Color(red: 0.53, green: 0.60, blue: 0.94)
    /// Peach: the dial's earlier hours.
    static let arcWarm = Color(red: 0.91, green: 0.69, blue: 0.62)
    /// Coral ring on the upcoming schedule's knob.
    static let knobUpcoming = Color(red: 0.88, green: 0.45, blue: 0.30)
    /// The dial's empty track.
    static let dialTrack = PresetLibraryColor.surfaceInset
    /// The lamp light above the dial.
    static let glow = Color(red: 0.97, green: 0.85, blue: 0.53)
    /// A required field left empty when saving, matching `SignInColor.error`.
    static let error = Color(red: 1, green: 0.55, blue: 0.5)
}

extension Font {
    /// "All Schedule".
    static var scheduleTitle: Font {
        .lora(size: 28, weight: .bold, relativeTo: .title)
    }

    /// A card's time, e.g. "18:00 → 22:00".
    static var scheduleCardTime: Font {
        .satoshi(size: 22, weight: .bold, relativeTo: .title2)
    }

    /// A card's ritual name.
    static var scheduleCardName: Font {
        .satoshi(size: 15, relativeTo: .subheadline)
    }

    /// The line under a card's time, e.g. "Sunset in Sumba • Everyday".
    static var scheduleCaption: Font {
        .satoshi(size: 12, relativeTo: .caption)
    }

    /// Row labels in the form, e.g. "Ritual Name".
    static var scheduleRowLabel: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// "Repeat", whose label is lighter than the others in the design.
    static var scheduleRowLabelMedium: Font {
        .satoshi(size: 17, weight: .medium, relativeTo: .body)
    }

    /// Row values and weekday letters.
    static var scheduleRowValue: Font {
        .satoshi(size: 17, relativeTo: .body)
    }

    /// The duration value.
    static var scheduleRowValueEmphasized: Font {
        .satoshi(size: 17, weight: .medium, relativeTo: .body)
    }

    /// The line under a required row that was left empty.
    static var scheduleFieldMessage: Font {
        .satoshi(size: 15, relativeTo: .subheadline)
    }

    /// "All Schedule ›" on Daily Rituals.
    static var scheduleLink: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }
}

/// The dark page gradient behind every schedule screen.
struct ScheduleBackground: View {
    var body: some View {
        LinearGradient(
            colors: [ScheduleColor.backgroundTop, ScheduleColor.backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

extension View {
    /// The schedule card look: inset fill, 1 pt border and 24 pt corners.
    func scheduleCard() -> some View {
        background(ScheduleColor.surfaceInset, in: .rect(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(ScheduleColor.border, lineWidth: 1)
            }
            .clipShape(.rect(cornerRadius: 24))
    }

    /// Dark page chrome shared by the schedule screens: gradient, clear bar,
    /// dark controls.
    func scheduleScreen() -> some View {
        background { ScheduleBackground() }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .environment(\.colorScheme, .dark)
    }
}
