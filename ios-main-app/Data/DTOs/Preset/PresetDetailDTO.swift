//
//  PresetDetailDTO.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

struct PresetDetailDTO: Decodable {
    let name: String
    /// Optional: one preset without an image shouldn't fail the whole list.
    let imageUrl: String?
    let createdAt: String
    let updatedAt: String
    let presets: PresetControlDTO

    /// Maps the DTO into a clean Domain Entity.
    ///
    /// The detail endpoint doesn't send `presetId`, so the caller passes the
    /// id it asked for. `createdAt` and `updatedAt` have nowhere to go on the
    /// entity yet, so they're dropped.
    func toEntity(id: String) -> PresetModel {
        PresetStandInContent.filling(PresetModel(
            id: id,
            title: name,
            imageURL: imageUrl.flatMap(URL.init(string:)),
            control: presets.toEntity(),
            origin: .user
        ))
    }
}
