//
//  ListSchedulesUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for retrieving all active routine schedules.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, this protocol defines the entry point for fetching
/// the current list of automation routines to populate the dashboard UI.
protocol ListSchedulesUseCase {
    
    /// Fetches the array of active schedules.
    ///
    /// - Returns: A `ProcessResultData<[Schedule]>` containing the domain entities on success.
    func execute() async -> ProcessResultData<[Schedule]>
}

// MARK: - Implementation

/// The concrete implementation of `ListSchedulesUseCase`.
///
/// **When to use & Use Case:**
/// Invoked when the schedules dashboard or routines tab loads. Since fetching schedules requires
/// no input parameters, it delegates the call directly to the repository layer.
class ListSchedulesUseCaseImpl: ListSchedulesUseCase {
    
    private let repository: ScheduleRepository
    
    /// Initializes `ListSchedulesUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `ScheduleRepository` instance handling schedule data operations.
    init(repository: ScheduleRepository) {
        self.repository = repository
    }
    
    func execute() async -> ProcessResultData<[Schedule]> {
        // No input parameters needed; delegate directly to repository
        return await repository.listSchedules()
    }
}
