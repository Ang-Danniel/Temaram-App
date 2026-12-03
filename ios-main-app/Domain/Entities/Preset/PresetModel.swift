//
//  PresetModel.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// A preset: what it's called, what it's for, its scene and what it sets on
/// each device. Shared by the Ambience Player, the Preset Library and Humie.
struct PresetModel: Identifiable, Hashable {
    /// The server's `presetId`, or a fixed id for Humie's presets. Presets
    /// made on the device get a fresh one.
    let id: String
    var title: String
    /// What the preset is for, e.g. "Overtime" or "Reading Book". The server
    /// doesn't send it yet.
    var activity: String?
    /// The scene the player shows in its window and the cards show on top.
    var imageURL: URL?
    /// What it plays, one entry per device kind.
    var elements: [PresetElement]
    /// Longer description shown in the preset detail. The server doesn't
    /// send it yet.
    var notes: String?
    /// How it sets each device, shown in the preset detail.
    var settings: [PresetDeviceSetting]
    /// The device configuration. `nil` until the preset's detail is loaded,
    /// since the preset list only sends the name and the image.
    var control: PresetControl?
    var origin: PresetOrigin
    var isFavorite: Bool

    init(
        id: String = UUID().uuidString,
        title: String,
        activity: String? = nil,
        imageURL: URL? = nil,
        elements: [PresetElement] = [],
        notes: String? = nil,
        settings: [PresetDeviceSetting] = [],
        control: PresetControl? = nil,
        origin: PresetOrigin = .user,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.activity = activity
        self.imageURL = imageURL
        self.elements = elements
        self.notes = notes
        self.settings = settings
        self.control = control
        self.origin = origin
        self.isFavorite = isFavorite
    }
}
