//
//  MainAppViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import Foundation

/// Decides which phase of the app is on screen and what comes after each one.
///
/// The order is sign in → personalization → first-time pairing → home. A phase is
/// skipped when the user no longer needs it: the session, personalization state and
/// pairing state are stored here, and `phase` is derived from them. A user whose
/// personalization is already done still meets the greeting before pairing.
@Observable
final class MainAppViewModel {

    // MARK: - Phase

    enum Phase: Int, Comparable {
        /// Restoring the session at launch.
        case launching
        case signIn
        case personalization
        /// The greeting alone, for a user whose personalization was already
        /// done: pair a Temaram device or go without one.
        case pairingGreeting
        case firstTimePairing
        case home

        static func < (lhs: Phase, rhs: Phase) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    var phase: Phase {
        guard hasLaunched else { return .launching }
        guard session == .authenticated,
              let personalizationState,
              let pairingDeviceState
        else { return .signIn }

        if personalizationState == .needsPersonalization { return .personalization }
        if pairingDeviceState == .noDevicePairedYet {
            return hasChosenToPair ? .firstTimePairing : .pairingGreeting
        }
        return .home
    }

    // MARK: - State

    private(set) var session: AuthenticationState = .unauthenticated
    private(set) var personalizationState: UserOnBoardingPersonalizationState?
    private(set) var pairingDeviceState: UserOnBoardingPairingDeviceState?

    /// Whether the user tapped "Pair Temaram Device" on the greeting.
    private(set) var hasChosenToPair = false

    /// Whether the last phase change went back: to sign-in, or from pairing to
    /// the greeting. Set in the same update as the phase, so the screens coming
    /// and going animate the right way.
    private(set) var isGoingBack = false

    /// Shown on the sign-in page when restoring the session at launch failed.
    private(set) var launchErrorMessage: String?

    /// Drives the "session expired" alert.
    var isSessionExpiredAlertPresented = false

    private var hasLaunched = false

    // MARK: - Dependencies

    private let authFacade: AuthFacade
    private let getPersonalizationStateUseCase: GetUserOnBoardingPersonalizationStateUseCaseProtocol
    private let finishPersonalizationStateUseCase: FinishUserOnBoardingPersonalizationStateUseCaseProtocol
    private let getPairingDeviceStateUseCase: GetUserOnBoardingPairingDeviceStateUseCaseProtocol
    /// Runs the Apple sheet for sign-in. Previews pass a mock, since the sheet can't appear there.
    private let appleCredentialProvider: AppleCredentialProvider

    // MARK: - Initializer

    init(
        authFacade: AuthFacade,
        getPersonalizationStateUseCase: GetUserOnBoardingPersonalizationStateUseCaseProtocol,
        finishPersonalizationStateUseCase: FinishUserOnBoardingPersonalizationStateUseCaseProtocol,
        getPairingDeviceStateUseCase: GetUserOnBoardingPairingDeviceStateUseCaseProtocol,
        appleCredentialProvider: AppleCredentialProvider = SystemAppleCredentialProvider()
    ) {
        self.authFacade = authFacade
        self.getPersonalizationStateUseCase = getPersonalizationStateUseCase
        self.finishPersonalizationStateUseCase = finishPersonalizationStateUseCase
        self.getPairingDeviceStateUseCase = getPairingDeviceStateUseCase
        self.appleCredentialProvider = appleCredentialProvider
    }

    // MARK: - Launch

    /// Restores the session stored on the device and picks the first phase.
    func start() async {
        guard !hasLaunched else { return }
        defer { hasLaunched = true }

        session = authFacade.currentSession()

        switch session {
        case .unauthenticated:
            break
        case .sessionExpired:
            _ = await authFacade.logout()
            session = .unauthenticated
            isSessionExpiredAlertPresented = true
        case .authenticated:
            let result = await loadOnBoardingStates()
            if !result.success {
                launchErrorMessage = result.message
            }
        }
    }

    // MARK: - Phase Hand-offs

    /// Called by sign-in once Apple and the backend accepted the user.
    ///
    /// Sign-in keeps its spinner until this returns and shows the message on failure,
    /// so the user only leaves the page once the next phase is known.
    func signInDidFinish() async -> ProcessResultData<Bool> {
        isGoingBack = false
        session = authFacade.currentSession()
        guard session == .authenticated else {
            return .emptyObject(success: false, message: "Couldn't start your session. Please try again.")
        }
        let result = await loadOnBoardingStates()
        if result.success {
            launchErrorMessage = nil
        }
        return result
    }

    /// Called by personalization when the user leaves the greeting.
    ///
    /// Tells the backend personalization is done, and only moves on to pairing once it
    /// accepted, so a failed call leaves the user on the greeting to retry.
    func personalizationDidFinish() async -> ProcessResultData<Void> {
        let result = await finishPersonalizationStateUseCase.execute()
        if result.success {
            isGoingBack = false
            personalizationState = .finishPersonalization
            hasChosenToPair = true
        }
        return result
    }

    /// Called by the greeting shown on its own, when the user taps "Pair Temaram Device".
    func greetingDidChoosePairing() {
        isGoingBack = false
        hasChosenToPair = true
    }

    /// Called when the user backs out of pairing's first page: back to the greeting.
    func pairingDidExit() {
        isGoingBack = true
        hasChosenToPair = false
    }

    func pairingDidFinish() {
        isGoingBack = false
        pairingDeviceState = .oneDeviceAlreadyPaired
    }

    func logout() async {
        _ = await authFacade.logout()
        isGoingBack = true
        session = .unauthenticated
        personalizationState = nil
        pairingDeviceState = nil
        hasChosenToPair = false
        AppRoute.popToRoot()
    }

    // MARK: - Factories

    func makeSignInViewModel() -> SignInViewModel {
        SignInViewModel(
            authFacade: authFacade,
            credentialProvider: appleCredentialProvider,
            errorMessage: launchErrorMessage,
            onSignedIn: { [weak self] in
                guard let self else { return .emptyObject(success: false, message: "") }
                return await self.signInDidFinish()
            }
        )
    }

    // MARK: - Private

    /// Loads whether the user still needs personalization and first-time pairing.
    ///
    /// Both are fetched together; if either fails nothing is stored, so `phase` stays on
    /// sign-in and the caller shows the message.
    private func loadOnBoardingStates() async -> ProcessResultData<Bool> {
        async let personalizationResult = getPersonalizationStateUseCase.execute()
        async let pairingResult = getPairingDeviceStateUseCase.execute()
        let (personalization, pairing) = await (personalizationResult, pairingResult)

        guard personalization.success, let personalizationData = personalization.data else {
            return .emptyObject(success: false, message: personalization.message)
        }
        
        guard pairing.success, let pairingData = pairing.data else {
            return .emptyObject(success: false, message: pairing.message)
        }

        personalizationState = personalizationData
        pairingDeviceState = pairingData
        
        return ProcessResultData(message: "On-boarding state loaded.", data: true)
    }
}
