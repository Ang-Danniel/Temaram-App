//
//  LightControlViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI
import Observation

/// State of the Light Control sheet: picking the colour of one light device.
@Observable
final class LightControlViewModel {

    let deviceName: String
    var lightPicker = RoomControlLightPicker(colorName: "White")

    init(device: RoomControlDevice) {
        deviceName = device.name
    }

    // MARK: - Actions

    func moveWhiteHandle(to point: UnitPoint) {
        lightPicker.moveWhiteHandle(to: point)
    }

    func moveColorHandle(to point: UnitPoint) {
        lightPicker.moveColorHandle(to: point)
    }

    func selectSwatch(_ swatch: RoomControlLightSwatch) {
        HapticManager.shared.selection()
        withAnimation(.snappy) {
            lightPicker.selectSwatch(swatch)
        }
    }
}
