//
//  RoomControlLightColorSampler.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Reads the colour under a picker handle.
enum RoomControlLightColorSampler {

    /// Colour of the colour wheel at `degrees`, measured clockwise from the right edge.
    /// The wheel is a sweep, so only the angle matters.
    static func wheelColor(atDegrees degrees: Double) -> Color {
        let samples = RoomControlColor.colorWheelSamples
        let step = 360 / Double(samples.count)
        var angle = degrees.truncatingRemainder(dividingBy: 360)
        if angle < 0 { angle += 360 }
        let index = Int(angle / step) % samples.count
        let next = (index + 1) % samples.count
        let fraction = (angle - Double(index) * step) / step
        return samples[index].mix(with: samples[next], by: fraction)
    }

    /// Colour of the white disc at `height`, from 0 at the bottom to 1 at the top.
    static func whiteColor(atHeight height: Double) -> Color {
        let stops = RoomControlColor.whiteTemperatureStops
        let height = min(max(height, 0), 1)
        guard let upperIndex = stops.firstIndex(where: { $0.location >= height }), upperIndex > 0 else {
            return stops[0].color
        }
        let lower = stops[upperIndex - 1]
        let upper = stops[upperIndex]
        let fraction = (height - lower.location) / (upper.location - lower.location)
        return lower.color.mix(with: upper.color, by: fraction)
    }
}
