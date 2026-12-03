//
//  PairingDiscoveredDevice.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

/// A device found nearby on the discovery page.
struct PairingDiscoveredDevice: Identifiable, Hashable {
    let id: String
    let name: String
}
