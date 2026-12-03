//
//  PresetDeviceSetting.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

/// How a preset sets one device, e.g. "Amber Light • 70% Brightness".
struct PresetDeviceSetting: Identifiable, Hashable {
    let kind: PresetElement.Kind
    let title: String
    let detail: String

    var id: PresetElement.Kind { kind }
}
