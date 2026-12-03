//
//  ScheduleRepositoryImpl.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

/// Concrete implementation of the `ScheduleRepository` protocol orchestrating schedule management flows.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, `ScheduleRepositoryImpl` serves as the single source of truth for
/// routine schedule management. It coordinates between the remote API (`ScheduleDataSource`) and translates
/// raw DTOs into Domain Entities ready for presentation logic.
///
/// **Usage Example:**
/// ```swift
/// let api = HttpRequest(baseUrl: "[https://api.example.com](https://api.example.com)", tokenManager: tokenManager)
/// let dataSource = ScheduleDataSourceImpl(api: api)
/// let scheduleRepository = ScheduleRepositoryImpl(dataSource: dataSource)
///
/// let result = await scheduleRepository.listSchedules()
/// if result.success, let schedules = result.data {
///     print("Fetched \(schedules.count) schedules.")
/// }
/// ```
class ScheduleRepositoryImpl: ScheduleRepository {
    
    /// Remote data source responsible for executing HTTP network calls for schedule endpoints.
    private let dataSource: ScheduleDataSource
    
    /// Initializes `ScheduleRepositoryImpl` with its required data source dependency.
    ///
    /// - Parameter dataSource: The remote data source handling schedule network API calls.
    init(dataSource: ScheduleDataSource) {
        self.dataSource = dataSource
    }
    
    /// Creates a new automation routine on the user's account.
    ///
    /// **Execution Flow:**
    /// 1. Constructs a `CreateScheduleRequest` DTO payload from user inputs.
    /// 2. Invokes `ScheduleDataSource.createSchedule` to persist the configuration on the backend API.
    /// 3. Extracts the new `scheduleId` from the response DTO.
    /// 4. Wraps results or caught errors into a `ProcessResultData<String>` object.
    ///
    /// - Parameters:
    ///   - name: The user-defined name of the schedule.
    ///   - presetId: The unique identifier of the preset to apply.
    ///   - startTime: The time the routine begins.
    ///   - finishTime: The time the routine ends.
    ///   - repeatPattern: A string representing active days.
    /// - Returns: A `ProcessResultData<String>` indicating operation status, the new `scheduleId`, and localized messages.
    func createSchedule(name: String, presetId: String, startTime: String, finishTime: String, repeatPattern: String) async -> ProcessResultData<String> {
        do {
            // Step 1: Create request DTO payload
            let request = CreateScheduleRequest(
                name: name,
                presetId: presetId,
                startTime: startTime,
                finishTime: finishTime,
                repeatPattern: repeatPattern
            )
            
            // Step 2: Perform network request via data source
            let response = try await dataSource.createSchedule(request: request)
            
            // Step 3 & 4: Return successful result wrapper
            return ProcessResultData(
                message: "Schedule created successfully.",
                success: true,
                data: response.scheduleId
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to create schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse the server response.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while creating the schedule.",
                exception: error
            )
        }
    }
    
