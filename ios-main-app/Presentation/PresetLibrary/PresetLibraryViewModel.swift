//
//  PresetLibraryViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation
import OSLog

/// State for the preset library: the saved presets, the recently used
/// carousel, the Collection folders and which preset or folder is open.
@Observable
final class PresetLibraryViewModel {

    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        /// The user's presets couldn't be loaded. Humie's are still shown.
        case failed(message: String)
    }

    // MARK: - State

    /// Humie's presets, then the user's, then the community's.
    private(set) var presets: [PresetModel] = []
    private(set) var collections: [PresetCollection] = []
    /// Presets in the carousel, in order.
    private(set) var recentIDs: [PresetModel.ID] = []
    private(set) var loadState: LoadState = .idle
    /// The card centred in the carousel.
    var scrolledID: PresetModel.ID?
    var mode: PresetLibraryMode = .recent
    /// The folder whose list is pushed.
    var openFolder: PresetLibraryFolder?
    /// The preset whose detail is shown.
    var detailPreset: PresetModel?
    /// Shows the sheet that makes a new collection.
    var isShowingNewCollection = false
    /// The collection whose name and color are being edited.
    var editingCollection: PresetCollection?

    /// Presets played this session that aren't in the library, such as one
    /// tried from Humie. They show in the carousel but in no folder.
    @ObservationIgnored private var unsavedPlayed: [PresetModel] = []

    // MARK: - Dependencies

    @ObservationIgnored private let listPresetsUseCase: ListPresetsUseCase
    @ObservationIgnored private let getPresetDetailUseCase: GetPresetDetailUseCase
    @ObservationIgnored private let getFavoriteIDsUseCase: GetFavoritePresetIDsUseCase
    @ObservationIgnored private let setFavoriteUseCase: SetPresetFavoriteUseCase
    @ObservationIgnored private let deletePresetUseCase: DeletePresetUseCase
    @ObservationIgnored private let listCollectionsUseCase: ListPresetCollectionsUseCase
    @ObservationIgnored private let createCollectionUseCase: CreatePresetCollectionUseCase
    @ObservationIgnored private let updateCollectionUseCase: UpdatePresetCollectionUseCase
    @ObservationIgnored private let deleteCollectionUseCase: DeletePresetCollectionUseCase
    @ObservationIgnored private let getRecentIDsUseCase: GetRecentPresetIDsUseCase
    @ObservationIgnored private let markPresetPlayedUseCase: MarkPresetPlayedUseCase

    private static let logger = Logger(subsystem: "ios-main-app", category: "PresetLibrary")

    init(
        listPresets: ListPresetsUseCase,
        getPresetDetail: GetPresetDetailUseCase,
        getFavoriteIDs: GetFavoritePresetIDsUseCase,
        setFavorite: SetPresetFavoriteUseCase,
        deletePreset: DeletePresetUseCase,
        listCollections: ListPresetCollectionsUseCase,
        createCollection: CreatePresetCollectionUseCase,
        updateCollection: UpdatePresetCollectionUseCase,
        deleteCollection: DeletePresetCollectionUseCase,
        getRecentIDs: GetRecentPresetIDsUseCase,
        markPlayed: MarkPresetPlayedUseCase
    ) {
        listPresetsUseCase = listPresets
        getPresetDetailUseCase = getPresetDetail
        getFavoriteIDsUseCase = getFavoriteIDs
        setFavoriteUseCase = setFavorite
        deletePresetUseCase = deletePreset
        listCollectionsUseCase = listCollections
        createCollectionUseCase = createCollection
        updateCollectionUseCase = updateCollection
        deleteCollectionUseCase = deleteCollection
        getRecentIDsUseCase = getRecentIDs
        markPresetPlayedUseCase = markPlayed
    }

    // MARK: - Reading

    var isLoading: Bool { loadState == .loading }

    var recentPresets: [PresetModel] {
        recentIDs.compactMap(preset(id:))
    }

    var scrolledIndex: Int {
        recentIDs.firstIndex { $0 == scrolledID } ?? 0
    }

    func preset(id: PresetModel.ID) -> PresetModel? {
        presets.first { $0.id == id } ?? unsavedPlayed.first { $0.id == id }
    }

    /// The Collection stack, back to front: Favorites, My Creations, the
    /// user's collections in the order they were made, then All Saved.
    var folders: [PresetLibraryFolder] {
        [.favorites, .myCreations]
            + collections.filter { $0.origin == .user }.map(PresetLibraryFolder.collection)
            + [.allSaved]
    }

    func collection(id: PresetCollection.ID) -> PresetCollection? {
        collections.first { $0.id == id }
    }

    /// The collections the user made, in the order they were made. Humie's
    /// collection can't be changed, so presets can't be added to it.
    var userCollections: [PresetCollection] {
        collections.filter { $0.origin == .user }
    }

    /// The folder as it is now. A collection's folder may have been renamed
    /// or recolored since it was opened.
    func current(_ folder: PresetLibraryFolder) -> PresetLibraryFolder {
        guard let collection = folder.collection else { return folder }
        return .collection(self.collection(id: collection.id) ?? collection)
    }

    func presets(in folder: PresetLibraryFolder) -> [PresetModel] {
        switch current(folder) {
        case .favorites: presets.filter(\.isFavorite)
        case .myCreations: presets.filter { $0.origin == .user }
        case .collection(let collection): collection.presetIDs.compactMap(preset(id:))
        case .allSaved: presets
        }
    }

    // MARK: - Loading

    /// Loads the presets, the collections and the recently used list.
    func load() async {
        guard !isLoading else { return }
        loadState = .loading

        let presetsResult = await listPresetsUseCase.execute()
        // On failure the result still carries Humie's presets.
        let favoriteIDs = getFavoriteIDsUseCase.execute()
        presets = (presetsResult.data ?? []).map { preset in
            var preset = preset
            preset.isFavorite = favoriteIDs.contains(preset.id)
            return preset
        }
        collections = await listCollectionsUseCase.execute().data ?? []

        // Drop presets that were deleted or never saved.
        recentIDs = getRecentIDsUseCase.execute().filter { preset(id: $0) != nil }
        if scrolledID.map({ !recentIDs.contains($0) }) ?? true {
            scrolledID = recentIDs.first
        }

        loadState = presetsResult.success ? .loaded : .failed(message: presetsResult.message)
    }

    /// The list only sends the name and the image, so the device
    /// configuration is fetched the first time a preset is opened.
    func loadDetailIfNeeded(_ id: PresetModel.ID) async {
        guard preset(id: id)?.control == nil else { return }

        let result = await getPresetDetailUseCase.execute(presetId: id)
        guard let detail = result.data else {
            Self.logger.error("Couldn't load preset \(id): \(result.message)")
            return
        }
        // Keep what the user changed meanwhile, like the favorite.
        guard let index = presets.firstIndex(where: { $0.id == id }) else { return }
        presets[index].control = detail.control
        if presets[index].settings.isEmpty {
            presets[index].settings = detail.settings
        }
        // The list's labels are stand-ins; the detail's describe the real setup.
        if detail.control != nil, !detail.elements.isEmpty {
            presets[index].elements = detail.elements
        }
    }

    // MARK: - Actions

    /// Flips the favorite and saves it on this device, for any preset. The
    /// API has no favorite field, so nothing is sent.
    func toggleFavorite(_ id: PresetModel.ID) {
        guard let index = presets.firstIndex(where: { $0.id == id }) else { return }
        presets[index].isFavorite.toggle()
        setFavoriteUseCase.execute(id: id, isFavorite: presets[index].isFavorite)
        if presets[index].isFavorite {
            HapticManager.shared.notify(.success)
        } else {
            HapticManager.shared.selection()
        }
    }

    /// Deletes one of the user's presets and takes it out of the library.
    /// - Returns: The message to show when it couldn't be deleted.
    @discardableResult
    func delete(_ id: PresetModel.ID) async -> String? {
        guard let preset = preset(id: id) else { return nil }
        let result = await deletePresetUseCase.execute(preset: preset)
        guard result.success else {
            HapticManager.shared.notify(.error)
            return result.message
        }

        presets.removeAll { $0.id == id }
        recentIDs.removeAll { $0 == id }
        // A deleted preset leaves every collection it was in.
        for collection in userCollections where collection.presetIDs.contains(id) {
            await setPreset(id, in: collection.id, included: false)
        }
        if detailPreset?.id == id { detailPreset = nil }
        if scrolledID == id { scrolledID = recentIDs.first }
        return nil
    }

    // MARK: - Collections

    /// Makes a collection; its folder joins the stack in front of the other
    /// collections, behind All Saved.
    /// - Parameter presetID: A preset to put in it straight away, when it's
    ///   made from a preset's Add to Collection sheet.
    /// - Returns: The message to show when it couldn't be made.
    @discardableResult
    func createCollection(
        name: String,
        color: PresetCollectionColor,
        adding presetID: PresetModel.ID? = nil
    ) async -> String? {
        let result = await createCollectionUseCase.execute(name: name, color: color)
        guard let collection = result.data, result.success else {
            HapticManager.shared.notify(.error)
            return result.message
        }
        collections.append(collection)
        HapticManager.shared.notify(.success)
        if let presetID {
            return await setPreset(presetID, in: collection.id, included: true)
        }
        return nil
    }

    /// Puts a preset in a collection or takes it out. The checkmark changes
    /// straight away and goes back if saving fails.
    /// - Returns: The message to show when it couldn't be saved.
    @discardableResult
    func setPreset(_ presetID: PresetModel.ID, in collectionID: PresetCollection.ID, included: Bool) async -> String? {
        guard let index = collections.firstIndex(where: { $0.id == collectionID }) else { return nil }
        let original = collections[index]
        guard original.presetIDs.contains(presetID) != included else { return nil }

        var changed = original
        if included {
            changed.presetIDs.append(presetID)
        } else {
            changed.presetIDs.removeAll { $0 == presetID }
        }
        collections[index] = changed

        let result = await updateCollectionUseCase.execute(collection: changed)
        guard result.success else {
            if let index = collections.firstIndex(where: { $0.id == collectionID }) {
                collections[index] = original
            }
            return result.message
        }
        return nil
    }

    /// Saves a new name or color for one of the user's collections.
    /// - Returns: The message to show when it couldn't be saved.
    @discardableResult
    func updateCollection(_ collection: PresetCollection) async -> String? {
        var collection = collection
        collection.name = collection.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let result = await updateCollectionUseCase.execute(collection: collection)
        guard result.success else {
            HapticManager.shared.notify(.error)
            return result.message
        }
        HapticManager.shared.notify(.success)
        if let index = collections.firstIndex(where: { $0.id == collection.id }) {
            collections[index] = collection
        }
        return nil
    }

    /// Removes one of the user's collections and closes its folder if it's
    /// open. The presets in it stay in the library.
    /// - Returns: The message to show when it couldn't be deleted.
    @discardableResult
    func deleteCollection(id: PresetCollection.ID) async -> String? {
        guard let collection = collection(id: id) else { return nil }
        let result = await deleteCollectionUseCase.execute(collection: collection)
        guard result.success else {
            HapticManager.shared.notify(.error)
            return result.message
        }
        collections.removeAll { $0.id == id }
        if openFolder?.collection?.id == id { openFolder = nil }
        return nil
    }

    // MARK: - Playing

    /// Records that a preset was played.
    ///
    /// It goes to the front of the recently used list for next time. A preset
    /// that isn't in the carousel yet joins it at the front now; one that is
    /// keeps its place, so the carousel doesn't reshuffle mid-transition.
    func didPlay(_ preset: PresetModel) {
        if self.preset(id: preset.id) == nil {
            unsavedPlayed.append(preset)
        }
        markPresetPlayedUseCase.execute(id: preset.id)
        if !recentIDs.contains(preset.id) {
            recentIDs.insert(preset.id, at: 0)
            // The oldest card leaves from the far end, off screen while the
            // carousel centres the new one.
            if recentIDs.count > RecentPresets.limit {
                recentIDs.removeLast(recentIDs.count - RecentPresets.limit)
            }
        }
    }
}
