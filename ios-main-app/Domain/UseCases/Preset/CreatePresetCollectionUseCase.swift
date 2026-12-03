//
//  CreatePresetCollectionUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for making a new, empty collection in the user's library.
protocol CreatePresetCollectionUseCase {
    /// - Parameters:
    ///   - name: The collection's name. Leading and trailing spaces are dropped.
    ///   - color: The color of its folder.
    /// - Returns: The new collection, or a failure when the name is blank.
    func execute(name: String, color: PresetCollectionColor) async -> ProcessResultData<PresetCollection>
}

// MARK: - Implementation

/// The concrete implementation of `CreatePresetCollectionUseCase`.
///
/// **Usage Example:**
/// ```swift
/// let createCollection = CreatePresetCollectionUseCaseImpl(repository: collectionRepository)
/// let result = await createCollection.execute(name: "Night Routine", color: .sage)
/// ```
class CreatePresetCollectionUseCaseImpl: CreatePresetCollectionUseCase {
    private let repository: PresetCollectionRepository

    init(repository: PresetCollectionRepository) {
        self.repository = repository
    }

    func execute(name: String, color: PresetCollectionColor) async -> ProcessResultData<PresetCollection> {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            return .emptyObject(success: false, message: "Give the collection a name.")
        }
        return await repository.create(name: name, color: color)
    }
}
