//
//  FavoritePresetRepositoryImpl.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

class FavoritePresetRepositoryImpl: FavoritePresetRepository {
    private let dataSource: FavoritePresetLocalDataSource

    init(dataSource: FavoritePresetLocalDataSource) {
        self.dataSource = dataSource
    }

    func favoriteIDs() -> Set<PresetModel.ID> {
        dataSource.load()
    }

    func setFavoriteIDs(_ ids: Set<PresetModel.ID>) {
        dataSource.save(ids)
    }
}
