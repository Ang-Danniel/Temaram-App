//
//  PresetCollection.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// A named group of presets, such as Humie's own collection. A preset can
/// be in more than one collection.
struct PresetCollection: Identifiable, Hashable {
    let id: String
    var name: String
    var color: PresetCollectionColor
    var origin: PresetOrigin
    /// The presets in the collection, in order.
    var presetIDs: [PresetModel.ID]

    init(
        id: String = UUID().uuidString,
        name: String,
        color: PresetCollectionColor,
        origin: PresetOrigin,
        presetIDs: [PresetModel.ID] = []
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.origin = origin
        self.presetIDs = presetIDs
    }
}
