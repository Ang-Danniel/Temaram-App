//
//  ListDevicesUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for retrieving the user's List paired IoT devices.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol defines the entry point for fetching
/// the current state of smart home devices to populate the UI.
protocol ListDevicesUseCase {
    
    /// Fetches the array of paired devices.
    ///
    /// - Returns: A `ProcessResultData<[Device]>` containing the domain entities on success.
    func execute() async -> ProcessResultData<[Device]>
}

// MARK: - Implementation

/// The concrete implementation of `ListDevicesUseCase`.
///
/// **When to use & Use Case:**
/// Invoked when the dashboard or device list screen loads. Since fetching devices requires
/// no input parameters, it simply delegates the call directly to the repository layer.
class ListDevicesUseCaseImpl: ListDevicesUseCase {
    
    private let repository: DeviceRepository
    
    /// Initializes `GetDevicesUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `DeviceRepository` instance handling device data operations.
    init(repository: DeviceRepository) {
        self.repository = repository
    }
    
    func execute() async -> ProcessResultData<[Device]> {
        // No input validation required; forward directly to repository
        return await repository.getDevices()
    }
}
