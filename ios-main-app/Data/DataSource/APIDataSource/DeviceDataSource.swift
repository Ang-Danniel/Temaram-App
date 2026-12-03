//
//  DeviceDataSource.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A contract defining the network operations for managing IoT devices.
///
/// **Use Case:**
/// Use this protocol to execute network calls for registering, fetching, updating, or deleting hardware devices.
/// ViewModels or Repositories should depend on this protocol to facilitate easy mocking during Unit Testing.
protocol DeviceDataSource {
    
    /// Registers a newly paired device to the current user's account.
    ///
    /// **When it happens & Use Case:**
    /// Triggered after the mobile app successfully discovers and provisions a new IoT hardware device
    /// over the local network (e.g., via Bluetooth or Matter protocol) and needs to link it to the backend.
    ///
    /// - Parameter request: A `RegisterDeviceRequest` object containing `skuId`, `deviceId`, and `macAddress`.
    /// - Throws: An `HttpError` if validation fails or network execution drops.
    func registerDevice(request: RegisterDeviceRequest) async throws
    
    /// Removes a paired device from the current user's account.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user deletes a device from their dashboard or performs a factory reset.
    ///
    /// - Parameter deviceId: The unique 8-digit identifier of the device to be deleted.
    /// - Throws: An `HttpError` if the device is not found, unauthorized, or network execution drops.
    func unpairDevice(deviceId: String) async throws
    
    /// Retrieves the list of all active devices currently paired to the user's account.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user navigates to the main Home or Devices tab to view their smart home status.
    ///
    /// - Returns: A `DeviceListResponse` object containing the total count and array of devices.
    /// - Throws: An `HttpError` if the token is invalid or network execution fails.
    func getDevices() async throws -> DeviceListResponse
    
    /// Reassigns an existing device to a new room layout.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user edits a device's settings to move it from one room (e.g., "Living Room")
    /// to another (e.g., "Bedroom").
    ///
    /// - Parameters:
    ///   - deviceId: The unique 8-digit identifier of the device to be moved.
    ///   - request: A `MoveDeviceRequest` object containing the destination `roomId`.
    /// - Throws: An `HttpError` if the room/device is not found, or network execution drops.
    func moveDevice(deviceId: String, request: MoveDeviceRequest) async throws
}

// MARK: - Implementation

/// The concrete implementation of `DeviceDataSource` responsible for handling IoT device API calls.
///
/// **When to use & Use Case:**
/// Use this class to execute all network endpoints related to device management. It relies on the `HttpRequest`
/// helper to perform authenticated network calls (automatically injecting the bearer token for authorized routes).
///
/// **Usage Example:**
/// ```swift
/// let api = HttpRequest(baseUrl: "[https://api.example.com](https://api.example.com)", tokenManager: tokenManager)
/// let deviceDataSource = DeviceDataSourceImpl(api: api)
///
/// do {
///     let deviceList = try await deviceDataSource.getDevices()
///     print("Fetched \(deviceList.length) devices successfully.")
/// } catch {
///     print("Failed to fetch devices: \(error)")
/// }
/// ```
class DeviceDataSourceImpl: DeviceDataSource {
    
    /// The network helper used to execute HTTP requests.
    private let api: HttpRequest
    
    /// Initializes the `DeviceDataSourceImpl` with an injected network helper.
    ///
    /// - Parameter api: An instance of `HttpRequest` configured with the base URL and active `TokenManager`.
    init(api: HttpRequest) {
        self.api = api
    }
    
    /// Registers a newly paired device to the current user's account via the backend API.
    ///
    /// **When it happens & Use Case:**
    /// Triggered after the iOS app successfully provisions a new IoT hardware device locally
    /// and needs to register its metadata (`skuId`, `deviceId`, `macAddress`) to the user's cloud account.
    ///
    /// - Parameter request: A `RegisterDeviceRequest` payload containing device specifications.
    /// - Throws: An `HttpError` if the payload is malformed, device exists, or network execution drops.
    func registerDevice(request: RegisterDeviceRequest) async throws {
        let payload = try JSONEncoder().encode(request)
        
        let (_, statusCode) = try await api.post(
            endpoint: "/devices/register",
            body: payload
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
    }
    
    /// Removes a paired device from the current user's account by issuing a DELETE request.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user initiates a device removal or factory reset action from the application interface.
    ///
    /// - Parameter deviceId: The 8-digit unique identifier string of the target device.
    /// - Throws: An `HttpError` if the device cannot be found, is unauthorized, or network execution fails.
    func unpairDevice(deviceId: String) async throws {
        let (_, statusCode) = try await api.delete(
            endpoint: "/devices/\(deviceId)"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
    }
    
    /// Retrieves the comprehensive list of all IoT devices currently bound to the user's account.
    ///
    /// **When it happens & Use Case:**
    /// Triggered during application launch or when navigating to the Home dashboard to render active smart devices.
    ///
    /// - Returns: A `DeviceListResponse` structured object containing device quantities and details.
    /// - Throws: An `HttpError` if session token is invalid, decoding fails, or network execution drops.
    func getDevices() async throws -> DeviceListResponse {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/devices"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            // Decodes the standard JSON envelope { error, message, data: { length, devices: [...] } }
            let baseResponse = try decoder.decode(BaseResponse<DeviceListResponse>.self, from: rawData)
            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Reassigns an existing device to a new room by issuing a PUT request.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user updates device settings to move it across spatial environments (e.g., Bedroom to Kitchen).
    ///
    /// - Parameters:
    ///   - deviceId: The 8-digit unique identifier string of the target device.
    ///   - request: A `MoveDeviceRequest` payload containing the destination `roomId`.
    /// - Throws: An `HttpError` if the room identifier is invalid, or network execution drops.
    func moveDevice(deviceId: String, request: MoveDeviceRequest) async throws {
        let payload = try JSONEncoder().encode(request)
        
        let (_, statusCode) = try await api.put(
            endpoint: "/devices/\(deviceId)/move",
            body: payload
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
    }
}
