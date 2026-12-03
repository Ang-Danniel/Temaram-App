//
//  PresetStandInContent.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// Fills in what the server doesn't send for a preset yet, so its presets look
/// like Humie's: a scene, what it's for, notes, and the device lines.
///
/// The scene, the activity and the notes are stand-ins, picked from the preset id
/// so a preset keeps the same ones every time. The device lines are real: they
/// describe the preset's own lamp, speaker and scent values. Drop each stand-in
/// once the server sends it.
enum PresetStandInContent {

    /// Fills the parts of `preset` the server left empty.
    static func filling(_ preset: PresetModel) -> PresetModel {
        var preset = preset
        let theme = theme(for: preset.id)

        if !hasUsableImage(preset.imageURL) {
            preset.imageURL = scene(for: preset.id)
        }
        if preset.activity == nil {
            preset.activity = theme.activity
        }
        if preset.notes == nil {
            preset.notes = theme.notes
        }
        if let control = preset.control {
            if preset.settings.isEmpty {
                preset.settings = settings(for: control)
            }
            if preset.elements.isEmpty {
                preset.elements = elements(for: control)
            }
        } else if preset.elements.isEmpty {
            // The list doesn't send the setup; the detail replaces these.
            preset.elements = theme.elements
        }
        return preset
    }

    // MARK: - Scene

    /// The server sends `example.com` addresses as placeholders. That domain is
    /// reserved for examples, so it never has a real image.
    private static func hasUsableImage(_ url: URL?) -> Bool {
        guard let host = url?.host()?.lowercased() else { return false }
        return host != "example.com" && !host.hasSuffix(".example.com")
    }

    private static func scene(for id: PresetModel.ID) -> URL? {
        let scenes = HumiePresetLocalDataSourceImpl.sceneURLs
        guard !scenes.isEmpty else { return nil }
        return scenes[index(for: id, salt: "scene", count: scenes.count)]
    }

    // MARK: - Theme

    private struct Theme {
        let activity: String
        let notes: String
        let elements: [PresetElement]
    }

    private static let themes: [Theme] = [
        Theme(
            activity: "Unwinding",
            notes: "A soft landing after a long day. Gentle light and a calm scent ease the room down "
                + "so you can let the day go.",
            elements: [
                PresetElement(kind: .light, label: "Warm Light"),
                PresetElement(kind: .music, label: "Calm Music"),
                PresetElement(kind: .scent, label: "Lavender Scent")
            ]
        ),
        Theme(
            activity: "Reading Book",
            notes: "Steady, glare-free light for the page, with quiet sound in the background "
                + "and a scent that keeps the room fresh.",
            elements: [
                PresetElement(kind: .light, label: "Reading Light"),
                PresetElement(kind: .music, label: "Soft Piano"),
                PresetElement(kind: .scent, label: "Sandalwood Scent")
            ]
        ),
        Theme(
            activity: "Deep Focus",
            notes: "Clean light and a low, even sound keep distractions out, while a crisp scent "
                + "helps you stay with one task.",
            elements: [
                PresetElement(kind: .light, label: "Bright Light"),
                PresetElement(kind: .music, label: "Ambient Drone"),
                PresetElement(kind: .scent, label: "Mint Scent")
            ]
        ),
        Theme(
            activity: "Sleep",
            notes: "Dim, warm light and slow sounds help the body wind down, "
                + "with a light scent that fades as you drift off.",
            elements: [
                PresetElement(kind: .light, label: "Dim Light"),
                PresetElement(kind: .music, label: "Rain Sounds"),
                PresetElement(kind: .scent, label: "Chamomile Scent")
            ]
        ),
        Theme(
            activity: "Morning Coffee",
            notes: "A bright, easy start. Fresh light and an upbeat sound wake the room up "
                + "while a citrus scent clears the head.",
            elements: [
                PresetElement(kind: .light, label: "Daylight"),
                PresetElement(kind: .music, label: "Acoustic Morning"),
                PresetElement(kind: .scent, label: "Citrus Scent")
            ]
        )
    ]

