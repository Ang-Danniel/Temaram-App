//
//  PersonalizationColor.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Colors of the personalization phase, taken from the design's tokens.
enum PersonalizationColor {
    // MARK: Backgrounds

    /// Top of the question pages' gradient, `bg/canvas` #12161A.
    static let backgroundTop = Color(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1A / 255)
    /// Bottom of the question pages' gradient, #22262B.
    static let backgroundBottom = Color(red: 0x22 / 255, green: 0x26 / 255, blue: 0x2B / 255)
    /// Warm tint over the greeting photo, rgba(49, 22, 12, 0.4).
    static let greetingPhotoTint = Color(red: 49 / 255, green: 22 / 255, blue: 12 / 255).opacity(0.4)
    /// Veil over the blurred greeting photo, `bg/canvas` rgba(18, 22, 26, 0.2).
    static let greetingPhotoVeil = Color(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1A / 255).opacity(0.2)
    /// Card label backdrop and the secondary button, rgba(46, 50, 53, 0.5).
    static let translucentSurface = Color(red: 46 / 255, green: 50 / 255, blue: 53 / 255).opacity(0.5)

    // MARK: Text & Controls

    /// Label on the white buttons, #0F1117.
    static let buttonLabel = Color(red: 0x0F / 255, green: 0x11 / 255, blue: 0x17 / 255)
    /// Selected checkbox, `bg/surface/inverse` #F4F4F5.
    static let checkboxSelected = Color(red: 0xF4 / 255, green: 0xF4 / 255, blue: 0xF5 / 255)
    /// Unselected checkbox border, `icon/subtle` #BBBCBE.
    static let checkboxBorder = Color(red: 0xBB / 255, green: 0xBC / 255, blue: 0xBE / 255)
    /// Border around a selected card, `border/default` #4B4E51.
    static let selectedCardBorder = Color(red: 0x4B / 255, green: 0x4E / 255, blue: 0x51 / 255)

    // MARK: Progress

    /// Current step, `colors/lime/base` #2DD4BF.
    static let progressActive = Color(red: 0x2D / 255, green: 0xD4 / 255, blue: 0xBF / 255)
    /// Other steps, `colors/lime/100` #E8F8F6.
    static let progressInactive = Color(red: 0xE8 / 255, green: 0xF8 / 255, blue: 0xF6 / 255)

    // MARK: Title Highlights

    /// "calm", `text/tertiary` #E4D9C8.
    static let sand = Color(red: 0xE4 / 255, green: 0xD9 / 255, blue: 0xC8 / 255)
    /// "unwind", `colors/terracotta/base` #E0744C.
    static let terracotta = Color(red: 0xE0 / 255, green: 0x74 / 255, blue: 0x4C / 255)
}
