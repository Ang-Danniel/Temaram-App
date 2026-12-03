//
//  AuthFacade.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

// MARK: - Protocol

/// One entry point for everything session related.
///
/// Groups the auth use cases so screens and view models depend on one thing
/// instead of three. It only takes and returns plain values: getting the Apple
/// credential (the system sheet) stays in the presentation layer.
protocol AuthFacade {
    /// Whether the session stored on this device is usable, expired, or missing.
    func currentSession() -> AuthenticationState

    /// Exchanges an Apple credential for a backend session.
    func signInWithApple(_ credential: AppleCredential) async -> ProcessResultData<Bool>

    /// Ends the session and clears the stored token.
    func logout() async -> ProcessResultData<Bool>
}

// MARK: - Implementation

final class AuthFacadeImpl: AuthFacade {

    private let appleLoginUseCase: AppleLoginUseCase
    private let logoutUseCase: LogoutUseCase
    private let getSessionStateUseCase: GetSessionStateUseCase

    init(
        appleLoginUseCase: AppleLoginUseCase,
        logoutUseCase: LogoutUseCase,
        getSessionStateUseCase: GetSessionStateUseCase
    ) {
        self.appleLoginUseCase = appleLoginUseCase
        self.logoutUseCase = logoutUseCase
        self.getSessionStateUseCase = getSessionStateUseCase
    }

    func currentSession() -> AuthenticationState {
        getSessionStateUseCase.execute()
    }

    func signInWithApple(_ credential: AppleCredential) async -> ProcessResultData<Bool> {
        await appleLoginUseCase.execute(
            token: credential.identityToken,
            username: credential.fullName,
            email: credential.email
        )
    }

    func logout() async -> ProcessResultData<Bool> {
        await logoutUseCase.execute()
    }
}
