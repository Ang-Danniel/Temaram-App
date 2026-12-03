//
//  PresetDTO.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

struct PresetDTO: Decodable {
    let presetId: String
    let name: String
    /// Optional: one preset without an image shouldn't fail the whole list.
    let imageUrl: String?
    let createdAt: String
    let updatedAt: String

    /// Maps the DTO into a clean Domain Entity.
    ///
    /// The list endpoint only sends the name and the image, so everything
    /// else on `PresetModel` starts at its default, then gets stand-ins. `createdAt`
    /// and `updatedAt` have nowhere to go on the entity yet, so they're dropped.
    func toEntity() -> PresetModel {
        PresetStandInContent.filling(PresetModel(
            id: presetId,
            title: name,
            imageURL: imageUrl.flatMap(URL.init(string:)),
            origin: .user
        ))
    }
}
