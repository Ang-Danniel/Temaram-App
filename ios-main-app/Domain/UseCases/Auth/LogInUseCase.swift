//
//  LoginUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for authenticating an existing user.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `LoginUseCase` encapsulates the single responsibility of executing
/// the login workflow. Injecting this interface into ViewModels adheres strictly to the Interface
/// Segregation Principle (ISP) and decouples presentation logic from repository implementations.
protocol LoginUseCase {
    
    /// Executes the user authentication process after validating client-side inputs.
    ///
    /// - Parameters:
    ///   - email: The email address string input by the user.
    ///   - password: The raw password string input by the user.
    /// - Returns: A `ProcessResultData<Bool>` indicating validation or authentication outcome.
    func execute(email: String, password: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `LoginUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts login requests from the ViewModel to perform early client-side validation (email syntax,
/// empty fields, password length limits) before calling the data layer. Early validation minimizes
/// unnecessary network requests and hardens the application against malformed attack payloads.
///
/// **Usage Example:**
/// ```swift
/// let loginUseCase = LoginUseCaseImpl(repository: authRepository)
/// let result = await loginUseCase.execute(email: "user@example.com", password: "password123")
///
/// if result.success {
///     print("Login succeeded:", result.message)
/// } else {
///     print("Login rejected:", result.message)
/// }
/// ```
class LoginUseCaseImpl: LoginUseCase {
    
    /// The repository handling data persistence and remote authentication operations.
    private let repository: AuthRepository
    
    /// Initializes `LoginUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `AuthRepository` instance handling auth data operations.
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    /// Validates user inputs and delegates the login operation to `AuthRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and checks for non-empty email input.
    /// 2. Evaluates email syntax using standard regex formatting.
    /// 3. Validates password presence and minimum length constraints (>= 6 characters).
    /// 4. Forwards validated credentials to `repository.login`.
    ///
    /// - Parameters:
    ///   - email: The email string provided by the user.
    ///   - password: The password string provided by the user.
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and error messages.
    func execute(email: String, password: String) async -> ProcessResultData<Bool> {
        
        // Step 1: Sanitize and validate empty email input
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else {
            return .errorObject(message: "Email address cannot be empty.")
        }
        
        // Step 2: Validate email format via RFC 5322 pattern matching
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        guard emailPredicate.evaluate(with: trimmedEmail) else {
            return .errorObject(message: "Please enter a valid email address.")
        }
        
        // Step 3: Validate empty password input
        guard !password.isEmpty else {
            return .errorObject(message: "Password field cannot be empty.")
        }
        
        // Step 4: Validate password minimum security threshold
        guard password.count >= 6 else {
            return .errorObject(message: "Password must be at least 6 characters long.")
        }
        
        // Step 5: Execute authentication via repository layer
        return await repository.login(email: trimmedEmail, password: password)
    }
}
