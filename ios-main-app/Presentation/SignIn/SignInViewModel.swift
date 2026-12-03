//
//  SignInViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import AuthenticationServices
import SwiftUI

/// Drives the sign-in screen: runs Sign in with Apple, hands the credential to
/// `AuthFacade`, then waits for `MainAppViewModel` to work out the next phase.
///
/// The button keeps spinning for the whole sequence, so the user only leaves
/// this screen once the app knows where to take them.
@Observable
final class SignInViewModel {

    // MARK: - State

    private(set) var processState: ProcessState<Void>

    var isLoading: Bool { processState == .loading }

    var errorMessage: String? {
        if case .failure(let message) = processState { message } else { nil }
    }

    // MARK: - Dependencies

    private let authFacade: AuthFacade
    private let credentialProvider: AppleCredentialProvider
    private let onSignedIn: () async -> ProcessResultData<Bool>

    // MARK: - Initializer

    /// - Parameters:
    ///   - credentialProvider: Runs the Apple sheet. Previews pass a mock.
    ///   - errorMessage: Shown straight away, e.g. when restoring the session at launch failed.
    ///   - onSignedIn: Loads what the next phase needs. A failure keeps the user here.
    init(
        authFacade: AuthFacade,
        credentialProvider: AppleCredentialProvider = SystemAppleCredentialProvider(),
        errorMessage: String? = nil,
        onSignedIn: @escaping () async -> ProcessResultData<Bool>
    ) {
        self.authFacade = authFacade
        self.credentialProvider = credentialProvider
        self.onSignedIn = onSignedIn
        processState = errorMessage.map { .failure(message: $0) } ?? .idle
    }

    // MARK: - Actions

    func signIn(using controller: AuthorizationController) async {
        guard !isLoading else { return }
        processState = .loading

        do {
            let credential = try await credentialProvider.credential(using: controller)

            let signIn = await authFacade.signInWithApple(credential)
            guard signIn.success else {
                processState = .failure(message: signIn.message)
                return
            }

            let next = await onSignedIn()
            processState = next.success ? .success : .failure(message: next.message)
        } catch let error as ASAuthorizationError where error.code == .canceled {
            // The user closed the Apple sheet: nothing went wrong.
            processState = .idle
        } catch {
            processState = .failure(message: error.localizedDescription)
        }
    }
}
