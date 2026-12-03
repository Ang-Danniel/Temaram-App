//
//  AppleLoginUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 01/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for authenticating a user via Sign in with Apple.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `AppleLoginUseCase` encapsulates the single responsibility of executing
/// the Sign in with Apple authentication workflow. Injecting this interface into ViewModels adheres strictly to
/// the Interface Segregation Principle (ISP) and decouples presentation logic from repository implementations.
protocol AppleLoginUseCase {
    
    /// Executes the Sign in with Apple authentication process after validating token input.
    ///
    /// - Parameters:
    ///   - token: The identity token string returned from Apple's `ASAuthorizationAppleIDCredential`.
    ///   - username: Optional display name or full name captured during Apple ID authorization.
    ///   - email: Optional email address captured during Apple ID authorization.
    /// - Returns: A `ProcessResultData<Bool>` indicating validation or authentication outcome.
    func execute(token: String, username: String?, email: String?) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `AppleLoginUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts Sign in with Apple requests from presentation components to perform client-side input validation
/// (trimming tokens, verifying non-empty credential payload, validating optional email formatting) before passing
/// data to the repository layer. Early validation protects the application against empty or malformed token transmissions.
///
/// **Usage Example:**
/// ```swift
/// let appleLoginUseCase = AppleLoginUseCaseImpl(repository: authRepository)
/// let result = await appleLoginUseCase.execute(
///     token: "apple_identity_token_string",
///     username: "John Doe",
///     email: "john@example.com"
/// )
///
/// if result.success {
///     print("Apple Login succeeded:", result.message)
/// } else {
///     print("Apple Login rejected:", result.message)
/// }
/// ```
class AppleLoginUseCaseImpl: AppleLoginUseCase {
    
    /// The repository handling data persistence and remote authentication operations.
    private let repository: AuthRepository
    
    /// Initializes `AppleLoginUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `AuthRepository` instance handling auth data operations.
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    /// Validates Apple identity token inputs and delegates the login operation to `AuthRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and validates non-empty identity token string.
    /// 2. Sanitizes optional username input.
    /// 3. Validates optional email input using standard regex formatting if provided.
    /// 4. Forwards credentials to `repository.appleLogin`.
    ///
    /// - Parameters:
    ///   - token: The identity token string provided by Apple authorization framework.
    ///   - username: Optional username string captured from Apple credential.
    ///   - email: Optional email string captured from Apple credential.
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and localized feedback messages.
    func execute(token: String, username: String?, email: String?) async -> ProcessResultData<Bool> {
        
        // Step 1: Sanitize and validate empty identity token
        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else {
            return .errorObject(message: "Apple identity token cannot be empty.")
        }
        
        // Step 2: Sanitize optional username
        let sanitizedUsername = username?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Step 3: Validate optional email formatting if provided
        var sanitizedEmail: String? = nil
        if let rawEmail = email {
            let trimmedEmail = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedEmail.isEmpty {
                let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
                let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
                guard emailPredicate.evaluate(with: trimmedEmail) else {
                    return .errorObject(message: "Provided Apple email format is invalid.")
                }
                sanitizedEmail = trimmedEmail
            }
        }
        
        // Step 4: Execute Apple authentication via repository layer
        return await repository.appleLogin(
            token: trimmedToken,
            username: sanitizedUsername,
            email: sanitizedEmail
        )
    }
}