    /// Retrieves the comprehensive details of a specific schedule.
    ///
    /// **Execution Flow:**
    /// 1. Invokes `ScheduleDataSource.getScheduleDetail` using the provided `scheduleId`.
    /// 2. Maps the returned `ScheduleDetailDTO` into a clean `ScheduleDetail` domain entity using `.toEntity()`.
    /// 3. Wraps the entity or caught errors inside `ProcessResultData<ScheduleDetail>`.
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule.
    /// - Returns: A `ProcessResultData<ScheduleDetail>` indicating operation status and payload.
    func getScheduleDetail(scheduleId: String) async -> ProcessResultData<ScheduleDetail> {
        do {
            // Step 1 & 2: Fetch and map to domain entity
            var responseDTO = try await dataSource.getScheduleDetail(scheduleId: scheduleId)
            // The server sends `id`, but fall back to the requested one so
            // Edit and Delete never hit a made-up id.
            if responseDTO.id?.isEmpty ?? true {
                responseDTO.setId(id: scheduleId)
            }
            
            // Step 3: Return successful result wrapper
            return ProcessResultData(
                message: "Schedule details retrieved successfully.",
                success: true,
                data: responseDTO.toEntity()
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to retrieve schedule details (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse schedule data from server.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while fetching schedule details.",
                exception: error
            )
        }
    }
    
    /// Fetches the current list of active schedules belonging to the user.
    ///
    /// **Execution Flow:**
    /// 1. Invokes `ScheduleDataSource.listSchedules` to pull the raw schedules array.
    /// 2. Maps the `schedules` property array of the DTO into an array of clean `Schedule` entities.
    /// 3. Wraps the mapped array or caught errors inside `ProcessResultData<[Schedule]>`.
    ///
    /// - Returns: A `ProcessResultData<[Schedule]>` containing the domain entities on success.
    func listSchedules() async -> ProcessResultData<[Schedule]> {
        do {
            // Step 1: Perform network request via data source
            let responseDTO = try await dataSource.listSchedules()
            
            // Step 2 & 3: Map collection and return successful result wrapper
            return ProcessResultData(
                message: "Schedules retrieved successfully.",
                success: true,
                data: responseDTO.schedules.map { $0.toEntity() }
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to retrieve schedules (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse schedules list from server.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while fetching the schedules list.",
                exception: error
            )
        }
    }
    
    /// Updates an existing automation routine with modified parameters.
    ///
    /// **Execution Flow:**
    /// 1. Constructs an `UpdateScheduleRequest` DTO containing the modified properties.
    /// 2. Invokes `ScheduleDataSource.updateSchedule` to issue a PUT request.
    /// 3. Wraps execution state or caught errors via `ProcessResultData<Bool>`.
    ///
    /// - Parameters:
    ///   - scheduleId: The unique identifier of the schedule to update.
    ///   - name: The updated schedule name.
    ///   - presetId: The updated preset identifier.
    ///   - startTime: The updated start time.
    ///   - finishTime: The updated finish time.
    ///   - repeatPattern: The updated active days string.
    ///   - createdAt: The original creation timestamp.
    ///   - updatedAt: The timestamp string of this current update.
    /// - Returns: A `ProcessResultData<Bool>` indicating operation status.
    func updateSchedule(
        scheduleId: String,
        scheduleData: ScheduleDetail
    ) async -> ProcessResultData<Bool> {
        do {
            // Step 1: Create request DTO payload
            let request = UpdateScheduleRequest(
                name: scheduleData.name,
                presetId: scheduleData.presetId,
                startTime: scheduleData.startTime.toHHmm,
                finishTime: scheduleData.finishTime.toHHmm,
                repeatPattern: scheduleData.repeatPattern
            )
            
            // Step 2: Perform network request
            try await dataSource.updateSchedule(scheduleId: scheduleId, request: request)
            
            // Step 3: Return successful result wrapper
            return ProcessResultData(
                message: "Schedule updated successfully.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to update schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse data format from server.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while updating the schedule.",
                exception: error
            )
        }
    }
    
    /// Removes a specific schedule permanently from the user's account.
    ///
    /// **Execution Flow:**
    /// 1. Invokes `ScheduleDataSource.deleteSchedule` to execute a DELETE request.
    /// 2. Wraps execution state or caught errors via `ProcessResultData<Bool>`.
    ///
    /// - Parameter scheduleId: The unique identifier of the schedule to delete.
    /// - Returns: A `ProcessResultData<Bool>` indicating operation status.
    func deleteSchedule(scheduleId: String) async -> ProcessResultData<Bool> {
        do {
            // Step 1: Perform network request
            try await dataSource.deleteSchedule(scheduleId: scheduleId)
            
            // Step 2: Return successful result wrapper
            return ProcessResultData(
                message: "Schedule deleted successfully.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to delete schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse data format from server.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while deleting the schedule.",
                exception: error
            )
        }
    }
}
