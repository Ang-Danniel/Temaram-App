//
//  PresetCollectionRepository.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

protocol PresetCollectionRepository {
    /// Humie's collection followed by the ones the user made.
    func getAll() async -> ProcessResultData<[PresetCollection]>

    /// Makes an empty collection for the user.
    /// - Returns: The new collection.
    func create(name: String, color: PresetCollectionColor) async -> ProcessResultData<PresetCollection>

    /// Saves a user's collection under its id.
    func update(_ collection: PresetCollection) async -> ProcessResultData<Void>

    /// Removes a user's collection. The presets in it stay in the library.
    func delete(id: PresetCollection.ID) async -> ProcessResultData<Void>
}
