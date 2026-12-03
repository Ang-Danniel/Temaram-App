//
//  GetScheduleDetailUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for fetching comprehensive details of a specific schedule.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol abstracts the logic of retrieving detailed schedule properties
/// for editing or inspection views.
protocol GetScheduleDetailUseCase {
    
    /// Executes the detail retrieval process after validating the schedule identifier.
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule.
    /// - Returns: A `ProcessResultData<ScheduleDetail>` containing the clean domain entity on success.
    func execute(scheduleId: String) async -> ProcessResultData<ScheduleDetail>
}

// MARK: - Implementation

/// The concrete implementation of `GetScheduleDetailUseCase`.
///
/// **When to use & Use Case:**
/// Called when a user selects a specific schedule card from the list to view its properties or populate an edit form.
class GetScheduleDetailUseCaseImpl: GetScheduleDetailUseCase {
    
    private let repository: ScheduleRepository
    
    /// Initializes `GetScheduleDetailUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `ScheduleRepository` instance handling schedule data operations.
    init(repository: ScheduleRepository) {
        self.repository = repository
    }
    
    func execute(scheduleId: String) async -> ProcessResultData<ScheduleDetail> {
        let trimmedId = scheduleId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Schedule ID.")
        }
        
        return await repository.getScheduleDetail(scheduleId: trimmedId)
    }
}
