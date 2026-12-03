//
//  RecentPresetLocalDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// Keeps the ids of recently played presets on the device.
protocol RecentPresetLocalDataSource {
    func load() -> [String]

    func save(_ ids: [String])
}

// MARK: - Implementation

class RecentPresetLocalDataSourceImpl: RecentPresetLocalDataSource {
    private let defaults: UserDefaults
    private let key = "recentPresetIDs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [String] {
        defaults.stringArray(forKey: key) ?? []
    }

    func save(_ ids: [String]) {
        defaults.set(ids, forKey: key)
    }
}
