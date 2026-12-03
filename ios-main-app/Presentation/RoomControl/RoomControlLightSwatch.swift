//
//  RoomControlLightSwatch.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A preset colour above the colour wheel.
struct RoomControlLightSwatch: Identifiable {
    let name: String
    let color: Color
    /// Where the colour sits on the wheel, in degrees clockwise from the right edge.
    let wheelAngle: Double

    var id: String { name }

    /// The swatches in the design, left to right.
    static let all: [RoomControlLightSwatch] = [
        RoomControlLightSwatch(name: "Red", color: RoomControlColor.swatchRed, wheelAngle: 90),
        RoomControlLightSwatch(name: "Orange", color: RoomControlColor.swatchOrange, wheelAngle: 120),
        RoomControlLightSwatch(name: "Yellow", color: RoomControlColor.swatchYellow, wheelAngle: 150),
        RoomControlLightSwatch(name: "Green", color: RoomControlColor.swatchGreen, wheelAngle: 195),
        RoomControlLightSwatch(name: "Sky", color: RoomControlColor.swatchSky, wheelAngle: 290),
        RoomControlLightSwatch(name: "Indigo", color: RoomControlColor.swatchIndigo, wheelAngle: 20),
        RoomControlLightSwatch(name: "Purple", color: RoomControlColor.swatchPurple, wheelAngle: 38)
    ]
}
