//
//  AuthenticationState.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

// MARK: - Authentication State

/// Represents the high-level authorization status of the current user within the application.
///
/// **Architectural Role:**
/// Used by the root application router or main tab controller to determine the active navigation flow.
/// It replaces traditional boolean flags (e.g., `isAuthenticated`) to provide more granular control,
/// specifically distinguishing between a user who voluntarily logged out and one whose session unexpectedly expired.
enum AuthenticationState: Equatable {
    
    /// The user has no active session, has never logged in, or has manually logged out.
    ///
    /// **System Action:** Route the user to the `SignInScreen` or `OnboardingScreen`.
    case unauthenticated
    
    /// The user possesses a valid, unexpired session token and is fully authorized.
    ///
    /// **System Action:** Route the user to the `MainTabScreen` and permit authorized network requests.
    case authenticated
    
    /// The user's session token has expired, or the server has rejected the credentials (e.g., HTTP 401),
    /// and automatic token refreshing has failed.
    ///
    /// **System Action:**
    /// 1. Display an interruption dialog (e.g., "Your session has expired. Please log in again.").
    /// 2. Clear local secure storage.
    /// 3. Force-route the user back to the `SignInScreen`.
    case sessionExpired
}
