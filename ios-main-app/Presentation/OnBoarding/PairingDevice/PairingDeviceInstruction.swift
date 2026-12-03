//
//  PairingDeviceInstruction.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import Foundation

/// One line of the "Instructions" card on the pairing-mode page.
struct PairingDeviceInstruction: Identifiable {
    let id = UUID()
    let text: String
    let systemImage: String
}
