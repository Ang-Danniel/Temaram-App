//
//  Device.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


import Foundation

/// A Domain Entity representing a single IoT hardware device.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `Device` represents the clean, business-logic-ready
/// model. It is completely decoupled from network frameworks, JSON keys, or APIs.
struct Device: Identifiable, Hashable {
    /// Maps to `deviceId` for SwiftUI `Identifiable` conformance.
    var id: String { deviceId }
    
    /// The 8-digit unique identifier of the hardware device.
    let deviceId: String
    
    /// The 12-digit Stock Keeping Unit Identifier.
    let skuId: String
    
    /// The MAC address of the device network interface.
    let macAddress: String
    
    /// The timestamp string when the device was successfully paired.
    let registeredAt: String
    
    /// The timestamp string of device record creation.
    let createdAt: String
    
    /// The timestamp string of the last device update.
    let updatedAt: String
    
    /// The name of the room where the device is currently assigned (e.g., "Living Room").
    let deviceRoom: String
}