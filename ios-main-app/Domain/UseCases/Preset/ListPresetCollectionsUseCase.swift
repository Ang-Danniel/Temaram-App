//
//  ListPresetCollectionsUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for fetching the preset collections: Humie's own and the ones the user made.
protocol ListPresetCollectionsUseCase {
    /// - Returns: A `ProcessResultData<[PresetCollection]>`, Humie's collection first.
    func execute() async -> ProcessResultData<[PresetCollection]>
}

// MARK: - Implementation

/// The concrete implementation of `ListPresetCollectionsUseCase`.
///
/// **Usage Example:**
/// ```swift
/// let listCollectionsUseCase = ListPresetCollectionsUseCaseImpl(repository: collectionRepository)
/// let result = await listCollectionsUseCase.execute()
///
/// if result.success, let collections = result.data {
///     print("Loaded \(collections.count) collections")
/// }
/// ```
class ListPresetCollectionsUseCaseImpl: ListPresetCollectionsUseCase {
    private let repository: PresetCollectionRepository

    init(repository: PresetCollectionRepository) {
        self.repository = repository
    }

    func execute() async -> ProcessResultData<[PresetCollection]> {
        await repository.getAll()
    }
}
