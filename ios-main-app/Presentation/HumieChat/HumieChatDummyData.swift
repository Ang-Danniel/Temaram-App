//
//  HumieChatDummyData.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// Mock Humie answers used until the real generation API is wired in.
enum HumieChatDummyData {

    static func firstPreset(for topic: String) -> PresetModel {
        PresetModel(
            title: "Savanna Vibes",
            activity: topic,
            imageURL: URL(string: "https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800"),
            elements: [
                PresetElement(kind: .light, label: "Warm Light"),
                PresetElement(kind: .music, label: "Lo-Fi Music"),
                PresetElement(kind: .scent, label: "Green Earthy Scent")
            ],
            isFavorite: true
        )
    }

    static func anotherPreset(for topic: String) -> PresetModel {
        PresetModel(
            title: "Midnight Sanctuary",
            activity: topic,
            imageURL: URL(string: "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800"),
            elements: [
                PresetElement(kind: .light, label: "Amber Glow"),
                PresetElement(kind: .music, label: "Soft Rain"),
                PresetElement(kind: .scent, label: "Cedarwood Mist")
            ],
            isFavorite: true
        )
    }
}
