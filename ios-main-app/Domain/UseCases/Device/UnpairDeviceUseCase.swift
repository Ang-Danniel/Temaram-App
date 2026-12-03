//
//  UnpairDeviceUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for removing an existing IoT hardware device from the user's account.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol isolates the device unpairing logic,
/// providing a clean interface for ViewModels to trigger device deletion.
protocol UnpairDeviceUseCase {
    
    /// Executes the device unpairing process after validating the target identifier.
    ///
    /// - Parameter deviceId: The unique identifier of the device to be removed.
    /// - Returns: A `ProcessResultData<Bool>` indicating the deletion outcome.
    func execute(deviceId: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `UnpairDeviceUseCase`.
///
/// **When to use & Use Case:**
/// Called when the user initiates a device removal action (e.g., swiping to delete or factory resetting).
/// It ensures the provided `deviceId` is valid before hitting the network layer.
class UnpairDeviceUseCaseImpl: UnpairDeviceUseCase {
    
    private let repository: DeviceRepository
    
    /// Initializes `UnpairDeviceUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `DeviceRepository` instance handling device data operations.
    init(repository: DeviceRepository) {
        self.repository = repository
    }
    
    func execute(deviceId: String) async -> ProcessResultData<Bool> {
        let trimmedDeviceId = deviceId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDeviceId.isEmpty else {
            return .errorObject(message: "Invalid Device ID for unpairing.")
        }
        
        return await repository.unpairDevice(deviceId: trimmedDeviceId)
    }
}
