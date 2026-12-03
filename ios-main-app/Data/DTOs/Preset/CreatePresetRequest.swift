//
//  CreatePresetRequest.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

// MARK: - Root

/// The body for creating a preset. Updating one sends the same shape until
/// the update endpoint says otherwise.
struct CreatePresetRequest: Encodable {
    let name: String
    let imageUrl: String
    let presets: PresetControlDTO
}

extension CreatePresetRequest {
    /// Builds the body from a preset, or `nil` when it has no device
    /// configuration to send.
    init?(preset: PresetModel) {
        guard let control = preset.control else { return nil }
        self.init(
            name: preset.title,
            imageUrl: preset.imageURL?.absoluteString ?? "",
            presets: PresetControlDTO(control: control)
        )
    }
}

