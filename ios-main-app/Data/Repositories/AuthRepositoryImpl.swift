//
//  AuthRepositoryImpl.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// Concrete implementation of the `AuthRepository` protocol orchestrating authentication flows.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, `AuthRepositoryImpl` serves as the single source of truth for
/// authentication and session management. It coordinates between the remote API (`AuthDataSource`)
/// and local state persistence (`TokenManager`).
///
/// **Usage Example:**
/// ```swift
/// let tokenManager = TokenManager()
/// let api = HttpRequest(baseUrl: "[https://api.example.com](https://api.example.com)", tokenManager: tokenManager)
/// let dataSource = AuthDataSourceImpl(api: api)
/// let authRepository = AuthRepositoryImpl(dataSource: dataSource, tokenManager: tokenManager)
///
/// let result = await authRepository.login(email: "user@example.com", password: "password123")
/// if result.success {
///     print("Login succeeded: \(result.message)")
/// } else {
///     print("Login failed: \(result.message)")
/// }
/// ```
class AuthRepositoryImpl: AuthRepository {
    
    /// Remote data source responsible for executing HTTP network calls for auth endpoints.
    private let dataSource: AuthDataSource
    
    /// Session state manager responsible for storing, validating, and retrieving access tokens.
    private let tokenManager: TokenManager
    
    /// Initializes `AuthRepositoryImpl` with required data source and session state dependencies.
    ///
    /// - Parameters:
    ///   - dataSource: The remote data source handling network calls.
    ///   - tokenManager: The state manager handling session security and access tokens.
    init(dataSource: AuthDataSource, tokenManager: TokenManager) {
        self.dataSource = dataSource
        self.tokenManager = tokenManager
    }
    
    /// Authenticates a user using email and password, returning structured execution results.
    ///
    /// **Execution Flow:**
    /// 1. Constructs a `LoginRequest` DTO payload from raw input credentials.
    /// 2. Invokes `AuthDataSource.login` to send credentials to the server.
    /// 3. Extracts received tokens and persists session state using `saveToken(from:)`.
    /// 4. Wraps results or caught errors into a `ProcessResultData<Bool>` object.
    ///
    /// - Parameters:
    ///   - email: The user's registered email address.
    ///   - password: The user's plain-text password.
    /// - Returns: A `ProcessResultData<Bool>` indicating operation status, data payload, and localized messages.
    func login(email: String, password: String) async -> ProcessResultData<Bool> {
        do {
            // Step 1: Create request DTO payload
            let request = LoginRequest(email: email, password: password)
            
            // Step 2: Perform network request via data source
            let response = try await dataSource.login(request: request)
            
            // Step 3: Persist session tokens to token manager
            saveToken(from: response)
            
            // Step 4: Return successful result wrapper
            return ProcessResultData(
                message: "Authentication successful.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            // Handle specific HTTP protocol & API status errors (analogous to ServerException in Dart)
            switch httpError {
            case .unauthorized:
                return .errorObject(
                    message: "Invalid email or password.",
                    exception: httpError
                )
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Server error occurred (\(statusCode)). Please try again later.",
                    exception: httpError
                )
            case .decodingError:
                return .errorObject(
                    message: "Failed to parse data format from server.",
                    exception: httpError
                )
            case .invalidUrl:
                return .errorObject(
                    message: "Invalid API endpoint address.",
                    exception: httpError
                )
            }
            
        } catch let urlError as URLError {
            // Handle network connectivity & transport issues (analogous to SocketException in Dart)
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
            
        } catch {
            // Fallback handler for non-network or unknown execution errors
            return .errorObject(
                message: "An unexpected error occurred: \(error.localizedDescription)",
                exception: error
            )
        }
    }
    
