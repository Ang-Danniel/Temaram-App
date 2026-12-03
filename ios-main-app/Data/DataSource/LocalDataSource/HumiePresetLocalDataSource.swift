//
//  HumiePresetLocalDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// Humie's own presets, bundled with the app so the library is never empty.
protocol HumiePresetLocalDataSource {
    func presets() -> [PresetModel]

    func preset(id: PresetModel.ID) -> PresetModel?

    func collection() -> PresetCollection
}

// MARK: - Implementation

class HumiePresetLocalDataSourceImpl: HumiePresetLocalDataSource {

    func presets() -> [PresetModel] {
        Self.presets
    }

    func preset(id: PresetModel.ID) -> PresetModel? {
        Self.presets.first { $0.id == id }
    }

    func collection() -> PresetCollection {
        PresetCollection(
            id: "humie-collection",
            name: "Humie's Picks",
            color: .periwinkle,
            origin: .humie,
            presetIDs: Self.presets.map(\.id)
        )
    }

    // MARK: - Content

    /// Scenes for the window. The Unsplash+ one is last because it comes with
    /// a watermark. Server presets without an image borrow these too.
    static let sceneURLs: [URL?] = [
        "https://images.unsplash.com/vector-1775687234056-816de5b33e34?q=80&w=2050&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D",
        "https://images.unsplash.com/vector-1746092444052-661ae4de13a4?q=80&w=2064&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D",
        "https://plus.unsplash.com/premium_vector-1721494020657-79978645cb6a?q=80&w=987&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D"
    ].map(URL.init(string:))

    // TODO: Replace the vial SKUs and music ids with real ones once the
    // device catalogue is known.
    private static let presets: [PresetModel] = [
        PresetModel(
            id: "humie-jabodetabek",
            title: "The Jabodetabek",
            activity: "Overtime",
            imageURL: sceneURLs[0],
            elements: [
                PresetElement(kind: .light, label: "Orange Light"),
                PresetElement(kind: .music, label: "Lo-Fi Music"),
                PresetElement(kind: .scent, label: "Citrus Scent")
            ],
            notes: "Designed to soothe fatigue after a busy afternoon’s journey. A warm, orange glow "
                + "mimics the light of the setting sun, paired with a fresh scent that clears the mind while you read.",
            settings: [
                PresetDeviceSetting(
                    kind: .light,
                    title: "Amber Light • 70% Brightness",
                    detail: "Suhu warna 2400K untuk penerangan yang tidak silau"
                ),
                PresetDeviceSetting(
                    kind: .music,
                    title: "Afternoon Lo-Fi • 40% Volume",
                    detail: "Instrumen tempo lambat (75 BPM)"
                ),
                PresetDeviceSetting(
                    kind: .scent,
                    title: "Citrus Scent",
                    detail: "Hembusan lembut dengan 20 detik semprotan dan 45 menit jeda"
                )
            ],
            control: PresetControl(
                lamp: LampPreset(powerState: true, intensity: 70, color: RGBColor(red: 255, green: 147, blue: 41)),
                vial: VialPreset(skuId: "citrus", powerState: true, interval: 45),
                speaker: SpeakerPreset(powerState: true, music: "afternoon-lofi")
            ),
            origin: .humie
        ),
        PresetModel(
            id: "humie-sunset-in-sumba",
            title: "Sunset in Sumba",
            activity: "Reading Book",
            imageURL: sceneURLs[1],
            elements: [
                PresetElement(kind: .light, label: "Warm Light"),
                PresetElement(kind: .music, label: "Ocean Waves"),
                PresetElement(kind: .scent, label: "Sandalwood Scent")
            ],
            notes: "A slow golden hour by the sea. Soft warm light and the sound of waves keep you on the page "
                + "while a woody scent settles the room.",
            settings: [
                PresetDeviceSetting(
                    kind: .light,
                    title: "Warm Light • 55% Brightness",
                    detail: "Suhu warna 2700K, nyaman untuk membaca lama"
                ),
                PresetDeviceSetting(
                    kind: .music,
                    title: "Ocean Waves • 30% Volume",
                    detail: "Suara ombak tanpa musik"
                ),
                PresetDeviceSetting(
                    kind: .scent,
                    title: "Sandalwood Scent",
                    detail: "Hembusan lembut dengan 15 detik semprotan dan 60 menit jeda"
                )
            ],
            control: PresetControl(
                lamp: LampPreset(powerState: true, intensity: 55, color: RGBColor(red: 255, green: 180, blue: 107)),
                vial: VialPreset(skuId: "sandalwood", powerState: true, interval: 60),
                speaker: SpeakerPreset(powerState: true, music: "ocean-waves")
            ),
            origin: .humie
        ),
        PresetModel(
            id: "humie-the-desert",
            title: "The Desert",
            activity: "Deep Focus",
            imageURL: sceneURLs[2],
            elements: [
                PresetElement(kind: .light, label: "Sand Light"),
                PresetElement(kind: .music, label: "Ambient Drone"),
                PresetElement(kind: .scent, label: "Cedar Scent")
            ],
            notes: "Wide, quiet and still. A low ambient drone and dry cedar keep distractions out so you can "
                + "stay with one task.",
            settings: [
                PresetDeviceSetting(
                    kind: .light,
                    title: "Sand Light • 80% Brightness",
                    detail: "Suhu warna 3500K agar tetap terjaga"
                ),
                PresetDeviceSetting(
                    kind: .music,
                    title: "Ambient Drone • 35% Volume",
                    detail: "Nada panjang tanpa ketukan"
                ),
                PresetDeviceSetting(
                    kind: .scent,
                    title: "Cedar Scent",
                    detail: "Hembusan lembut dengan 20 detik semprotan dan 30 menit jeda"
                )
            ],
            control: PresetControl(
                lamp: LampPreset(powerState: true, intensity: 80, color: RGBColor(red: 255, green: 209, blue: 163)),
                vial: VialPreset(skuId: "cedar", powerState: true, interval: 30),
                speaker: SpeakerPreset(powerState: true, music: "ambient-drone")
            ),
            origin: .humie
        )
    ]
}
