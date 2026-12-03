//
//  SetPresetFavoriteUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// Favorites or unfavorites a preset of any origin. Saved on this device
/// only: the API has no favorite field.
protocol SetPresetFavoriteUseCase {
    func execute(id: PresetModel.ID, isFavorite: Bool)
}

class SetPresetFavoriteUseCaseImpl: SetPresetFavoriteUseCase {
    private let repository: FavoritePresetRepository

    init(repository: FavoritePresetRepository) {
        self.repository = repository
    }

    func execute(id: PresetModel.ID, isFavorite: Bool) {
        let trimmedId = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else { return }

        var ids = repository.favoriteIDs()
        if isFavorite {
            ids.insert(trimmedId)
        } else {
            ids.remove(trimmedId)
        }
        repository.setFavoriteIDs(ids)
    }
}