    /// Registers a new user account and automatically initializes their session.
    ///
    /// **Execution Flow:**
    /// 1. Constructs a `RegisterRequest` DTO payload from user inputs.
    /// 2. Invokes `AuthDataSource.register` to post registration data to the backend API.
    /// 3. Extracts received tokens and persists session state via `saveToken(from:)`.
    /// 4. Catches exceptions and returns structured `ProcessResultData<Bool>`.
    ///
    /// - Parameters:
    ///   - name: The user's full display name.
    ///   - email: The user's email address.
    ///   - password: The user's chosen password.
    /// - Returns: A `ProcessResultData<Bool>` containing operation outcome and error details on failure.
    func register(name: String, email: String, password: String) async -> ProcessResultData<Bool> {
        do {
            // Step 1: Create request DTO payload
            let request = RegisterRequest(name: name, email: email, password: password)
            
            // Step 2: Perform network request via data source
            let response = try await dataSource.register(request: request)
            
            // Step 3: Persist session tokens to token manager
            saveToken(from: response)
            
            // Step 4: Return successful result wrapper
            return ProcessResultData(
                message: "Registration successful.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            // Handle HTTP protocol & API response failure states
            switch httpError {
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Registration failed with status code \(statusCode).",
                    exception: httpError
                )
            default:
                return .errorObject(
                    message: "Failed to complete registration.",
                    exception: httpError
                )
            }
            
        } catch let urlError as URLError {
            // Handle network transport failures (offline state, host unreachable, timeouts)
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
            
        } catch {
            // Fallback handler for unclassified errors
            return .errorObject(
                message: "An unexpected error occurred during registration.",
                exception: error
            )
        }
    }
    
    /// Authenticates a user using Sign in with Apple credentials.
    ///
    /// **Execution Flow:**
    /// 1. Constructs an `AppleLoginRequest` DTO payload from raw Apple credentials.
    /// 2. Invokes `AuthDataSource.appleLogin` to verify identity token with backend API.
    /// 3. Extracts received tokens and persists session state using `saveToken(from:)`.
    /// 4. Wraps results or caught errors into a `ProcessResultData<Bool>` object.
    ///
    /// - Parameters:
    ///   - token: The identity token string returned from Apple's `ASAuthorizationAppleIDCredential`.
    ///   - username: The optional full name captured during Apple ID authorization.
    ///   - email: The optional email address captured during Apple ID authorization.
    /// - Returns: A `ProcessResultData<Bool>` indicating operation status, data payload, and localized messages.
    func appleLogin(token: String, username: String?, email: String?) async -> ProcessResultData<Bool> {
        do {
            // Step 1: Create request DTO payload
            let request = AppleLoginRequest(token: token, username: username, email: email)
            
            // Step 2: Perform network request via data source
            let response = try await dataSource.appleLogin(request: request)
            
            // Step 3: Persist session tokens to token manager
            print("Save Token")
            saveToken(from: response)
            
            // Step 4: Return successful result wrapper
            return ProcessResultData(
                message: "Sign in with Apple successful.",
                success: true,
                data: true
            )
            
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(
                    message: "Apple identity token is invalid or expired.",
                    exception: httpError
                )
            case .badResponse(let statusCode):
                return .errorObject(
                    message: "Apple authentication failed with status code \(statusCode).",
                    exception: httpError
                )
            case .decodingError:
                return .errorObject(
                    message: "Failed to parse authentication data from server.",
                    exception: httpError
                )
            case .invalidUrl:
                return .errorObject(
                    message: "Invalid API endpoint address.",
                    exception: httpError
                )
            }
            
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
            
        } catch {
            return .errorObject(
                message: "An unexpected error occurred during Apple authentication.",
                exception: error
            )
        }
    }
    
    /// Terminates the active user session and clears authentication tokens.
    ///
    /// - Returns: A `ProcessResultData<Bool>` confirming local session invalidation.
    func logout() async -> ProcessResultData<Bool> {
        // Step 1: Invalidate active token in memory via TokenManager
        tokenManager.setToken(nil)
        
        // Step 2: Return confirmation object
        return ProcessResultData(
            message: "User has been logged out successfully.",
            success: true,
            data: true
        )
    }

    /// Reads the token kept by `TokenManager` (restored from the Keychain at launch).
    func currentSessionState() -> AuthenticationState {
        guard tokenManager.token != nil else { return .unauthenticated }
        return tokenManager.isTokenExpired() ? .sessionExpired : .authenticated
    }

    // MARK: - Private Helpers
    
    /// Converts raw `AuthResponse` DTO payload into a domain `Token` entity and stores it.
    ///
    /// - Parameter response: The raw API response containing access token, refresh token, and optional duration.
    private func saveToken(from response: AuthResponse) {
        // Calculate expiration date by adding expiresIn seconds (defaulting to 24 hours if omitted)
        let expirationSeconds = response.expiresIn ?? 86400
        let expirationDate = Date().addingTimeInterval(TimeInterval(expirationSeconds))
        
        // Instantiate domain Token entity
        let newToken = Token(
            access: response.accessToken,
            refresh: response.refreshToken,
            expiredAt: expirationDate
        )
        
        // Persist token in memory session
        tokenManager.setToken(newToken)
    }
}
