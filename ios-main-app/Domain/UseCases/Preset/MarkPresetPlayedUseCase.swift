//
//  MarkPresetPlayedUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for recording that a preset was just played, so it leads the recently used
/// list.
protocol MarkPresetPlayedUseCase {
    /// Moves the preset to the front of the recently used list.
    ///
    /// - Parameter id: The preset that was played.
    /// - Returns: The updated list, newest first.
    @discardableResult
    func execute(id: PresetModel.ID) -> [PresetModel.ID]
}

// MARK: - Implementation

/// The concrete implementation of `MarkPresetPlayedUseCase`.
///
/// **Rules:**
/// - A preset appears once; playing it again moves it to the front.
/// - Only the newest `limit` presets are kept (`RecentPresets.limit` by default).
///
/// **Usage Example:**
/// ```swift
/// let markPlayedUseCase = MarkPresetPlayedUseCaseImpl(repository: recentRepository)
/// let recentIDs = markPlayedUseCase.execute(id: preset.id)
/// ```
class MarkPresetPlayedUseCaseImpl: MarkPresetPlayedUseCase {
    private let repository: RecentPresetRepository
    private let limit: Int

    init(repository: RecentPresetRepository, limit: Int = RecentPresets.limit) {
        self.repository = repository
        self.limit = limit
    }

    @discardableResult
    func execute(id: PresetModel.ID) -> [PresetModel.ID] {
        let trimmedId = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else { return repository.recentIDs() }

        var ids = repository.recentIDs().filter { $0 != trimmedId }
        ids.insert(trimmedId, at: 0)
        ids = Array(ids.prefix(limit))
        repository.setRecentIDs(ids)
        return ids
    }
}
