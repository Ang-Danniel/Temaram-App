//
//  RoomControlDevice.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

/// A device tile on the Room Control list.
struct RoomControlDevice: Identifiable, Hashable {

    /// What the device is, which picks its section, icon and the screen it opens.
    enum Kind {
        case temaram
        case light

        var symbolName: String {
            switch self {
            case .temaram: "humidifier.fill"
            case .light: "lamp.table.fill"
            }
        }
    }

    let id: String
    let name: String
    let roomID: String
    let kind: Kind
    /// What the device is doing while on, e.g. "86% • Red Warm" or "Standby • 4 vials".
    let detail: String
    var isOn: Bool
    let isConnected: Bool

    /// On and reachable: drawn lit, with the orange icon circle.
    var isActive: Bool {
        isConnected && isOn
    }

    /// A disconnected device can't be controlled, so its tile doesn't open anything.
    var canOpen: Bool {
        isConnected
    }

    /// A disconnected device can't be reached, so its icon can't turn it on or off.
    var canToggle: Bool {
        isConnected
    }

    /// Line under the device name.
    var statusText: String {
        if !isConnected { return "Disconnected" }
        return isOn ? detail : "Off"
    }
}
