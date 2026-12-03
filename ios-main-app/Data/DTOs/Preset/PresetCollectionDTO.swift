//
//  PresetCollectionDTO.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// A user's collection as kept on the device.
struct PresetCollectionDTO: Codable, Equatable {
    let id: String
    var name: String
    /// A `PresetCollectionColor` raw value.
    var color: String
    var presetIds: [String]
}

extension PresetCollectionDTO {
    init(_ collection: PresetCollection) {
        self.init(
            id: collection.id,
            name: collection.name,
            color: collection.color.rawValue,
            presetIds: collection.presetIDs
        )
    }

    /// Only the user's collections are stored, so the origin is always `.user`.
    /// A color the app no longer knows falls back to periwinkle.
    func toDomain() -> PresetCollection {
        PresetCollection(
            id: id,
            name: name,
            color: PresetCollectionColor(rawValue: color) ?? .periwinkle,
            origin: .user,
            presetIDs: presetIds
        )
    }
}
