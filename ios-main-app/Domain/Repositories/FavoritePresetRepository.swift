//
//  FavoritePresetRepository.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// Which presets the user favorited, for every origin.
protocol FavoritePresetRepository {
    func favoriteIDs() -> Set<PresetModel.ID>
    func setFavoriteIDs(_ ids: Set<PresetModel.ID>)
}
