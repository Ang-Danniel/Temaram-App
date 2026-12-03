//
//  GetFavoritePresetIDsUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// The presets the user favorited on this device.
protocol GetFavoritePresetIDsUseCase {
    func execute() -> Set<PresetModel.ID>
}

class GetFavoritePresetIDsUseCaseImpl: GetFavoritePresetIDsUseCase {
    private let repository: FavoritePresetRepository

    init(repository: FavoritePresetRepository) {
        self.repository = repository
    }

    func execute() -> Set<PresetModel.ID> {
        repository.favoriteIDs()
    }
}
