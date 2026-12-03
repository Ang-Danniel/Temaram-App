//
//  RecentPresetRepositoryImpl.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

class RecentPresetRepositoryImpl: RecentPresetRepository {
    private let dataSource: RecentPresetLocalDataSource

    init(dataSource: RecentPresetLocalDataSource) {
        self.dataSource = dataSource
    }

    func recentIDs() -> [PresetModel.ID] {
        dataSource.load()
    }

    func setRecentIDs(_ ids: [PresetModel.ID]) {
        dataSource.save(ids)
    }
}
