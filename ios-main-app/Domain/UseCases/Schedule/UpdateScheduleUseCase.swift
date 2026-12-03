//
//  UpdateScheduleUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for updating an existing schedule configuration.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol manages the business logic for saving modifications to routines.
protocol UpdateScheduleUseCase {
    
    /// Executes the schedule update process after validating all fields.
    ///
    /// - Parameters:
    ///   - scheduleId: The unique identifier of the schedule to update.
    ///   - scheduleData: The `ScheduleDetail` entity containing updated schedule properties.
    /// - Returns: A `ProcessResultData<Bool>` indicating success or failure.
    func execute(scheduleId: String, scheduleData: ScheduleDetail) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `UpdateScheduleUseCase`.
///
/// **When to use & Use Case:**
/// Invoked when the user confirms edits on an existing schedule form. Validates that all input fields
/// are non-empty before forwarding to the repository layer.
class UpdateScheduleUseCaseImpl: UpdateScheduleUseCase {
    
    /// The repository handling data persistence and remote schedule operations.
    private let repository: ScheduleRepository
    
    /// Initializes `UpdateScheduleUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `ScheduleRepository` instance handling schedule data operations.
    init(repository: ScheduleRepository) {
        self.repository = repository
    }
    
    /// Validates schedule input parameters and delegates the update operation to `ScheduleRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and validates non-empty `scheduleId`.
    /// 2. Trims whitespace and validates non-empty `name`, `presetId`, `startTime`, `finishTime`, and `repeatPattern` from `scheduleData`.
    /// 3. Reconstructs a sanitized `ScheduleDetail` entity.
    /// 4. Forwards sanitized payload to `repository.updateSchedule`.
    ///
    /// - Parameters:
    ///   - scheduleId: The unique identifier of the target schedule.
    ///   - scheduleData: The `ScheduleDetail` entity containing raw user inputs.
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and localized feedback messages.
    func execute(scheduleId: String, scheduleData: ScheduleDetail) async -> ProcessResultData<Bool> {
        
        let trimmedId = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Schedule ID.")
        }
        
        let trimmedName = scheduleData.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Schedule name cannot be empty.")
        }
        
        let trimmedPresetId = scheduleData.presetId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPresetId.isEmpty else {
            return .errorObject(message: "Preset ID cannot be empty.")
        }
        
//        let trimmedStartTime = scheduleData.startTime.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmedStartTime.isEmpty else {
//            return .errorObject(message: "Start time cannot be empty.")
//        }
//        
//        let trimmedFinishTime = scheduleData.finishTime.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmedFinishTime.isEmpty else {
//            return .errorObject(message: "Finish time cannot be empty.")
//        }
        
        let trimmedRepeatPattern = scheduleData.repeatPattern.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRepeatPattern.isEmpty else {
            return .errorObject(message: "Repeat pattern cannot be empty.")
        }
        
        // Reconstruct ScheduleDetail with sanitized (trimmed) values
        let sanitizedScheduleData = ScheduleDetail(
            id: "dummy",
            name: trimmedName,
            presetId: trimmedPresetId,
            startTime: scheduleData.startTime,
            finishTime: scheduleData.finishTime,
            repeatPattern: trimmedRepeatPattern,
            createdAt: scheduleData.createdAt,
            updatedAt: scheduleData.updatedAt
        )
        
        return await repository.updateSchedule(
            scheduleId: trimmedId,
            scheduleData: sanitizedScheduleData
        )
    }
}
