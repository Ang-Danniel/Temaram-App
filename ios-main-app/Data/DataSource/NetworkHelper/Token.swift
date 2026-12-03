//
//  Token.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// A data structure representing the authentication credentials for the current user session.
///
/// **When to use & Use Case:**
/// This model is typically created immediately after a successful login or registration, and updated
/// whenever a token refresh operation succeeds. It serves as the single source of truth for authorization
/// throughout the app. You will generally instantiate this object from a network response and pass it
/// into the `TokenManager` to handle API authorization automatically.
///
/// *Security Note:* It is highly recommended to securely store these string values in the iOS Keychain
/// rather than `UserDefaults`.
///
/// **Usage Example:**
/// ```swift
/// // 1. Initializing manually (e.g., after retrieving from Keychain)
/// let expirationDate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
/// let currentToken = Token(
///     access: "eyJhbGciOiJIUzI1NiIs...",
///     refresh: "dcf502005080511ab...",
///     expiredAt: expirationDate
/// )
///
/// // 2. Injecting into TokenManager
/// let tokenManager = TokenManager(token: currentToken)
/// ```
struct Token: Codable {
    
    /// The primary access token (commonly a JWT - JSON Web Token).
    ///
    /// **Use Case:**
    /// This string is automatically injected into the `Authorization` header as a `Bearer` token for
    /// every authenticated HTTP request made by the `HttpRequest` class. For security purposes,
    /// this token is usually short-lived (e.g., valid for 15 minutes to 1 hour).
    let access: String
    
    /// The refresh token used to obtain a new access token without requiring the user to log in again.
    ///
    /// **Use Case:**
    /// When the `access` token expires (determined by the `expiredAt` property), this refresh token
    /// is sent to a dedicated refresh endpoint on your server to receive a completely new set of
    /// `access` and `refresh` tokens. Unlike the access token, this is typically long-lived
    /// (e.g., valid for 7 days to several months).
    let refresh: String
    
    /// The exact date and time when the `access` token will become invalid.
    ///
    /// **Use Case:**
    /// This property is evaluated locally by the `TokenManager.isTokenExpired()` function just before
    /// making any network request. If the current device time (`Date()`) is greater than or equal to
    /// `expiredAt`, the app will pause the outgoing request, automatically trigger the refresh flow,
    /// and resume the request only after receiving a new valid token.
    let expiredAt: Date
}
