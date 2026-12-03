//
//  DeleteScheduleUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for deleting an automation routine schedule.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol encapsulates the logic for permanently removing routines.
protocol DeleteScheduleUseCase {
    
    /// Executes the deletion process after validating the schedule identifier.
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule to delete.
    /// - Returns: A `ProcessResultData<Bool>` indicating the deletion outcome.
    func execute(scheduleId: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `DeleteScheduleUseCase`.
///
/// **When to use & Use Case:**
/// Triggered when the user initiates a deletion action (e.g., swipe-to-delete on a schedule row).
class DeleteScheduleUseCaseImpl: DeleteScheduleUseCase {
    
    private let repository: ScheduleRepository
    
    /// Initializes `DeleteScheduleUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `ScheduleRepository` instance handling schedule data operations.
    init(repository: ScheduleRepository) {
        self.repository = repository
    }
    
    func execute(scheduleId: String) async -> ProcessResultData<Bool> {
        let trimmedId = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Schedule ID for deletion.")
        }
        
        return await repository.deleteSchedule(scheduleId: trimmedId)
    }
}
