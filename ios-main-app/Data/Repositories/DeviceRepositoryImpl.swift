//
//  DeviceRepositoryImpl.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

/// Concrete implementation of the `DeviceRepository` protocol orchestrating device management flows.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, `DeviceRepositoryImpl` coordinates operations between the application's
/// domain logic and the remote API (`DeviceDataSource`). It catches raw exceptions, handles localized error parsing,
/// and wraps the outcomes securely within `ProcessResultData`.
///
/// **Usage Example:**
/// ```swift
/// let dataSource = DeviceDataSourceImpl(api: apiClient)
/// let deviceRepository = DeviceRepositoryImpl(dataSource: dataSource)
///
/// let result = await deviceRepository.getDevices()
/// if result.success, let list = result.data {
///     print("You have \(list.length) active devices.")
/// }
/// ```
class DeviceRepositoryImpl: DeviceRepository {
    
    /// Remote data source responsible for executing HTTP network calls for IoT device endpoints.
    private let dataSource: DeviceDataSource
    
    /// Initializes `DeviceRepositoryImpl` with its required data source dependency.
    ///
    /// - Parameter dataSource: The remote data source handling network API calls.
    init(dataSource: DeviceDataSource) {
        self.dataSource = dataSource
    }
    
    /// Registers a newly paired device to the current user's account.
    ///
    /// **Execution Flow:**
    /// 1. Constructs a `RegisterDeviceRequest` DTO payload from raw device metrics.
    /// 2. Invokes `DeviceDataSource.registerDevice` to persist mapping on the backend.
    /// 3. Wraps results or caught HTTP exceptions into a `ProcessResultData<Bool>` struct.
    ///
    /// - Parameters:
    ///   - skuId: The 12-digit Stock Keeping Unit Identifier.
    ///   - deviceId: The 8-digit unique identifier of the hardware device.
    ///   - macAddress: The MAC address of the device network interface.
    /// - Returns: A `ProcessResultData<Bool>` indicating operation status and localized messages.
    func registerDevice(skuId: String, deviceId: String, macAddress: String) async -> ProcessResultData<Bool> {
        do {
            let request = RegisterDeviceRequest(skuId: skuId, deviceId: deviceId, macAddress: macAddress)
            
            try await dataSource.registerDevice(request: request)
            
            return ProcessResultData(
                message: "Device registered successfully.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Failed to register device. Server responded with status code \(statusCode).",
                    exception: httpError
                )
            default:
                return .errorObject(
                    message: "A network error occurred while registering the device.",
                    exception: httpError
                )
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred: \(error.localizedDescription)",
                exception: error
            )
        }
    }
    
    /// Removes and unpairs an existing device from the current user's account.
    ///
    /// **Execution Flow:**
    /// 1. Invokes `DeviceDataSource.unpairDevice` to issue a DELETE network request.
    /// 2. Returns a success boolean inside `ProcessResultData` or catches network exceptions.
    ///
    /// - Parameter deviceId: The 8-digit unique identifier of the device to be unpaired.
    /// - Returns: A `ProcessResultData<Bool>` confirming removal or surfacing error details.
    func unpairDevice(deviceId: String) async -> ProcessResultData<Bool> {
        do {
            try await dataSource.unpairDevice(deviceId: deviceId)
            
            return ProcessResultData(
                message: "Device unpaired successfully.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Failed to unpair device. Server responded with status code \(statusCode).",
                    exception: httpError
                )
            default:
                return .errorObject(
                    message: "A network error occurred while unpairing the device.",
                    exception: httpError
                )
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred: \(error.localizedDescription)",
                exception: error
            )
        }
    }
    
    /// Fetches the current list of registered devices belonging to the user.
    ///
    /// **Execution Flow:**
    /// 1. Invokes `DeviceDataSource.getDevices` to retrieve the device array payload.
    /// 2. Maps the returned `DeviceListResponse` directly into the `data` field of `ProcessResultData`.
    /// 3. Safely catches any decoding or network errors and exposes them to the UI layer.
    ///
    /// - Returns: A `ProcessResultData<DeviceListResponse>` containing the retrieved devices array.
    func getDevices() async -> ProcessResultData<[Device]> {
        do {
            let response = try await dataSource.getDevices()
            
            return ProcessResultData(
                message: "Devices retrieved successfully.",
                success: true,
                data: response.devices.map { $0.toEntity() }
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .decodingError:
                return .errorObject(
                    message: "Failed to parse the device list data from the server.",
                    exception: httpError
                )
            case .unauthorized:
                return .errorObject(
                    message: "Session expired. Please log in again to view your devices.",
                    exception: httpError
                )
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Failed to load devices (Error code: \(statusCode)).",
                    exception: httpError
                )
            default:
                return .errorObject(
                    message: "A network error occurred while fetching your devices.",
                    exception: httpError
                )
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred: \(error.localizedDescription)",
                exception: error
            )
        }
    }
    
    /// Reassigns an existing device to a different room.
    ///
    /// **Execution Flow:**
    /// 1. Constructs a `MoveDeviceRequest` DTO containing the destination room identifier.
    /// 2. Invokes `DeviceDataSource.moveDevice` to execute a PUT network request.
    /// 3. Returns execution state via `ProcessResultData<Bool>`.
    ///
    /// - Parameters:
    ///   - deviceId: The 8-digit unique identifier of the device to be moved.
    ///   - roomId: The unique identifier of the destination room.
    /// - Returns: A `ProcessResultData<Bool>` confirming relocation or surfacing error details.
    func moveDevice(deviceId: String, roomId: String) async -> ProcessResultData<Bool> {
        do {
            let request = MoveDeviceRequest(roomId: roomId)
            
            try await dataSource.moveDevice(deviceId: deviceId, request: request)
            
            return ProcessResultData(
                message: "Device moved to the new room successfully.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Failed to move device. Server responded with status code \(statusCode).",
                    exception: httpError
                )
            default:
                return .errorObject(
                    message: "A network error occurred while updating the device location.",
                    exception: httpError
                )
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred: \(error.localizedDescription)",
                exception: error
            )
        }
    }
}
