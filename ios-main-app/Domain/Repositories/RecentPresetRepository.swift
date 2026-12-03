//
//  RecentPresetRepository.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// The presets played on this device, newest first.
protocol RecentPresetRepository {
    func recentIDs() -> [PresetModel.ID]

    func setRecentIDs(_ ids: [PresetModel.ID])
}
