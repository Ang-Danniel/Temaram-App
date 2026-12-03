//
//  ScheduleDataSource.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A contract defining the network operations for managing IoT Routine Schedules.
///
/// **Use Case:**
/// Use this protocol to execute network calls for creating, fetching, updating, or deleting user routines.
/// ViewModels or Repositories should depend on this protocol to facilitate easy mocking during Unit Testing.
protocol ScheduleDataSource {
    
    /// Creates a new routine schedule on the backend.
    ///
    /// - Parameter request: A `CreateScheduleRequest` object containing schedule details.
    /// - Returns: A `CreateScheduleResponseDTO` containing the newly assigned `scheduleId`.
    /// - Throws: An `HttpError` if validation fails or network drops.
    func createSchedule(request: CreateScheduleRequest) async throws -> CreateScheduleResponseDTO
    
    /// Retrieves the full details of a specific schedule.
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule.
    /// - Returns: A `ScheduleDetailDTO` object containing comprehensive schedule properties.
    /// - Throws: An `HttpError` if the schedule is not found or decoding fails.
    func getScheduleDetail(scheduleId: String) async throws -> ScheduleDetailDTO
    
    /// Retrieves the list of all active schedules belonging to the user.
    ///
    /// - Returns: A `ListScheduleDTO` object containing the total count and array of schedules.
    /// - Throws: An `HttpError` if decoding fails or the token is unauthorized.
    func listSchedules() async throws -> ListScheduleDTO
    
    /// Updates the properties of an existing schedule.
    ///
    /// - Parameters:
    ///   - scheduleId: The unique identifier of the schedule to update.
    ///   - request: An `UpdateScheduleRequest` containing the modified properties.
    /// - Throws: An `HttpError` if the update fails or the resource is missing.
    func updateSchedule(scheduleId: String, request: UpdateScheduleRequest) async throws
    
    /// Permanently deletes a schedule from the user's account.
    ///
    /// - Parameter scheduleId: The unique identifier of the schedule to delete.
    /// - Throws: An `HttpError` if deletion fails or network execution drops.
    func deleteSchedule(scheduleId: String) async throws
}

// MARK: - Implementation

/// The concrete implementation of `ScheduleDataSource` responsible for handling automation and routine schedule API calls.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, this class acts as the network coordinator for all `/schedule` endpoints.
/// It uses the `HttpRequest` helper to seamlessly inject the session's bearer token and execute HTTP commands.
///
/// **Usage Example:**
/// ```swift
/// let api = HttpRequest(baseUrl: "[https://api.example.com](https://api.example.com)", tokenManager: tokenManager)
/// let scheduleDataSource = ScheduleDataSourceImpl(api: api)
///
/// do {
///     let list = try await scheduleDataSource.listSchedules()
///     print("You have \(list.length) active schedules.")
/// } catch {
///     print("Network operation failed: \(error)")
/// }
/// ```
class ScheduleDataSourceImpl: ScheduleDataSource {
    
    /// The network helper used to execute HTTP requests.
    private let api: HttpRequest
    
    /// Initializes the `ScheduleDataSourceImpl` with an injected network helper.
    ///
    /// - Parameter api: An instance of `HttpRequest` configured with the base URL and active `TokenManager`.
    init(api: HttpRequest) {
        self.api = api
    }
    
    /// Creates a new routine schedule on the backend.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user taps "Save" on the Create Schedule screen. Transmits the desired
    /// time windows, selected preset, and repeat pattern to the API.
    ///
    /// - Parameter request: A `CreateScheduleRequest` DTO containing the configured routine data.
    /// - Returns: A `CreateScheduleResponseDTO` containing the new `scheduleId`.
    /// - Throws: An `HttpError` if the request body is malformed or the network execution fails.
    func createSchedule(request: CreateScheduleRequest) async throws -> CreateScheduleResponseDTO {
        let payload = try JSONEncoder().encode(request)

        let (rawData, statusCode) = try await api.post(
            endpoint: "/schedule",
            body: payload
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            let baseResponse = try decoder.decode(BaseResponse<CreateScheduleResponseDTO>.self, from: rawData)
            return baseResponse.data
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Retrieves the comprehensive details of a specific schedule.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user taps on a specific schedule card in the list to view or edit its full configuration.
    ///
    /// - Parameter scheduleId: The 8-character unique identifier string of the target schedule.
    /// - Returns: A `ScheduleDetailDTO` object containing the schedule's metadata.
    /// - Throws: An `HttpError` if the schedule does not exist or decoding fails.
    func getScheduleDetail(scheduleId: String) async throws -> ScheduleDetailDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/schedule/\(scheduleId)"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            let baseResponse = try decoder.decode(BaseResponse<ScheduleDetailDTO>.self, from: rawData)
            return baseResponse.data
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Retrieves the list of all active schedules belonging to the user.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user navigates to the "Routines" or "Schedules" tab to see all active automations.
    ///
    /// - Returns: A `ListScheduleDTO` structured object containing schedule quantities and summaries.
    /// - Throws: An `HttpError` if the session token is invalid or decoding fails.
    func listSchedules() async throws -> ListScheduleDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/schedule"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            let baseResponse = try decoder.decode(BaseResponse<ListScheduleDTO>.self, from: rawData)
            return baseResponse.data
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Updates the properties of an existing schedule by issuing a PUT request.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user modifies an existing schedule (e.g., changing the start time or repeat days)
    /// and taps "Save Changes".
    ///
    /// - Parameters:
    ///   - scheduleId: The 8-character unique identifier string of the schedule to modify.
    ///   - request: An `UpdateScheduleRequest` payload containing all updated properties.
    /// - Throws: An `HttpError` if the payload is invalid or network execution drops.
    func updateSchedule(scheduleId: String, request: UpdateScheduleRequest) async throws {
        let payload = try JSONEncoder().encode(request)

        // HttpRequest already logs the request and response.
        let (_, statusCode) = try await api.put(
            endpoint: "/schedule/\(scheduleId)",
            body: payload
        )

        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
    }
    
    /// Permanently deletes a schedule from the user's account by issuing a DELETE request.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user initiates a deletion from the schedule list (e.g., swipe-to-delete).
    ///
    /// - Parameter scheduleId: The 8-character unique identifier string of the schedule to delete.
    /// - Throws: An `HttpError` if the schedule is not found or unauthorized.
    func deleteSchedule(scheduleId: String) async throws {
        let (_, statusCode) = try await api.delete(
            endpoint: "/schedule/\(scheduleId)"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
    }
}
