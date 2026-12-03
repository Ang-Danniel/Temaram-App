//
//  GetAllPresetResponse.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

struct ListPresetDTO: Decodable {
    let length: Int
    let presets: [PresetDTO]
}

