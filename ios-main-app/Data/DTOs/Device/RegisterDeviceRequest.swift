//
//  RegisterDeviceRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


import Foundation

// MARK: - Request DTOs

/// Data Transfer Object representing the payload to register a new IoT device.
struct RegisterDeviceRequest: Encodable {
    /// The 12-digit Stock Keeping Unit Identifier.
    let skuId: String
    /// The 8-digit unique identifier of the hardware device.
    let deviceId: String
    /// The MAC address of the hardware network interface (e.g., "21:f2:a4:6f:01:04").
    let macAddress: String
}