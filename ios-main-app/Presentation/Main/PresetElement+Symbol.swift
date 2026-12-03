//
//  PresetElement+Symbol.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

extension PresetElement {
    /// SF Symbol for the element's chip or icon.
    var systemImage: String {
        switch kind {
        case .light: "lightbulb.fill"
        case .music: "music.note"
        case .scent: "drop.fill"
        }
    }
}
