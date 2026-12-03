//
//  RegisterNewDeviceUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for registering a new IoT hardware device.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `RegisterDeviceUseCase` encapsulates the single responsibility of executing
/// the device registration workflow. Injecting this interface into ViewModels adheres strictly to
/// the Interface Segregation Principle (ISP) and decouples presentation logic from repository implementations.
protocol RegisterNewDeviceUseCase {
    
    /// Executes the device registration process after validating hardware parameters.
    ///
    /// - Parameters:
    ///   - skuId: The 12-digit Stock Keeping Unit Identifier.
    ///   - deviceId: The 8-digit unique identifier of the hardware device.
    ///   - macAddress: The MAC address of the device network interface.
    /// - Returns: A `ProcessResultData<Bool>` indicating validation or registration outcome.
    func execute(skuId: String, deviceId: String, macAddress: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `RegisterDeviceUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts device registration requests from presentation components to perform client-side input validation
/// (trimming strings, verifying non-empty hardware payload) before passing data to the repository layer.
/// Early validation protects the application against malformed payloads.
///
/// **Usage Example:**
/// ```swift
/// let registerDeviceUseCase = RegisterDeviceUseCaseImpl(repository: deviceRepository)
/// let result = await registerDeviceUseCase.execute(
///     skuId: "2026wd777001",
///     deviceId: "00000002",
///     macAddress: "21:f2:a4:6f:01:04"
/// )
///
/// if result.success {
///     print("Device paired successfully!")
/// }
/// ```
class RegisterNewDeviceUseCaseImpl: RegisterNewDeviceUseCase {
    
    /// The repository handling data persistence and remote device operations.
    private let repository: DeviceRepository
    
    /// Initializes `RegisterDeviceUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `DeviceRepository` instance handling device data operations.
    init(repository: DeviceRepository) {
        self.repository = repository
    }
    
    /// Validates device parameter inputs and delegates the registration operation to `DeviceRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and validates non-empty `skuId`.
    /// 2. Trims whitespace and validates non-empty `deviceId`.
    /// 3. Trims whitespace and validates non-empty `macAddress`.
    /// 4. Forwards validated credentials to `repository.registerDevice`.
    ///
    /// - Parameters:
    ///   - skuId: The raw SKU Identifier string provided by the device.
    ///   - deviceId: The raw device identifier string.
    ///   - macAddress: The raw MAC address string.
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and localized feedback messages.
    func execute(skuId: String, deviceId: String, macAddress: String) async -> ProcessResultData<Bool> {
        
        let trimmedSkuId = skuId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSkuId.isEmpty else {
            return .errorObject(message: "SKU ID cannot be empty.")
        }
        
        let trimmedDeviceId = deviceId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDeviceId.isEmpty else {
            return .errorObject(message: "Device ID cannot be empty.")
        }
        
        let trimmedMacAddress = macAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMacAddress.isEmpty else {
            return .errorObject(message: "MAC Address cannot be empty.")
        }
        
        return await repository.registerDevice(
            skuId: trimmedSkuId,
            deviceId: trimmedDeviceId,
            macAddress: trimmedMacAddress
        )
    }
}
