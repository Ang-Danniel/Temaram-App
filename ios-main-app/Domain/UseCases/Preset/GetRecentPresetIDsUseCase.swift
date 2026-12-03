//
//  GetRecentPresetIDsUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for reading which presets were played on this device, newest first.
///
/// The first one is the preset the Ambience Player opens on.
protocol GetRecentPresetIDsUseCase {
    func execute() -> [PresetModel.ID]
}

// MARK: - Implementation

/// The concrete implementation of `GetRecentPresetIDsUseCase`.
///
/// **Usage Example:**
/// ```swift
/// let getRecentUseCase = GetRecentPresetIDsUseCaseImpl(repository: recentRepository)
/// let lastPlayedID = getRecentUseCase.execute().first
/// ```
class GetRecentPresetIDsUseCaseImpl: GetRecentPresetIDsUseCase {
    private let repository: RecentPresetRepository

    init(repository: RecentPresetRepository) {
        self.repository = repository
    }

    /// Trimmed to `RecentPresets.limit`, as a list saved under a higher limit
    /// may hold more.
    func execute() -> [PresetModel.ID] {
        Array(repository.recentIDs().prefix(RecentPresets.limit))
    }
}
