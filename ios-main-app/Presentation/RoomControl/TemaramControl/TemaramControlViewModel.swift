//
//  TemaramControlViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI
import Observation

/// State of the Temaram Control screen: the Temaram device's light, scent and
/// audio, and the light sheet that picks the light's colour.
@Observable
final class TemaramControlViewModel {

    // MARK: - Scene

    /// Scene shown through the window. Placeholder until presets come from the domain.
    var sceneImageURL: URL? = AmbiencePlayerDummyData.sceneImageURLs.first

    // MARK: - Light

    var isLightOn = true
    var brightness = 0.75
    var isLightSheetPresented = false
    var lightPicker = RoomControlLightPicker(colorName: "Orange")
    let lightDeviceName = "Philips Hue"

    // MARK: - Scent

    var isScentOn = true
    let scentName = "Citrus"
    var scentIntensity: TemaramControlScentIntensity = .low

    // MARK: - Audio

    var isAudioOn = true
    let audioTrackName = "Lo-Fi Music"
    var volume = 0.75

    // MARK: - Derived

    var title: String {
        isLightSheetPresented ? "Light Control" : "Temaram Control"
    }

    /// Colour of the light right now, shown on the brightness slider and the sheet header.
    var lightColor: Color {
        lightPicker.color
    }

    var scenePalette: TemaramControlScenePalette {
        lightPicker.mode == .white ? .warm : .tinted(lightPicker.color)
    }

    /// How strongly the light shows on the scene: off hides it, and dim light glows less.
    var sceneGlow: Double {
        isLightOn ? min(1, 0.25 + brightness) : 0
    }

    // MARK: - Actions

    func openLightSheet() {
        withAnimation(.snappy) {
            isLightSheetPresented = true
        }
    }

    func closeLightSheet() {
        withAnimation(.snappy) {
            isLightSheetPresented = false
        }
    }

    func moveWhiteHandle(to point: UnitPoint) {
        lightPicker.moveWhiteHandle(to: point)
        isLightOn = true
    }

    func moveColorHandle(to point: UnitPoint) {
        lightPicker.moveColorHandle(to: point)
        isLightOn = true
    }

    func selectSwatch(_ swatch: RoomControlLightSwatch) {
        HapticManager.shared.selection()
        withAnimation(.snappy) {
            lightPicker.selectSwatch(swatch)
        }
        isLightOn = true
    }
}
