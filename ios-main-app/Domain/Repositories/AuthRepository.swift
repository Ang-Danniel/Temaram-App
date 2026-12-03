//
//  AuthRepository.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// A contract defining the repository operations for authentication and user identity management.
///
/// **When to use & Use Case:**
/// Use this protocol to interact with auth-related features from your UseCases or ViewModels.
/// Returning `ProcessResultData<Bool>` encapsulates operational state, error messages, and exceptions
/// directly within the return object, making unit testing and status handling straightforward.
protocol AuthRepository {
    
    /// Authenticates a user with their email and password.
    ///
    /// - Parameters:
    ///   - email: The user's registered email address.
    ///   - password: The user's password.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful login, or failure details if authentication fails.
    func login(email: String, password: String) async -> ProcessResultData<Bool>
    
    /// Registers a new user account.
    ///
    /// - Parameters:
    ///   - name: The user's full name.
    ///   - email: The user's email address.
    ///   - password: The user's chosen password.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful registration, or error details on failure.
    func register(name: String, email: String, password: String) async -> ProcessResultData<Bool>
    
    /// Authenticates a user using Sign in with Apple credentials.
    ///
    /// - Parameters:
    ///   - token: The identity token string returned from Apple's `ASAuthorizationAppleIDCredential`.
    ///   - username: The optional full name captured during Apple ID authorization.
    ///   - email: The optional email address captured during Apple ID authorization.
    /// - Returns: A `ProcessResultData<Bool>` containing `true` on successful Apple authentication, or error details on failure.
    func appleLogin(token: String, username: String?, email: String?) async -> ProcessResultData<Bool>
    
    /// Logs out the current user, clearing their session and local data.
    ///
    /// - Returns: A `ProcessResultData<Bool>` indicating whether the local and remote session cleanup succeeded.
    func logout() async -> ProcessResultData<Bool>

    /// Whether the session stored on this device is usable, expired, or missing.
    func currentSessionState() -> AuthenticationState
}
