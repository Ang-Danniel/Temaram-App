//
//  UpdatePresetCollectionUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for renaming or recoloring one of the user's collections.
protocol UpdatePresetCollectionUseCase {
    /// - Parameter collection: The collection as it should be saved.
    /// - Returns: A failure when the name is blank or the collection is Humie's.
    func execute(collection: PresetCollection) async -> ProcessResultData<Void>
}

// MARK: - Implementation

/// The concrete implementation of `UpdatePresetCollectionUseCase`.
///
/// **Usage Example:**
/// ```swift
/// var renamed = collection
/// renamed.name = "Weekend"
/// let result = await updateCollection.execute(collection: renamed)
/// ```
class UpdatePresetCollectionUseCaseImpl: UpdatePresetCollectionUseCase {
    private let repository: PresetCollectionRepository

    init(repository: PresetCollectionRepository) {
        self.repository = repository
    }

    func execute(collection: PresetCollection) async -> ProcessResultData<Void> {
        guard collection.origin == .user else {
            return .emptyObject(success: false, message: "Humie's collection can't be changed.")
        }
        var collection = collection
        collection.name = collection.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !collection.name.isEmpty else {
            return .emptyObject(success: false, message: "Give the collection a name.")
        }
        return await repository.update(collection)
    }
}
