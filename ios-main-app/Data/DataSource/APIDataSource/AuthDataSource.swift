//
//  AuthDataSource.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

// MARK: - Protocol

/// A contract defining the authentication and authorization network operations.
///
/// **Use Case:**
/// Using a protocol allows you to easily mock this data source during Unit Testing.
/// Your ViewModels or Repositories should depend on this protocol rather than the concrete class.
protocol AuthDataSource {
    /// Authenticates an existing user using email and password credentials.
    func login(request: LoginRequest) async throws -> AuthResponse
    
    /// Registers a new user account with basic profile information.
    func register(request: RegisterRequest) async throws -> AuthResponse
    
    /// Authenticates a user using Sign in with Apple credentials.
    func appleLogin(request: AppleLoginRequest) async throws -> AuthResponse
}

// MARK: - Implementation

/// The concrete implementation of `AuthDataSource` responsible for handling authentication and authorization API calls.
///
/// **When to use & Use Case:**
/// Use this class to handle all endpoints related to user identity. It uses the `HttpRequest` helper to
/// perform network calls. For authorized endpoints, `HttpRequest` automatically injects the bearer token.
///
/// **Usage Example:**
/// ```swift
/// let tokenManager = TokenManager()
/// let api = HttpRequest(baseUrl: "[https://api.example.com/v1](https://api.example.com/v1)", tokenManager: tokenManager)
/// let authDataSource = AuthDataSourceImpl(api: api)
///
/// do {
///     let appleRequest = AppleLoginRequest(token: "apple_identity_token_string", username: "John", email: "john@example.com")
///     let response = try await authDataSource.appleLogin(request: appleRequest)
///     print("Apple Login Success! Token: \(response.accessToken)")
/// } catch {
///     print("Apple Login Failed: \(error)")
/// }
/// ```
class AuthDataSourceImpl: AuthDataSource {
    
    /// The network helper used to execute HTTP requests.
    private let api: HttpRequest
    
    /// Initializes the `AuthDataSourceImpl` with an injected network helper.
    ///
    /// - Parameter api: An instance of `HttpRequest` configured with the base URL and TokenManager.
    init(api: HttpRequest) {
        self.api = api
    }
    
    /// Authenticates an existing user by sending their credentials to the server.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user taps the "Login" button on the sign-in screen.
    ///
    /// - Parameter request: A `LoginRequest` object containing the user's email and password.
    /// - Returns: An `AuthResponse` containing the access token, refresh token, and expiration time.
    /// - Throws: An `HttpError` if credentials are invalid or network execution fails.
    func login(request: LoginRequest) async throws -> AuthResponse {
        let payload = try JSONEncoder().encode(request)
        
        let (rawData, statusCode) = try await api.post(
            endpoint: "/auth",
            body: payload,
            withoutBearer: true
        )
        
        guard statusCode == 200 else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            let baseResponse = try decoder.decode(BaseResponse<AuthResponse>.self, from: rawData)

            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Registers a new user account with the provided details.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when a new user completes the Sign-Up flow.
    ///
    /// - Parameter request: A `RegisterRequest` object containing the name, email, and password.
    /// - Returns: An `AuthResponse` containing the initial authentication tokens.
    /// - Throws: An `HttpError` if registration validation fails or network execution drops.
    func register(request: RegisterRequest) async throws -> AuthResponse {
        let payload = try JSONEncoder().encode(request)
        
        let (rawData, statusCode) = try await api.post(
            endpoint: "/auth/register",
            body: payload,
            withoutBearer: true
        )
        
        guard statusCode == 200 else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            let baseResponse = try decoder.decode(BaseResponse<AuthResponse>.self, from: rawData)
            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    /// Authenticates a user using Sign in with Apple identity credentials.
    ///
    /// **When it happens & Use Case:**
    /// Triggered after the iOS Native `ASAuthorizationController` completes successfully. Sends the identity token
    /// and user payload to the backend API via the `Authorization` header and request body for session token issuance.
    ///
    /// - Parameter request: An `AppleLoginRequest` object containing Apple identity token, username, and email.
    /// - Returns: An `AuthResponse` payload containing access token, refresh token, and expiration period.
    /// - Throws: An `HttpError` if backend token verification fails, decoding fails, or network execution drops.
    func appleLogin(request: AppleLoginRequest) async throws -> AuthResponse {
        print("============== apple JWT")
        print(request.token)
        let payload = try JSONEncoder().encode(request)
        
        let (rawData, statusCode) = try await api.post(
            endpoint: "/auth",
            body: payload,
            headers: ["Authorization": "Bearer \(request.token)"],
            withoutBearer: true
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            let baseResponse = try decoder.decode(BaseResponse<AuthResponse>.self, from: rawData)
            print("==============")
            print(baseResponse.data.accessToken)
            print("==============")
            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
}
