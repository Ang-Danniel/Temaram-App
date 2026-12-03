//
//  PresetCollectionLocalDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation
import OSLog

// MARK: - Protocol

/// Keeps the user's own collections on the device until the backend has a
/// collection endpoint.
protocol PresetCollectionLocalDataSource {
    func load() -> [PresetCollectionDTO]

    func save(_ collections: [PresetCollectionDTO])
}

// MARK: - Implementation

class PresetCollectionLocalDataSourceImpl: PresetCollectionLocalDataSource {
    private let defaults: UserDefaults
    private let key = "presetCollections"

    private static let logger = Logger(subsystem: "ios-main-app", category: "PresetCollection")

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [PresetCollectionDTO] {
        guard let data = defaults.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([PresetCollectionDTO].self, from: data)
        } catch {
            Self.logger.error("Couldn't read saved collections: \(error)")
            return []
        }
    }

    func save(_ collections: [PresetCollectionDTO]) {
        do {
            defaults.set(try JSONEncoder().encode(collections), forKey: key)
        } catch {
            Self.logger.error("Couldn't save collections: \(error)")
        }
    }
}
