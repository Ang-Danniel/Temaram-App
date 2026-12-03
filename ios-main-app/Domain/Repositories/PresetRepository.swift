//
//  PresetRepository.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

protocol PresetRepository {
    func create(preset: PresetModel) async -> ProcessResultData<Void>

    /// The preset with its device configuration filled in.
    func getById(id: String) async -> ProcessResultData<PresetModel>

    /// Humie's presets followed by the user's. When the user's can't be
    /// loaded, the result fails but still carries Humie's presets.
    func getAll() async -> ProcessResultData<[PresetModel]>

    func update(preset: PresetModel) async -> ProcessResultData<Void>

    func delete(id: String) async -> ProcessResultData<Void>
}
