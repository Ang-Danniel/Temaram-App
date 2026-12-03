//
//  RoomControlColor.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Colours for Room Control, named after the design tokens in Figma.
enum RoomControlColor {

    // MARK: - Surfaces

    /// `bg/canvas` #12161A: the wall around the window.
    static let wall = Color(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1A / 255)
    /// `bg/surface/inset` #2E3235: device cards, the light sheet and the selected scent level.
    static let surfaceInset = Color(red: 0x2E / 255, green: 0x32 / 255, blue: 0x35 / 255)
    /// `bg/surface/pressed` #4B4E51: the scent level track.
    static let surfacePressed = Color(red: 0x4B / 255, green: 0x4E / 255, blue: 0x51 / 255)
    /// `bg/primary/default` #8799EF: the on state of the switches.
    static let primary = Color(red: 0x87 / 255, green: 0x99 / 255, blue: 0xEF / 255)
    /// `bg/secondary/default` #E0744C: the icon circle of a device that is on.
    static let secondary = Color(red: 0xE0 / 255, green: 0x74 / 255, blue: 0x4C / 255)
    /// `bg/surface/gradien`: the screen behind the device list and the light sheet, #12161A to #22262B.
    static let canvasGradient = LinearGradient(
        colors: [wall, Color(red: 0x22 / 255, green: 0x26 / 255, blue: 0x2B / 255)],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Borders

    /// `border/default` #4B4E51: device tiles and the dashed "New Device" tile.
    static let borderDefault = Color(red: 0x4B / 255, green: 0x4E / 255, blue: 0x51 / 255)
    /// `border/strong` #67696C: the icon circle of a device that is off or disconnected.
    static let borderStrong = Color(red: 0x67 / 255, green: 0x69 / 255, blue: 0x6C / 255)

    // MARK: - Text & Icons

    /// `text/default` #F4F4F5: the device name on the light sheet.
    static let textDefault = Color(red: 0xF4 / 255, green: 0xF4 / 255, blue: 0xF5 / 255)
    /// `text/subtle` #BBBCBE: the chosen colour, scent and track next to a card title.
    static let textSubtle = Color(red: 0xBB / 255, green: 0xBC / 255, blue: 0xBE / 255)
    /// `text/disabled` #838587: name and status of a device that is off or disconnected.
    static let textDisabled = Color(red: 0x83 / 255, green: 0x85 / 255, blue: 0x87 / 255)
    /// Dark label on the filled part of a slider, #323232.
    static let sliderLabel = Color(red: 0x32 / 255, green: 0x32 / 255, blue: 0x32 / 255)
    /// `icon/disabled` #838587: the empty part of a slider.
    static let sliderTrack = Color(red: 0x83 / 255, green: 0x85 / 255, blue: 0x87 / 255)
    /// `icon/primary` #B9C3F2: the filled part of the volume slider.
    static let volumeFill = Color(red: 0xB9 / 255, green: 0xC3 / 255, blue: 0xF2 / 255)
    /// `colors/gold/base` #FBBF24: the lamp on the white picker handle and its outline.
    static let gold = Color(red: 0xFB / 255, green: 0xBF / 255, blue: 0x24 / 255)
    /// Fill of the white picker handle, #FBF5E4.
    static let whiteHandle = Color(red: 0xFB / 255, green: 0xF5 / 255, blue: 0xE4 / 255)

    // MARK: - Light

    /// Warm light shown before the user picks anything, #F8C75F: brightness fill and device header.
    static let warmLight = Color(red: 0xF8 / 255, green: 0xC7 / 255, blue: 0x5F / 255)
    /// Colour light shown before the user picks one, #5E61EB.
    static let colorLight = Color(red: 0x5E / 255, green: 0x61 / 255, blue: 0xEB / 255)

    /// Colour swatches above the colour wheel, left to right.
    static let swatchRed = Color(red: 0xFF / 255, green: 0x66 / 255, blue: 0x66 / 255)
    static let swatchOrange = Color(red: 0xFF / 255, green: 0x9E / 255, blue: 0x66 / 255)
    static let swatchYellow = Color(red: 0xFF / 255, green: 0xE6 / 255, blue: 0x66 / 255)
    static let swatchGreen = Color(red: 0x6B / 255, green: 0xFF / 255, blue: 0x66 / 255)
    static let swatchSky = Color(red: 0x66 / 255, green: 0xCF / 255, blue: 0xFF / 255)
    static let swatchIndigo = Color(red: 0x6B / 255, green: 0x66 / 255, blue: 0xFF / 255)
    static let swatchPurple = Color(red: 0xA6 / 255, green: 0x66 / 255, blue: 0xFF / 255)

    /// Stops of the white picker disc, bottom (0) to top (1).
    static let whiteTemperatureStops: [Gradient.Stop] = [
        .init(color: .white, location: 0),
        .init(color: Color(red: 0xFB / 255, green: 0xF3 / 255, blue: 0xE5 / 255), location: 0.5),
        .init(color: Color(red: 0xF5 / 255, green: 0xCC / 255, blue: 0x84 / 255), location: 0.75),
        .init(color: gold, location: 1)
    ]

    /// Colours of the colour wheel image, read every 30° clockwise from the right edge.
    /// Used to turn a handle position into the colour under it.
    static let colorWheelSamples: [Color] = [
        Color(red: 0x79 / 255, green: 0x82 / 255, blue: 0xED / 255),
        Color(red: 0xA4 / 255, green: 0xA5 / 255, blue: 0xEC / 255),
        Color(red: 0xCC / 255, green: 0x7B / 255, blue: 0x9E / 255),
        Color(red: 0xF1 / 255, green: 0x50 / 255, blue: 0x40 / 255),
        Color(red: 0xF4 / 255, green: 0x8E / 255, blue: 0x47 / 255),
        Color(red: 0xF6 / 255, green: 0xC7 / 255, blue: 0x4C / 255),
        Color(red: 0xA3 / 255, green: 0xCC / 255, blue: 0x68 / 255),
        Color(red: 0x36 / 255, green: 0xCF / 255, blue: 0x84 / 255),
        Color(red: 0x44 / 255, green: 0xD4 / 255, blue: 0xA9 / 255),
        Color(red: 0x4F / 255, green: 0xD9 / 255, blue: 0xCC / 255),
        Color(red: 0x4F / 255, green: 0x9D / 255, blue: 0xDC / 255),
        Color(red: 0x4D / 255, green: 0x5E / 255, blue: 0xEA / 255)
    ]

    // MARK: - Scene

    /// Sky behind the window, #F3E0B7.
    static let sky = Color(red: 0xF3 / 255, green: 0xE0 / 255, blue: 0xB7 / 255)
    /// Lit top edge of the window sill, #FFF4C8.
    static let sillHighlight = Color(red: 0xFF / 255, green: 0xF4 / 255, blue: 0xC8 / 255)
    /// Warm glow on the wall, centre to edge.
    static let warmWallGlow = [
        Color(red: 0xF8 / 255, green: 0xC7 / 255, blue: 0x5F / 255),
        Color(red: 0xD7 / 255, green: 0xAA / 255, blue: 0x51 / 255),
        Color(red: 0xC7 / 255, green: 0x9C / 255, blue: 0x4A / 255),
        Color(red: 0xB6 / 255, green: 0x8D / 255, blue: 0x43 / 255)
    ]
    /// Warm light falling from the top of the screen, #F7D888.
    static let warmBeam = Color(red: 0xF7 / 255, green: 0xD8 / 255, blue: 0x88 / 255)
    /// Shaded front edge of the window sill in warm light, #A06D1A.
    static let warmSillShade = Color(red: 0xA0 / 255, green: 0x6D / 255, blue: 0x1A / 255)
}
