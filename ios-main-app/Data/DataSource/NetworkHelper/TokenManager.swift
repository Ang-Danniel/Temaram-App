//
//  TokenManager.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// A stateful class responsible for managing the authentication token lifecycle, persistent storage, and session authorization.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Core Data / Network Layer**, `TokenManager` serves as the single source of truth
/// for session authentication state. It holds the active `Token` entity in memory for fast runtime inspection,
/// while seamlessly persisting session credentials into the iOS Keychain so user sessions survive app restarts.
///
/// **When to use & Use Case:**
/// `TokenManager` is designed to be instantiated once (e.g., as a Singleton or passed via Dependency Injection)
/// and shared across your network layer. It acts as a gatekeeper that holds the current authentication state in memory,
/// checks if the session is still valid, and provides a standardized mechanism to refresh credentials seamlessly
/// without dropping user requests.
///
/// **Usage Example:**
/// ```swift
/// // 1. Initialize TokenManager (automatically loads saved token from Keychain on App Launch)
/// let tokenManager = TokenManager()
///
/// // 2. Inject into your Network layer
/// let apiClient = HttpRequest(baseUrl: "[https://api.example.com](https://api.example.com)", tokenManager: tokenManager)
///
/// // 3. Check authentication status on app startup
/// if !tokenManager.isTokenExpired() {
///     print("Active session restored from Keychain!")
/// }
/// ```
class TokenManager {
    
    // MARK: - Constants
    
    /// The unique service key identifier namespace used to scope items within the iOS Keychain.
    private let serviceKey = "com.iosmainapp.auth"
    
    /// The unique account key identifier used to store and locate the serialized `Token` payload in Keychain.
    private let accountKey = "userAuthToken"
    
    // MARK: - Properties
    
    /// The currently active authentication token held in memory.
    ///
    /// This property holds the `Token` object in memory for zero-latency checks during API calls.
    /// It is automatically kept in sync with the iOS Keychain via `setToken(_:)` whenever the user logs in,
    /// logs out (`nil`), or when a token refresh operation completes successfully.
    var token: Token?
    
    // MARK: - Initialization
    
    /// Initializes a new instance of the `TokenManager`.
    ///
    /// **When to use:**
    /// Call this initializer when setting up your application's core services, usually in `AppDelegate`,
    /// `SceneDelegate`, or your App Dependency Container (e.g., Swinject).
    ///
    /// **Behavior:**
    /// - If an explicit `token` parameter is provided, it populates memory state and persists it into Keychain.
    /// - If `token` is `nil` (default), it automatically attempts to restore a previously saved `Token` entity from Keychain.
    ///
    /// **Usage Example:**
    /// ```swift
    /// // Starting a fresh session or restoring automatically from Keychain
    /// let tokenManager = TokenManager()
    ///
    /// // Starting a session with explicit token override
    /// let customTokenManager = TokenManager(token: existingToken)
    /// ```
    /// - Parameter token: An optional initial `Token` object. Pass `nil` to automatically restore from Keychain.
    init(token: Token? = nil) {
        if let token = token {
            self.token = token
            saveToKeychain(token)
        } else {
            // Automatically restore token from Keychain on App Launch
            self.token = loadFromKeychain()
        }
    }
    
    // MARK: - Token Management Functions
    
    /// Updates or replaces the currently stored authentication token in memory and persists it to Keychain.
    ///
    /// **When it happens & Use Case:**
    /// Call this method immediately after a successful sign-in, registration, or token refresh response
    /// to store the newly issued credentials. You can also pass `nil` to clear the token during logout.
    ///
    /// **Behavior:**
    /// - Passing a valid `Token` updates the in-memory property and writes the encoded token to Keychain.
    /// - Passing `nil` clears the in-memory property and purges the stored payload from Keychain.
    ///
    /// **Usage Example:**
    /// ```swift
    /// let newToken = Token(access: "accessToken", refresh: "refreshToken", expiredAt: Date().addingTimeInterval(3600))
    /// tokenManager.setToken(newToken)
    /// ```
    /// - Parameter token: The new `Token` object to store in memory and Keychain, or `nil` to revoke session.
    func setToken(_ token: Token?) {
        self.token = token
        
        if let token = token {
            saveToKeychain(token)
        } else {
            deleteFromKeychain()
        }
    }
    
