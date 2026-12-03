//
//  LogoutUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for securely terminating a user's session and clearing local app state.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `LogoutUseCase` encapsulates the complete logout workflow.
/// Injecting this single-responsibility interface into ViewModels adheres to the Interface Segregation
/// Principle (ISP) and decouples UI controls from the underlying repository data layer.
protocol LogoutUseCase {
    
    /// Executes the complete logout process asynchronously.
    ///
    /// - Returns: A `ProcessResultData<Bool>` confirming session cleanup and operation status.
    func execute() async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `LogoutUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts logout requests triggered from presentation components to orchestrate session termination.
/// Isolating this operation into a Use Case provides a single centralized entry point to execute
/// additional teardown tasks (e.g., clearing local disk caches, unsubscribing push notification tokens,
/// resetting user preferences, logging analytics events) without cluttering the ViewModel layer.
///
/// **Usage Example:**
/// ```swift
/// let logoutUseCase = LogoutUseCaseImpl(repository: authRepository)
/// let result = await logoutUseCase.execute()
///
/// if result.success {
///     print("Logged out successfully:", result.message)
/// } else {
///     print("Logout failed:", result.message)
/// }
/// ```
class LogoutUseCaseImpl: LogoutUseCase {
    
    /// The repository handling data persistence and session state operations.
    private let repository: AuthRepository
    
    /// Initializes `LogoutUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `AuthRepository` instance handling session cleanup.
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    /// Executes the logout sequence by delegating session invalidation to `AuthRepository`.
    ///
    /// **Execution Steps:**
    /// 1. Calls `repository.logout()` to invalidate active memory tokens via `TokenManager`.
    /// 2. Performs additional domain cleanup tasks (e.g., local storage purge, push unregistration).
    /// 3. Returns the structured `ProcessResultData<Bool>` execution outcome.
    ///
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and localized feedback messages.
    func execute() async -> ProcessResultData<Bool> {
        
        // Step 1: Invalidate active token and session via repository layer
        let repositoryResult = await repository.logout()
        
        // Step 2: Perform additional domain teardown operations if session cleanup succeeded
        if repositoryResult.success {
            // Place additional cleanup steps here when expanding app features:
            // - analyticsService.trackEvent("user_logout")
            // - coreDataStack.clearUserData()
            // - pushNotificationManager.unregisterDeviceToken()
        }
        
        // Step 3: Return result wrapper to presentation layer
        return repositoryResult
    }
}
