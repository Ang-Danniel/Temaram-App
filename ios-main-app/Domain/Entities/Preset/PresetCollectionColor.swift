//
//  PresetCollectionColor.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// The color of a collection's folder. The raw value is what gets stored,
/// so keep it stable when renaming a case.
enum PresetCollectionColor: String, CaseIterable, Hashable {
    case periwinkle
    case coral
    case slate
    case sage
    case sand
    case rose
}
