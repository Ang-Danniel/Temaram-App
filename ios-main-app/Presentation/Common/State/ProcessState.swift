//
//  ProcessState.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//


//
//  ProcessState.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

// MARK: - Process State

/// A generic state representation for asynchronous operations, workflows, or network requests across the application.
///
/// **Architectural Role:**
/// Used within the Presentation layer (ViewModels or Controllers) to provide a reactive state that the View can observe.
/// It eliminates the need for multiple boolean flags (e.g., `isLoading`, `isError`, `isSuccess`) by consolidating
/// the operation's lifecycle into a single, mutually exclusive state machine.
///
/// **Usage:**
/// - For operations that do not return a payload, use `ProcessState<Void>`.
/// - For operations that return data, use `ProcessState<YourModel>`.
enum ProcessState<T> {
    /// The initial state before any interaction or network request has begun.
    ///
    /// **UI Implication:** Display the default user interface, such as an empty form or an active submit button.
    case idle
    
    /// The state indicating an asynchronous process is currently underway.
    ///
    /// **UI Implication:** Render loading indicators (e.g., `ProgressView`), disable interactive elements,
    /// or show skeleton loading screens to prevent duplicate submissions.
    case loading
    
    /// The state indicating the operation completed successfully.
    ///
    /// - Parameter data: The payload returned by the operation, constrained by the generic type `T`.
    ///
    /// **UI Implication:** Navigate to the next screen, dismiss the current modal, or render the fetched data.
    case success(data: T)
    
    /// The state indicating the operation failed due to a network error, validation failure, or server rejection.
    ///
    /// - Parameter message: A localized, user-friendly error message suitable for UI display.
    ///
    /// **UI Implication:** Present an Alert, a Toast, or inline error text to inform the user of the failure.
    case failure(message: String)
}

// MARK: - Conditional Conformance

/// Automatically synthesizes `Equatable` conformance for `ProcessState` when its generic payload `T` is also `Equatable`.
/// This allows direct state comparisons, such as: `if processState == .loading { ... }`.
extension ProcessState: Equatable where T: Equatable {}

// MARK: - Support for Void (No Payload Action)

extension ProcessState where T == Void {
    
    /// A convenience static property to initialize a successful state without manually passing an empty tuple.
    ///
    /// **Example Usage:**
    /// ```swift
    /// self.processState = .success
    /// ```
    static var success: ProcessState<Void> {
        return .success(data: ())
    }
    
    /// Manual `Equatable` implementation for `ProcessState<Void>`.
    ///
    /// **Reasoning:** Swift's built-in `Void` (which is an empty tuple `()`) does not conform to `Equatable`.
    /// By providing this custom operator, we restore the ability to use `==` on `ProcessState<Void>`.
    static func == (lhs: ProcessState<Void>, rhs: ProcessState<Void>) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.success, .success):
            return true
        case let (.failure(lhsMessage), .failure(rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}