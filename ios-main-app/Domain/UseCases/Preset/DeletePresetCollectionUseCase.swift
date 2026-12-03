//
//  DeletePresetCollectionUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for removing one of the user's collections. The
/// presets in it stay in the library.
protocol DeletePresetCollectionUseCase {
    /// - Parameter collection: The collection to remove. Humie's can't be.
    func execute(collection: PresetCollection) async -> ProcessResultData<Void>
}

// MARK: - Implementation

/// The concrete implementation of `DeletePresetCollectionUseCase`.
///
/// **Usage Example:**
/// ```swift
/// let result = await deleteCollection.execute(collection: collection)
/// ```
class DeletePresetCollectionUseCaseImpl: DeletePresetCollectionUseCase {
    private let repository: PresetCollectionRepository

    init(repository: PresetCollectionRepository) {
        self.repository = repository
    }

    func execute(collection: PresetCollection) async -> ProcessResultData<Void> {
        guard collection.origin == .user else {
            return .emptyObject(success: false, message: "Humie's collection can't be deleted.")
        }
        return await repository.delete(id: collection.id)
    }
}
