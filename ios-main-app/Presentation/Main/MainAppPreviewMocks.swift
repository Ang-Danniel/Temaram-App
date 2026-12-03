//
//  MainAppPreviewMocks.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

#if DEBUG
import AuthenticationServices
import SwiftUI

/// `AuthFacade` stand-in for previews: no Apple sheet, network or Keychain.
final class MockAuthFacade: AuthFacade {
    var session: AuthenticationState
    var signInResult: ProcessResultData<Bool>
    /// Fake wait so the loading state is visible in previews.
    var delay: Duration

    init(
        session: AuthenticationState = .unauthenticated,
        signInResult: ProcessResultData<Bool> = ProcessResultData(message: "Signed in.", data: true),
        delay: Duration = .seconds(3)
    ) {
        self.session = session
        self.signInResult = signInResult
        self.delay = delay
    }

    func currentSession() -> AuthenticationState {
        session
    }

    func signInWithApple(_ credential: AppleCredential) async -> ProcessResultData<Bool> {
        try? await Task.sleep(for: delay)
        if signInResult.success {
            session = .authenticated
        }
        return signInResult
    }

    func logout() async -> ProcessResultData<Bool> {
        session = .unauthenticated
        return ProcessResultData(message: "Logged out.", data: true)
    }
}

/// `AppleCredentialProvider` stand-in for previews, where the Apple sheet can't appear.
/// Hands back a made-up credential, which `MockAuthFacade` accepts.
struct MockAppleCredentialProvider: AppleCredentialProvider {
    func credential(using controller: AuthorizationController) async throws -> AppleCredential {
        AppleCredential(identityToken: "preview-token", fullName: "Jatayu", email: nil)
    }
}

final class MockGetPersonalizationStateUseCase: GetUserOnBoardingPersonalizationStateUseCaseProtocol {
    var state: UserOnBoardingPersonalizationState = .needsPersonalization

    func execute() async -> ProcessResultData<UserOnBoardingPersonalizationState> {
        ProcessResultData(message: "Mock state.", data: state)
    }
}

final class MockFinishPersonalizationStateUseCase: FinishUserOnBoardingPersonalizationStateUseCaseProtocol {
    func execute() async -> ProcessResultData<Void> {
        ProcessResultData(message: "Mock finished.", data: ())
    }
}

final class MockGetPairingDeviceStateUseCase: GetUserOnBoardingPairingDeviceStateUseCaseProtocol {
    var state: UserOnBoardingPairingDeviceState = .noDevicePairedYet

    func execute() async -> ProcessResultData<UserOnBoardingPairingDeviceState> {
        ProcessResultData(message: "Mock state.", data: state)
    }
}

extension MainAppViewModel {
    static func preview(
        session: AuthenticationState,
        personalization: UserOnBoardingPersonalizationState = .needsPersonalization
    ) -> MainAppViewModel {
        let personalizationState = MockGetPersonalizationStateUseCase()
        personalizationState.state = personalization
        return MainAppViewModel(
            authFacade: MockAuthFacade(session: session),
            getPersonalizationStateUseCase: personalizationState,
            finishPersonalizationStateUseCase: MockFinishPersonalizationStateUseCase(),
            getPairingDeviceStateUseCase: MockGetPairingDeviceStateUseCase(),
            appleCredentialProvider: MockAppleCredentialProvider()
        )
    }
}
#endif
