//
//  RoomControlLightPicker.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// What the light sheet has picked: a white temperature or a colour, where the
/// handles sit on their wheels, and the name of the result.
///
/// Shared by Temaram Control and Light Control, which both host the light sheet.
struct RoomControlLightPicker {

    /// How far a picker handle may move from the centre of its wheel, as a
    /// fraction of the wheel's size, so the handle stays inside the disc.
    static let handleReach = 0.43

    var mode: RoomControlLightMode
    /// Name of the picked light, e.g. "Orange", shown next to the light's title.
    private(set) var colorName: String
    let swatches = RoomControlLightSwatch.all

    /// Handle on the white disc, in unit coordinates of the disc.
    private(set) var whiteHandle = UnitPoint(x: 88.0 / 280, y: 57.0 / 280)
    private(set) var whiteColor = RoomControlColor.warmLight
    /// Handle on the colour wheel, in unit coordinates of the wheel.
    private(set) var colorHandle = UnitPoint(x: 249.0 / 280, y: 125.0 / 280)
    private(set) var pickedColor = RoomControlColor.colorLight

    init(mode: RoomControlLightMode = .white, colorName: String) {
        self.mode = mode
        self.colorName = colorName
    }

    /// Colour of the light right now.
    var color: Color {
        mode == .white ? whiteColor : pickedColor
    }

    // MARK: - Actions

    mutating func moveWhiteHandle(to point: UnitPoint) {
        let handle = Self.clampedToWheel(point)
        whiteHandle = handle
        whiteColor = RoomControlLightColorSampler.whiteColor(atHeight: 1 - handle.y)
        colorName = "White"
    }

    mutating func moveColorHandle(to point: UnitPoint) {
        let handle = Self.clampedToWheel(point)
        colorHandle = handle
        pickedColor = RoomControlLightColorSampler.wheelColor(atDegrees: Self.angle(of: handle))
        colorName = "Custom"
    }

    mutating func selectSwatch(_ swatch: RoomControlLightSwatch) {
        let radians = swatch.wheelAngle * .pi / 180
        let distance = 0.39
        colorHandle = UnitPoint(x: 0.5 + distance * cos(radians), y: 0.5 + distance * sin(radians))
        pickedColor = swatch.color
        colorName = swatch.name
    }

    // MARK: - Wheel Geometry

    /// Keeps `point` within `handleReach` of the wheel's centre.
    private static func clampedToWheel(_ point: UnitPoint) -> UnitPoint {
        let dx = point.x - 0.5
        let dy = point.y - 0.5
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance > handleReach else { return point }
        let scale = handleReach / distance
        return UnitPoint(x: 0.5 + dx * scale, y: 0.5 + dy * scale)
    }

    /// Angle of `point` around the wheel's centre, in degrees clockwise from the right edge.
    private static func angle(of point: UnitPoint) -> Double {
        atan2(point.y - 0.5, point.x - 0.5) * 180 / .pi
    }
}
