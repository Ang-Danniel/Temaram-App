//
//  CreateScheduleUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


//
//  CreateScheduleUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for creating a new automation routine schedule.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `CreateScheduleUseCase` encapsulates the single responsibility of executing
/// the schedule creation workflow. Injecting this interface into ViewModels adheres strictly to
/// the Interface Segregation Principle (ISP) and decouples presentation logic from repository implementations.
protocol CreateScheduleUseCase {
    
    /// Executes the schedule creation process after validating input parameters.
    ///
    /// - Parameters:
    ///   - name: The user-defined name of the schedule.
    ///   - presetId: The unique identifier of the preset to apply.
    ///   - startTime: The time the routine begins (e.g., "20:00").
    ///   - finishTime: The time the routine ends (e.g., "22:30").
    ///   - repeatPattern: A concatenated string representing active days (e.g., "SunMonTueWedThuFriSat").
    /// - Returns: A `ProcessResultData<String>` containing the newly generated `scheduleId` on success, or error details on failure.
    func execute(name: String, presetId: String, startTime: String, finishTime: String, repeatPattern: String) async -> ProcessResultData<String>
}

// MARK: - Implementation

/// The concrete implementation of `CreateScheduleUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts schedule creation requests from presentation components to perform client-side input validation
/// (trimming strings, verifying non-empty fields) before passing data to the repository layer.
/// Early validation protects the application against malformed payloads.
///
/// **Usage Example:**
/// ```swift
/// let createUseCase = CreateScheduleUseCaseImpl(repository: scheduleRepository)
/// let result = await createUseCase.execute(
///     name: "Morning Relaxation Routine",
///     presetId: "fcb172c6a0b3acec",
///     startTime: "20:00",
///     finishTime: "22:30",
///     repeatPattern: "SunMonTueWedThuFriSat"
/// )
///
/// if result.success, let scheduleId = result.data {
///     print("Schedule created with ID: \(scheduleId)")
/// }
/// ```
class CreateScheduleUseCaseImpl: CreateScheduleUseCase {
    
    /// The repository handling data persistence and remote schedule operations.
    private let repository: ScheduleRepository
    
    /// Initializes `CreateScheduleUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `ScheduleRepository` instance handling schedule data operations.
    init(repository: ScheduleRepository) {
        self.repository = repository
    }
    
    /// Validates input parameters and delegates the creation operation to `ScheduleRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and validates non-empty `name`.
    /// 2. Trims whitespace and validates non-empty `presetId`.
    /// 3. Trims whitespace and validates non-empty `startTime` & `finishTime`.
    /// 4. Trims whitespace and validates non-empty `repeatPattern`.
    /// 5. Forwards validated parameters to `repository.createSchedule`.
    func execute(name: String, presetId: String, startTime: String, finishTime: String, repeatPattern: String) async -> ProcessResultData<String> {
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Schedule name cannot be empty.")
        }
        
        let trimmedPresetId = presetId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPresetId.isEmpty else {
            return .errorObject(message: "Preset ID cannot be empty.")
        }
        
        let trimmedRepeatPattern = repeatPattern.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRepeatPattern.isEmpty else {
            return .errorObject(message: "Repeat pattern cannot be empty.")
        }
        
        return await repository.createSchedule(
            name: trimmedName,
            presetId: trimmedPresetId,
            startTime: startTime,
            finishTime: finishTime,
            repeatPattern: trimmedRepeatPattern
        )
    }
}
