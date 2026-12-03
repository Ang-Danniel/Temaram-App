#if DEBUG
//
//  PresetPreviewData.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// Presets and stand-in use cases for SwiftUI previews. Nothing here touches
/// the network or the device's storage.
enum PresetPreviewData {

    static let elements = [
        PresetElement(kind: .light, label: "Orange Light"),
        PresetElement(kind: .music, label: "Lo-Fi Music"),
        PresetElement(kind: .scent, label: "Citrus Scent")
    ]

    static let settings = [
        PresetDeviceSetting(kind: .light, title: "Amber Light • 70% Brightness", detail: "2400K, soft and glare-free"),
        PresetDeviceSetting(kind: .music, title: "Afternoon Lo-Fi • 40% Volume", detail: "Slow tempo (75 BPM)"),
        PresetDeviceSetting(kind: .scent, title: "Citrus Scent", detail: "20 s spray, 45 min pause")
    ]

    static let control = PresetControl(
        lamp: LampPreset(powerState: true, intensity: 70, color: RGBColor(red: 255, green: 147, blue: 41)),
        vial: VialPreset(skuId: "citrus", powerState: true, interval: 45),
        speaker: SpeakerPreset(powerState: true, music: "afternoon-lofi")
    )

    static let presets: [PresetModel] = [
        PresetModel(
            id: "preview-jabodetabek",
            title: "The Jabodetabek",
            activity: "Overtime",
            imageURL: AmbiencePlayerDummyData.sceneImageURLs[0],
            elements: elements,
            notes: "A warm, orange glow and a fresh scent after a busy afternoon.",
            settings: settings,
            control: control,
            origin: .humie,
            isFavorite: true
        ),
        PresetModel(
            id: "preview-sumba",
            title: "Sunset in Sumba",
            activity: "Reading Book",
            imageURL: AmbiencePlayerDummyData.sceneImageURLs[1],
            elements: elements,
            control: control,
            origin: .user
        ),
        PresetModel(
            id: "preview-desert",
            title: "The Desert",
            imageURL: AmbiencePlayerDummyData.sceneImageURLs[2],
            elements: elements,
            origin: .user
        )
    ]

    /// The user's own collections, enough to make the Collection stack
    /// scroll. The first holds presets; the second is empty.
    static let collections: [PresetCollection] = [
        PresetCollection(
            id: "preview-night-routine",
            name: "Night Routine",
            color: .sage,
            origin: .user,
            presetIDs: ["preview-sumba", "preview-desert"]
        ),
        PresetCollection(id: "preview-weekend", name: "Weekend", color: .sand, origin: .user),
        PresetCollection(
            id: "preview-deep-work",
            name: "Deep Work",
            color: .rose,
            origin: .user,
            presetIDs: ["preview-desert"]
        ),
        PresetCollection(id: "preview-morning", name: "Morning Coffee", color: .periwinkle, origin: .user),
        PresetCollection(id: "preview-rainy", name: "Rainy Afternoons by the Window", color: .coral, origin: .user),
        PresetCollection(
            id: "preview-date",
            name: "Date Night",
            color: .sage,
            origin: .user,
            presetIDs: ["preview-jabodetabek"]
        )
    ]

    /// A library over `presets`, already loaded when `recentIDs` is given.
    /// Collections made, edited or deleted in the canvas stay until it reloads.
    static func libraryViewModel(
        presets: [PresetModel] = presets,
        collections: [PresetCollection] = collections,
        recentIDs: [PresetModel.ID] = presets.map(\.id),
        failure: String? = nil
    ) -> PresetLibraryViewModel {
        let recent = PreviewRecentUseCases(ids: recentIDs)
        let collectionStore = PreviewCollectionStore(presets: presets, collections: collections)
        let favorites = PreviewFavoriteUseCases(ids: Set(presets.filter(\.isFavorite).map(\.id)))
        return PresetLibraryViewModel(
            listPresets: PreviewListPresetsUseCase(presets: presets, failure: failure),
            getPresetDetail: PreviewGetPresetDetailUseCase(presets: presets),
            getFavoriteIDs: favorites,
            setFavorite: favorites,
            deletePreset: PreviewDeletePresetUseCase(),
            listCollections: PreviewListCollectionsUseCase(store: collectionStore),
            createCollection: PreviewCreateCollectionUseCase(store: collectionStore),
            updateCollection: PreviewUpdateCollectionUseCase(store: collectionStore),
            deleteCollection: PreviewDeleteCollectionUseCase(store: collectionStore),
            getRecentIDs: recent,
            markPlayed: recent
        )
    }
}