    private static func theme(for id: PresetModel.ID) -> Theme {
        themes[index(for: id, salt: "theme", count: themes.count)]
    }

    // MARK: - Device Lines

    private static func settings(for control: PresetControl) -> [PresetDeviceSetting] {
        [lightSetting(control.lamp), musicSetting(control.speaker), scentSetting(control.vial)]
    }

    private static func elements(for control: PresetControl) -> [PresetElement] {
        [
            PresetElement(kind: .light, label: control.lamp.powerState ? "\(colorName(control.lamp.color)) Light" : "Light Off"),
            PresetElement(kind: .music, label: control.speaker.powerState ? musicName(control.speaker.music) : "No Music"),
            PresetElement(kind: .scent, label: control.vial.powerState ? "Scent" : "No Scent")
        ]
    }

    private static func lightSetting(_ lamp: LampPreset) -> PresetDeviceSetting {
        guard lamp.powerState else {
            return PresetDeviceSetting(kind: .light, title: "Light Off", detail: "The lamp stays off")
        }
        let color = lamp.color
        return PresetDeviceSetting(
            kind: .light,
            title: "\(colorName(color)) Light • \(lamp.intensity)% Brightness",
            detail: "Color RGB \(color.red), \(color.green), \(color.blue)"
        )
    }

    private static func musicSetting(_ speaker: SpeakerPreset) -> PresetDeviceSetting {
        guard speaker.powerState else {
            return PresetDeviceSetting(kind: .music, title: "No Music", detail: "The speaker stays off")
        }
        return PresetDeviceSetting(kind: .music, title: musicName(speaker.music), detail: "Plays on the speaker")
    }

    private static func scentSetting(_ vial: VialPreset) -> PresetDeviceSetting {
        guard vial.powerState else {
            return PresetDeviceSetting(kind: .scent, title: "No Scent", detail: "The diffuser stays off")
        }
        return PresetDeviceSetting(
            kind: .scent,
            title: "Scent",
            detail: "A gentle puff, then a \(vial.interval)-minute pause"
        )
    }

    /// "afternoon-lofi" → "Afternoon Lofi".
    private static func musicName(_ music: String) -> String {
        let words = music
            .split(whereSeparator: { $0 == "-" || $0 == "_" || $0 == " " })
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
        return words.isEmpty ? "Music" : words.joined(separator: " ")
    }

    /// A plain name for the lamp color, from its hue and saturation.
    private static func colorName(_ color: RGBColor) -> String {
        let red = Double(color.red) / 255, green = Double(color.green) / 255, blue = Double(color.blue) / 255
        let maxValue = max(red, green, blue), minValue = min(red, green, blue)
        let delta = maxValue - minValue
        guard maxValue > 0.05 else { return "Dark" }
        let saturation = delta / maxValue
        guard saturation > 0.15 else { return "White" }

        var hue: Double
        if maxValue == red {
            hue = 60 * ((green - blue) / delta).truncatingRemainder(dividingBy: 6)
        } else if maxValue == green {
            hue = 60 * ((blue - red) / delta + 2)
        } else {
            hue = 60 * ((red - green) / delta + 4)
        }
        if hue < 0 { hue += 360 }

        switch hue {
        case ..<15, 345...: return "Red"
        case ..<45: return saturation < 0.5 ? "Warm White" : "Amber"
        case ..<70: return "Yellow"
        case ..<170: return "Green"
        case ..<200: return "Teal"
        case ..<255: return "Blue"
        case ..<290: return "Purple"
        default: return "Pink"
        }
    }

    // MARK: - Picking

    /// A stable pick for `id`. `hashValue` changes between launches, so this sums
    /// the characters instead.
    private static func index(for id: PresetModel.ID, salt: String, count: Int) -> Int {
        let sum = (salt + id).unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0x7fff_ffff }
        return sum % count
    }
}
