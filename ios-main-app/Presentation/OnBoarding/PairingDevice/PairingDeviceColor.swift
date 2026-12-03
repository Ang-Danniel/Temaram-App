//
//  PairingDeviceColor.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Colors of the pairing phase, taken from the design's tokens.
enum PairingDeviceColor {
    // MARK: Backgrounds

    /// Top of the page gradient, `bg/canvas` #12161A.
    static let backgroundTop = Color(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1A / 255)
    /// Bottom of the page gradient, #22262B.
    static let backgroundBottom = Color(red: 0x22 / 255, green: 0x26 / 255, blue: 0x2B / 255)
    /// Inside the device lid on the connecting page, `bg/canvas` #1E242B.
    static let canvas = Color(red: 0x1E / 255, green: 0x24 / 255, blue: 0x2B / 255)
    /// Instruction card and input fields, `bg/surface/inset` #2E3235.
    static let surfaceInset = Color(red: 0x2E / 255, green: 0x32 / 255, blue: 0x35 / 255)
    /// Found-device cards, `bg/surface/pressed` #5F6264.
    static let surfacePressed = Color(red: 0x5F / 255, green: 0x62 / 255, blue: 0x64 / 255)
    /// Secondary button on the start page, rgba(46, 50, 53, 0.5).
    static let translucentSurface = Color(red: 46 / 255, green: 50 / 255, blue: 53 / 255).opacity(0.5)

    // MARK: Text & Lines

    /// Section labels, field captions and placeholders, `text/subtle` #BBBCBE.
    static let textSubtle = Color(red: 0xBB / 255, green: 0xBC / 255, blue: 0xBE / 255)
    /// Speaker on the phone drawing, `icon/subtle` #DFDCD7.
    static let iconSubtle = Color(red: 0xDF / 255, green: 0xDC / 255, blue: 0xD7 / 255)
    /// Dividers and card outlines, `border/default` #4B4E51.
    static let border = Color(red: 0x4B / 255, green: 0x4E / 255, blue: 0x51 / 255)
    /// Underline of the focused field, `icon/primary` #b9c3f2.
    static let focusIndicator = Color(red: 0xB9 / 255, green: 0xC3 / 255, blue: 0xF2 / 255)
    /// Unselected radio outline, #E0DDD7.
    static let radioBorder = Color(red: 0xE0 / 255, green: 0xDD / 255, blue: 0xD7 / 255)
    /// Label on the white buttons, #0F1117.
    static let buttonLabel = Color(red: 0x0F / 255, green: 0x11 / 255, blue: 0x17 / 255)

    // MARK: Accents

    /// Current step and the selected radio, `colors/lime/base` #2DD4BF.
    static let progressActive = Color(red: 0x2D / 255, green: 0xD4 / 255, blue: 0xBF / 255)
    /// Other steps, `colors/lime/100` #E8F8F6.
    static let progressInactive = Color(red: 0xE8 / 255, green: 0xF8 / 255, blue: 0xF6 / 255)
    /// Fill of the connecting progress bar, #BCD1E7.
    static let connectionProgress = Color(red: 0xBC / 255, green: 0xD1 / 255, blue: 0xE7 / 255)
    /// Highlighted phrase on the start page, `colors/purple/base` #9987EF.
    static let lavender = Color(red: 0x99 / 255, green: 0x87 / 255, blue: 0xEF / 255)
}
