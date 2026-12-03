//
//  PresetControlDTO.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

struct PresetControlDTO: Codable {
    let lamp: LampPresetDTO
    let vial: VialPresetDTO
    let speaker: SpeakerPresetDTO

    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> PresetControl {
        return PresetControl(
            lamp: lamp.toEntity(),
            vial: vial.toEntity(),
            speaker: speaker.toEntity()
        )
    }
}

extension PresetControlDTO {
    /// Maps a Domain Entity into the request DTO.
    init(control: PresetControl) {
        self.init(
            lamp: LampPresetDTO(
                powerState: control.lamp.powerState,
                intensity: control.lamp.intensity,
                color: RGBColorDTO(
                    red: control.lamp.color.red,
                    green: control.lamp.color.green,
                    blue: control.lamp.color.blue
                ),
                // Animations are not modelled in the domain yet, so they are sent off.
                isAnimActive: false,
                animations: []
            ),
            vial: VialPresetDTO(
                skuId: control.vial.skuId,
                powerState: control.vial.powerState,
                interval: control.vial.interval
            ),
            speaker: SpeakerPresetDTO(
                powerState: control.speaker.powerState,
                music: control.speaker.music
            )
        )
    }
}

// MARK: - Lamp

struct LampPresetDTO: Codable {
    let powerState: Bool
    let intensity: Int
    let color: RGBColorDTO
    let isAnimActive: Bool
    let animations: [LampAnimationDTO]

    /// Maps the DTO into a clean Domain Entity.
    ///
    /// `isAnimActive` and `animations` are not mapped: `LampPreset` has no properties for them yet.
    func toEntity() -> LampPreset {
        return LampPreset(
            powerState: powerState,
            intensity: intensity,
            color: color.toEntity()
        )
    }
}

struct LampAnimationDTO: Codable {
    let id: Int
    let intensity: Int
    let color: RGBColorDTO

    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> LampAnimation {
        return LampAnimation(
            id: id,
            intensity: intensity,
            color: color.toEntity()
        )
    }
}

// MARK: - Vial

struct VialPresetDTO: Codable {
    let skuId: String
    let powerState: Bool
    let interval: Int

    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> VialPreset {
        return VialPreset(
            skuId: skuId,
            powerState: powerState,
            interval: interval
        )
    }
}

// MARK: - Speaker

struct SpeakerPresetDTO: Codable {
    let powerState: Bool
    let music: String

    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> SpeakerPreset {
        return SpeakerPreset(
            powerState: powerState,
            music: music
        )
    }
}

// MARK: - RGB color

// A color as the backend sends it: a bare JSON array of three integers, `[red, green, blue]`.
//
// In Swift you work with named properties (`red`, `green`, `blue`).
// `Codable` converts to and from the array for you, so you never touch `[Int]` directly.
//
// ## Decoding
//
// ```swift
// let json = #"{"color": [255, 180, 120]}"#.data(using: .utf8)!
//
// struct Wrapper: Decodable { let color: RGBColorDTO }
// let wrapper = try JSONDecoder().decode(Wrapper.self, from: json)
//
// wrapper.color.red    // 255
// wrapper.color.green  // 180
// wrapper.color.blue   // 120
// ```
//
// Decoding throws `DecodingError.dataCorrupted` if the array does not have exactly
// 3 items (for example `[255, 180]` or `[255, 180, 120, 1]`).
//
// ## Encoding
//
// ```swift
// let color = RGBColorDTO(red: 255, green: 100, blue: 150)
// let data = try JSONEncoder().encode(color)
// // data is the JSON array: [255,100,150]
// ```

struct RGBColorDTO: Codable, Equatable, Sendable {
    let red: Int
    let green: Int
    let blue: Int

    init(red: Int, green: Int, blue: Int) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.singleValueContainer().decode([Int].self)
        guard values.count == 3 else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Expected 3 color components [r, g, b], got \(values.count)."
                )
            )
        }
        self.init(red: values[0], green: values[1], blue: values[2])
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode([red, green, blue])
    }

    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> RGBColor {
        return RGBColor(red: red, green: green, blue: blue)
    }
}
