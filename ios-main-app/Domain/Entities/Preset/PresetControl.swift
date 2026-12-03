//
//  PresetControl.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

// MARK: - Device Configuration

/// What a preset sets on each device: the lamp, the scent vial and the
/// speaker. Only known once the preset's detail has been loaded.
struct PresetControl: Hashable {
    let lamp: LampPreset
    let vial: VialPreset
    let speaker: SpeakerPreset
}

// MARK: - Lamp

struct LampPreset: Hashable {
    let powerState: Bool
    let intensity: Int
    let color: RGBColor
}

struct LampAnimation: Hashable {
    let id: Int
    let intensity: Int
    let color: RGBColor
}

// MARK: - Vial

struct VialPreset: Hashable {
    let skuId: String
    let powerState: Bool
    let interval: Int
}

// MARK: - Speaker

struct SpeakerPreset: Hashable {
    let powerState: Bool
    let music: String
}

// MARK: - RGB Color

struct RGBColor: Hashable {
    let red: Int
    let green: Int
    let blue: Int
}
