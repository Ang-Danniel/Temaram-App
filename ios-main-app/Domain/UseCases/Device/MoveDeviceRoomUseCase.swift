//
//  MoveDeviceToRoomUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for reassigning an IoT hardware device to a different room.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol abstracts the logic of modifying
/// a device's spatial organization within the smart home setup.
protocol MoveDeviceRoomUseCase {
    
    /// Executes the room reassignment process.
    ///
    /// - Parameters:
    ///   - deviceId: The unique identifier of the device being moved.
    ///   - roomId: The unique identifier of the destination room.
    /// - Returns: A `ProcessResultData<Bool>` indicating the update outcome.
    func execute(deviceId: String, roomId: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `MoveDeviceRoomUseCase`.
///
/// **When to use & Use Case:**
/// Used when the user selects a new room for a specific device from the settings screen.
/// It validates both identifiers before sending the mutation request.
class MoveDeviceRoomUseCaseImpl: MoveDeviceRoomUseCase {
    
    private let repository: DeviceRepository
    
    /// Initializes `MoveDeviceUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `DeviceRepository` instance handling device data operations.
    init(repository: DeviceRepository) {
        self.repository = repository
    }
    
    func execute(deviceId: String, roomId: String) async -> ProcessResultData<Bool> {
        let trimmedDeviceId = deviceId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDeviceId.isEmpty else {
            return .errorObject(message: "Invalid Device ID.")
        }
        
        let trimmedRoomId = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRoomId.isEmpty else {
            return .errorObject(message: "Destination Room ID cannot be empty.")
        }
        
        return await repository.moveDevice(deviceId: trimmedDeviceId, roomId: trimmedRoomId)
    }
}
