//
//  ScentVial.swift
//  ios-main-app
//
//  Created by Danniel on 27/10/26.
//

import Foundation

/// One scent vial slot in a device.
struct ScentVial: Identifiable, Hashable {
    /// Slot number, starting at 1.
    let id: Int
    var scent: String
    /// Remaining fill, from 0 (empty) to 1 (full).
    var level: Double
}
