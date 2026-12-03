//
//  AuthResponse.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

/// A Data Transfer Object (DTO) representing the raw backend authentication payload.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, `AuthResponse` maps network JSON payloads returned by identity
/// endpoints (e.g., `/auth`, `/auth/register`, `/auth/apple`) into strongly-typed Swift models.
/// Explicit `CodingKeys` are defined to map backend `snake_case` JSON keys directly into Swift `camelCase` properties.
///
/// **Usage Example:**
/// ```swift
/// let decoder = JSONDecoder() // Standard decoder (no keyDecodingStrategy needed)
/// let baseResponse = try decoder.decode(BaseResponse<AuthResponse>.self, from: rawData)
/// let authData = baseResponse.data
///
/// print("Access Token:", authData.accessToken)
/// print("Expires In (Seconds):", authData.expiresInSeconds)
/// ```
struct AuthResponse: Decodable {
    
    /// The JWT or Bearer access token string issued by the backend server for authorizing requests.
    let accessToken: String
    
    /// The refresh token string used to request a new access token once the current one expires.
    let refreshToken: String
    
    /// The expiration duration in seconds returned by the backend under the `expired_at` JSON key.
    let expiresIn: Int?
    
    /// Computed helper returning the duration in seconds, defaulting to 24 hours (86,400s) if omitted by backend.
    var expiresInSeconds: Int {
        return expiresIn ?? 86400
    }
    
    // MARK: - Coding Keys
    
    /// Custom mapping enum connecting backend JSON keys to Swift property identifiers.
    enum CodingKeys: String, CodingKey {
        /// Maps backend `"access_token"` key to `accessToken`.
        case accessToken = "access_token"
        
        /// Maps backend `"refresh_token"` key to `refreshToken`.
        case refreshToken = "refresh_token"
        
        /// Maps backend `"expired_at"` key directly to `expiresIn`.
        case expiresIn = "expired_at"
    }
}
