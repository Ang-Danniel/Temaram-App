//
//  DeviceRepository.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

/// A contract defining the repository operations for managing IoT hardware devices and their states.
///
/// **When to use & Use Case:**
/// Use this protocol to interact with device-related features from your UseCases or ViewModels.
/// Returning `ProcessResultData<Bool>` encapsulates operational state, error messages, and exceptions
/// directly within the return object, making unit testing and status handling straightforward for mutation actions.
protocol DeviceRepository {
    
    /// Registers a newly paired device to the current user's account.
    ///
    /// - Parameters:
    ///   - skuId: The 12-digit Stock Keeping Unit Identifier.
    ///   - deviceId: The 8-digit unique identifier of the hardware device.
    ///   - macAddress: The MAC address of the device network interface.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful registration, or error details on failure.
    func registerDevice(skuId: String, deviceId: String, macAddress: String) async -> ProcessResultData<Bool>
    
    /// Removes and unpairs an existing device from the current user's account.
    ///
    /// - Parameter deviceId: The 8-digit unique identifier of the device to be unpaired.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful removal, or error details on failure.
    func unpairDevice(deviceId: String) async -> ProcessResultData<Bool>
    
    /// Fetches the current list of registered devices belonging to the user.
    ///
    /// - Returns: A `ProcessResultData<[Device]>` containing the network payload on success, or error details on failure.
    func getDevices() async -> ProcessResultData<[Device]>
    
    /// Reassigns an existing device to a different room.
    ///
    /// - Parameters:
    ///   - deviceId: The 8-digit unique identifier of the device to be moved.
    ///   - roomId: The unique identifier of the destination room.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful reassignment, or error details on failure.
    func moveDevice(deviceId: String, roomId: String) async -> ProcessResultData<Bool>
}