// MARK: - Use Cases

private struct PreviewListPresetsUseCase: ListPresetsUseCase {
    let presets: [PresetModel]
    let failure: String?

    func execute() async -> ProcessResultData<[PresetModel]> {
        guard let failure else { return ProcessResultData(message: "", data: presets) }
        return ProcessResultData(message: failure, success: false, data: presets.filter { $0.origin == .humie })
    }
}

private struct PreviewGetPresetDetailUseCase: GetPresetDetailUseCase {
    let presets: [PresetModel]

    func execute(presetId: String) async -> ProcessResultData<PresetModel> {
        guard var preset = presets.first(where: { $0.id == presetId }) else {
            return .errorObject(message: "Not found")
        }
        preset.control = preset.control ?? PresetPreviewData.control
        return ProcessResultData(message: "", data: preset)
    }
}

/// Favorites kept in memory, seeded from the sample presets' hearts.
private final class PreviewFavoriteUseCases: GetFavoritePresetIDsUseCase, SetPresetFavoriteUseCase {
    private var ids: Set<PresetModel.ID>

    init(ids: Set<PresetModel.ID>) {
        self.ids = ids
    }

    func execute() -> Set<PresetModel.ID> {
        ids
    }

    func execute(id: PresetModel.ID, isFavorite: Bool) {
        if isFavorite { ids.insert(id) } else { ids.remove(id) }
    }
}

private struct PreviewDeletePresetUseCase: DeletePresetUseCase {
    func execute(preset: PresetModel) async -> ProcessResultData<Void> {
        preset.origin == .user ? ProcessResultData(message: "") : .errorObject(message: "Humie's presets can't be deleted.")
    }
}

/// Collections kept in memory, so the New Collection sheet really adds a
/// folder in the canvas. A name containing "fail" is refused, to see the
/// error in the sheet.
private final class PreviewCollectionStore {
    var collections: [PresetCollection]

    init(presets: [PresetModel], collections: [PresetCollection]) {
        let humie = PresetCollection(
            id: "preview-humie",
            name: "Humie's Picks",
            color: .periwinkle,
            origin: .humie,
            presetIDs: presets.filter { $0.origin == .humie }.map(\.id)
        )
        self.collections = [humie] + collections
    }
}

private struct PreviewListCollectionsUseCase: ListPresetCollectionsUseCase {
    let store: PreviewCollectionStore

    func execute() async -> ProcessResultData<[PresetCollection]> {
        ProcessResultData(message: "", data: store.collections)
    }
}

private struct PreviewCreateCollectionUseCase: CreatePresetCollectionUseCase {
    let store: PreviewCollectionStore

    func execute(name: String, color: PresetCollectionColor) async -> ProcessResultData<PresetCollection> {
        guard !name.localizedCaseInsensitiveContains("fail") else {
            return .emptyObject(success: false, message: "Couldn't save the collection. Try again.")
        }
        let collection = PresetCollection(name: name, color: color, origin: .user)
        store.collections.append(collection)
        return ProcessResultData(message: "", data: collection)
    }
}

private struct PreviewUpdateCollectionUseCase: UpdatePresetCollectionUseCase {
    let store: PreviewCollectionStore

    func execute(collection: PresetCollection) async -> ProcessResultData<Void> {
        guard !collection.name.localizedCaseInsensitiveContains("fail"),
              let index = store.collections.firstIndex(where: { $0.id == collection.id }) else {
            return .emptyObject(success: false, message: "Couldn't save the collection. Try again.")
        }
        store.collections[index] = collection
        return ProcessResultData(message: "")
    }
}

private struct PreviewDeleteCollectionUseCase: DeletePresetCollectionUseCase {
    let store: PreviewCollectionStore

    func execute(collection: PresetCollection) async -> ProcessResultData<Void> {
        store.collections.removeAll { $0.id == collection.id }
        return ProcessResultData(message: "")
    }
}

private final class PreviewRecentUseCases: GetRecentPresetIDsUseCase, MarkPresetPlayedUseCase {
    private var ids: [PresetModel.ID]

    init(ids: [PresetModel.ID]) {
        self.ids = ids
    }

    func execute() -> [PresetModel.ID] {
        Array(ids.prefix(RecentPresets.limit))
    }

    func execute(id: PresetModel.ID) -> [PresetModel.ID] {
        ids.removeAll { $0 == id }
        ids.insert(id, at: 0)
        ids = Array(ids.prefix(RecentPresets.limit))
        return ids
    }
}
#endif
