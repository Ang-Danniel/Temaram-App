//
//  FavoritePresetLocalDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import Foundation

/// The IDs of the presets the user favorited, kept on this device. The API
/// has no favorite field, so favorites don't sync between devices.
protocol FavoritePresetLocalDataSource {
    func load() -> Set<String>
    func save(_ ids: Set<String>)
}

class FavoritePresetLocalDataSourceImpl: FavoritePresetLocalDataSource {
    private let defaults: UserDefaults
    private let key = "favoritePresetIDs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> Set<String> {
        Set(defaults.stringArray(forKey: key) ?? [])
    }

    func save(_ ids: Set<String>) {
        defaults.set(ids.sorted(), forKey: key)
    }
}
