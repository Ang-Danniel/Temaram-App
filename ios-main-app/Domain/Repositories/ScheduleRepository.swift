//
//  ScheduleRepository.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

/// A contract defining the repository operations for managing IoT device automation schedules.
///
/// **When to use & Use Case:**
/// Use this protocol to interact with schedule-related features from your UseCases or ViewModels.
/// Returning `ProcessResultData<T>` encapsulates operational state, data payloads, error messages, and exceptions
/// directly within the return object, making unit testing and UI status handling straightforward.
protocol ScheduleRepository {
    
    /// Creates a new automation routine on the user's account.
    ///
    /// - Parameters:
    ///   - name: The user-defined name of the schedule (e.g., "Morning Routine").
    ///   - presetId: The unique identifier of the lighting/device preset to apply.
    ///   - startTime: The time the routine begins (e.g., "06:00").
    ///   - finishTime: The time the routine ends (e.g., "09:30").
    ///   - repeatPattern: A concatenated string representing active days (e.g., "SunMonTueWedThuFriSat").
    /// - Returns: A `ProcessResultData<String>` containing the newly generated `scheduleId` on success, or error details on failure.
    func createSchedule(name: String, presetId: String, startTime: String, finishTime: String, repeatPattern: String) async -> ProcessResultData<String>
    
    /// Retrieves the comprehensive details of a specific schedule.
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule.
    /// - Returns: A `ProcessResultData<ScheduleDetail>` containing the clean domain entity on success.
    func getScheduleDetail(scheduleId: String) async -> ProcessResultData<ScheduleDetail>
    
    /// Fetches the current list of active schedules belonging to the user.
    ///
    /// - Returns: A `ProcessResultData<[Schedule]>` containing an array of summary domain entities.
    func listSchedules() async -> ProcessResultData<[Schedule]>
    
    /// Updates an existing automation routine with modified parameters.
    ///
    /// - Parameters:
    ///   - scheduleId: The unique identifier of the schedule to update.
    ///   - scheduleData: Data for update scheule
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful modification, or error details on failure.
    func updateSchedule(scheduleId: String, scheduleData: ScheduleDetail) async -> ProcessResultData<Bool>
    
    /// Removes a specific schedule permanently from the user's account.
    ///
    /// - Parameter scheduleId: The unique identifier of the schedule to delete.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful deletion, or error details on failure.
    func deleteSchedule(scheduleId: String) async -> ProcessResultData<Bool>
}
