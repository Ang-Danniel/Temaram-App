//
//  CommunityPresetDTO.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// One item of `GET /preset/community`. Unlike the user's list, it carries
/// the device setup, in the database's own shape: `presetLamp` with
/// `colorR/G/B`, a `presetVials` array and `presetSpeaker`.
struct CommunityPresetDTO: Decodable {
    let id: String
    let name: String
    let imageUrl: String?
    let presetLamp: Lamp?
    let presetVials: [Vial]?
    let presetSpeaker: Speaker?

    struct Lamp: Decodable {
        let powerState: Bool
        let intensity: Int
        let colorR: Int
        let colorG: Int
        let colorB: Int
    }

    struct Vial: Decodable {
        let skuId: String
        let powerState: Bool
        let interval: Int
    }

    struct Speaker: Decodable {
        let powerState: Bool
        let music: String
    }

    func toEntity() -> PresetModel {
        PresetStandInContent.filling(PresetModel(
            id: id,
            title: name,
            imageURL: imageUrl.flatMap(URL.init(string:)),
            control: control,
            origin: .community
        ))
    }

    /// The setup, when all three parts are there. Without it the detail
    /// shows no settings.
    private var control: PresetControl? {
        guard let presetLamp, let vial = presetVials?.first, let presetSpeaker else { return nil }
        return PresetControl(
            lamp: LampPreset(
                powerState: presetLamp.powerState,
                intensity: presetLamp.intensity,
                color: RGBColor(red: presetLamp.colorR, green: presetLamp.colorG, blue: presetLamp.colorB)
            ),
            vial: VialPreset(skuId: vial.skuId, powerState: vial.powerState, interval: vial.interval),
            speaker: SpeakerPreset(powerState: presetSpeaker.powerState, music: presetSpeaker.music)
        )
    }
}