    /// Retrieves the currently stored token safely.
    ///
    /// **Use Case:**
    /// This is used by the `HttpRequest` class to extract the `access` string and inject it into the
    /// `Authorization: Bearer <token>` HTTP header before firing off a network request.
    ///
    /// **Usage Example:**
    /// ```swift
    /// if let activeToken = tokenManager.getToken() {
    ///     print("Bearer token: \(activeToken.access)")
    /// }
    /// ```
    /// - Returns: The current `Token` object if the user is authenticated; otherwise, returns `nil`.
    func getToken() -> Token? {
        return token
    }
    
    /// Evaluates whether the current access token is no longer valid based on the device's local time.
    ///
    /// **When it happens & Use Case:**
    /// This is an internal check triggered automatically by the `HttpRequest` class right before any
    /// API call is made. If this returns `true`, the network layer knows it must pause and attempt a
    /// token refresh before continuing.
    ///
    /// **Usage Example:**
    /// ```swift
    /// if tokenManager.isTokenExpired() {
    ///     print("Token is expired or missing. Needs refresh or login.")
    /// } else {
    ///     print("Token is still valid. Safe to proceed.")
    /// }
    /// ```
    /// - Returns: `true` if the current date is greater than or equal to the token's `expiredAt` date.
    ///   It also returns `true` as a fallback if the `token` itself is `nil` (meaning no active session).
    ///   Returns `false` only if a valid, unexpired token exists.
    func isTokenExpired() -> Bool {
        guard let currentToken = token else { return true }
        return Date() >= currentToken.expiredAt
    }
    
    /// Asynchronously requests a fresh set of authentication tokens from the server.
    ///
    /// **When it happens & Use Case:**
    /// This function is automatically invoked by `HttpRequest` when `isTokenExpired()` returns `true`.
    /// It halts the outgoing network request, calls your backend's `/refresh` endpoint using the
    /// saved `refresh` token, updates the `token` property in memory and Keychain with the new credentials,
    /// and then allows the original request to proceed.
    ///
    /// *Note:* You must replace the `TODO` section with your actual network call to the refresh endpoint.
    ///
    /// **Usage Example:**
    /// ```swift
    /// do {
    ///     try await tokenManager.refreshToken()
    ///     print("Successfully refreshed credentials!")
    /// } catch {
    ///     // If this fails, you should immediately force the user to the Login Screen
    ///     print("Refresh failed. User must re-authenticate.")
    /// }
    /// ```
    /// - Throws:
    ///   - An `HttpError.unauthorized` or similar error if the refresh token itself is expired/invalid.
    ///   - A network error if the device loses connection during the refresh attempt.
    func refreshToken() async throws {
        // TODO: Implement your backend's refresh token API logic here.
        // Example implementation:
        //
        // guard let currentToken = token else { throw HttpError.unauthorized }
        // let response: RefreshResponse = try await authService.refresh(refreshToken: currentToken.refresh)
        //
        // let newExpirationDate = Date().addingTimeInterval(3600)
        //
        // let newToken = Token(
        //     access: response.newAccessToken,
        //     refresh: response.newRefreshToken,
        //     expiredAt: newExpirationDate
        // )
        // setToken(newToken)
        
        print("Refresh token process initiated...")
    }
    
    // MARK: - Keychain Operations (Private Helpers)
    
    /// Persists the active `Token` object securely into the iOS Keychain.
    ///
    /// - Parameter token: The `Token` object to encode and write into Keychain storage.
    private func saveToKeychain(_ token: Token) {
        KeychainHelper.standard.save(token, service: serviceKey, account: accountKey)
    }
    
    /// Retrieves and decodes the persisted `Token` object from the iOS Keychain.
    ///
    /// - Returns: The decoded `Token` entity if present and valid in Keychain; otherwise `nil`.
    private func loadFromKeychain() -> Token? {
        return KeychainHelper.standard.read(service: serviceKey, account: accountKey, type: Token.self)
    }
    
    /// Purges saved `Token` payload records from the iOS Keychain.
    private func deleteFromKeychain() {
        KeychainHelper.standard.delete(service: serviceKey, account: accountKey)
    }
}
