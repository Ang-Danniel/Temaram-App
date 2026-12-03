//
//  RegisterUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for registering a new user account.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `RegisterUseCase` encapsulates the single responsibility of executing
/// the user registration workflow. Injecting this interface into ViewModels adheres strictly to the Interface
/// Segregation Principle (ISP) and decouples presentation logic from repository implementations.
protocol RegisterUseCase {
    
    /// Executes the registration process after validating client-side inputs.
    ///
    /// - Parameters:
    ///   - name: The user's full display name.
    ///   - email: The email address string input by the user.
    ///   - password: The chosen password string input by the user.
    /// - Returns: A `ProcessResultData<Bool>` indicating validation or registration outcome.
    func execute(name: String, email: String, password: String) async -> ProcessResultData<Bool>
}

// MARK: - Implementation

/// The concrete implementation of `RegisterUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts sign-up requests from the ViewModel to perform early client-side input validation
/// (trimming whitespace, verifying name length, validating email formatting, enforcing minimum password rules)
/// before calling the data layer. Early validation minimizes unnecessary backend network traffic and hardens
/// the app against invalid or malformed data submissions.
///
/// **Usage Example:**
/// ```swift
/// let registerUseCase = RegisterUseCaseImpl(repository: authRepository)
/// let result = await registerUseCase.execute(name: "John Doe", email: "john@example.com", password: "password123")
///
/// if result.success {
///     print("Registration succeeded:", result.message)
/// } else {
///     print("Registration rejected:", result.message)
/// }
/// ```
class RegisterUseCaseImpl: RegisterUseCase {
    
    /// The repository handling data persistence and remote authentication operations.
    private let repository: AuthRepository
    
    /// Initializes `RegisterUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `AuthRepository` instance handling auth data operations.
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    /// Validates user inputs and delegates the registration operation to `AuthRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and checks for non-empty name input (minimum 2 characters).
    /// 2. Trims whitespace and checks for non-empty email input.
    /// 3. Evaluates email syntax using standard regex formatting.
    /// 4. Validates password presence and minimum length constraints (>= 6 characters).
    /// 5. Forwards validated credentials to `repository.register`.
    ///
    /// - Parameters:
    ///   - name: The full name provided by the user.
    ///   - email: The email address provided by the user.
    ///   - password: The password chosen by the user.
    /// - Returns: A `ProcessResultData<Bool>` encapsulating execution state and localized feedback messages.
    func execute(name: String, email: String, password: String) async -> ProcessResultData<Bool> {
        
        // Step 1: Sanitize and validate name input
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Full name cannot be empty.")
        }
        
        guard trimmedName.count >= 2 else {
            return .errorObject(message: "Full name must be at least 2 characters long.")
        }
        
        // Step 2: Sanitize and validate empty email input
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else {
            return .errorObject(message: "Email address cannot be empty.")
        }
        
        // Step 3: Validate email format via RFC 5322 pattern matching
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        guard emailPredicate.evaluate(with: trimmedEmail) else {
            return .errorObject(message: "Please enter a valid email address.")
        }
        
        // Step 4: Validate empty password input
        guard !password.isEmpty else {
            return .errorObject(message: "Password field cannot be empty.")
        }
        
        // Step 5: Validate password minimum security threshold
        guard password.count >= 6 else {
            return .errorObject(message: "Password must be at least 6 characters long.")
        }
        
        // Step 6: Execute registration via repository layer
        return await repository.register(name: trimmedName, email: trimmedEmail, password: password)
    }
}
