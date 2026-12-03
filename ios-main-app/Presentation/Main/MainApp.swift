//
//  MainApp.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// The root view. Shows one phase of the app at a time, as decided by `MainAppViewModel`:
/// sign in → personalization → first-time pairing → home.
///
/// Each screen only reports that it is done; the view model decides what comes next.
struct MainApp: View {
    @State private var viewModel: MainAppViewModel
    @State private var router = AppRoute.shared
    /// Off until the first phase is on screen, so the cold start fades in instead of
    /// playing a hand-off.
    @State private var hasShownFirstPhase = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Loads the room picker in first-time pairing. Passed in, so previews
    /// can show sample rooms instead of calling the server.
    private let roomsUseCase: GetOrCreateRoomsUseCase?

    init(viewModel: MainAppViewModel, roomsUseCase: GetOrCreateRoomsUseCase?) {
        _viewModel = State(initialValue: viewModel)
        self.roomsUseCase = roomsUseCase
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            ZStack {
                phaseView
            }
            // Shared dark base so no system background flashes mid-transition.
            .background(Self.baseBackground.ignoresSafeArea())
            .onChange(of: viewModel.phase) {
                // Runs after the launching → first phase update, so only later phases hand off.
                hasShownFirstPhase = true
            }
            .navigationDestination(for: Route.self) { route in
                route.destinationView()
            }
        }
        .environment(\.logout, LogoutAction { await viewModel.logout() })
        .task { await viewModel.start() }
        .alert("Session expired", isPresented: $viewModel.isSessionExpiredAlertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please sign in again.")
        }
    }

    // MARK: - Phases

    /// Each phase opens over the previous one with a circle reveal while the old one recedes.
    /// Going back plays it in reverse: the screen closes into its back button while the
    /// one before it (sign-in, or the greeting) comes forward underneath.
    @ViewBuilder
    private var phaseView: some View {
        switch viewModel.phase {
        case .launching:
            Color.clear
        case .signIn:
            SignInView(viewModel: viewModel.makeSignInViewModel())
                .zIndex(0)
                .transition(phaseTransition(insertion: recedeTransition, removal: recedeTransition))
        case .personalization:
            PersonalizationView(
                viewModel: PersonalizationViewModel(
                    onExit: backToSignIn,
                    onPairDevice: { await viewModel.personalizationDidFinish() }
                )
            )
            .zIndex(1)
            .transition(phaseTransition(insertion: onboardingEntryTransition, removal: onboardingExitTransition))
        case .pairingGreeting:
            PersonalizationView(
                viewModel: PersonalizationViewModel(
                    step: .greeting,
                    canLeaveGreeting: true,
                    onExit: backToSignIn,
                    onPairDevice: {
                        viewModel.greetingDidChoosePairing()
                        return ProcessResultData(message: "", data: ())
                    }
                )
            )
            .zIndex(1)
            .transition(phaseTransition(insertion: onboardingEntryTransition, removal: onboardingExitTransition))
        case .firstTimePairing:
            PairingDeviceView(
                // Opens on the pairing-mode instructions: the greeting already asked to pair Temaram.
                viewModel: PairingDeviceViewModel(
                    roomsUseCase: roomsUseCase,
                    onExit: { viewModel.pairingDidExit() },
                    onFinish: { viewModel.pairingDidFinish() }
                )
            )
            .zIndex(2)
            .transition(phaseTransition(insertion: onboardingEntryTransition, removal: onboardingExitTransition))
        case .home:
            AmbienceTransitionView()
                .zIndex(3)
                .transition(phaseTransition(insertion: revealTransition, removal: revealTransition))
        }
    }

    /// Backing out of the first onboarding page signs the user out, so sign-in
    /// opens unauthenticated instead of skipping straight back into onboarding.
    private func backToSignIn() {
        Task { await viewModel.logout() }
    }

    // MARK: - Transitions

    /// The animation rides on each phase's transition rather than on the whole stack,
    /// so only the screens coming and going animate, never layout. At launch the first
    /// phase arrives before the window has its size; animating the stack made that
    /// screen grow in from a zero-width frame.
    ///
    /// The first phase only fades in; every later one plays the hand-off.
    private func phaseTransition(insertion: AnyTransition, removal: AnyTransition) -> AnyTransition {
        guard hasShownFirstPhase else {
            return .asymmetric(insertion: .opacity.animation(.easeInOut(duration: 0.35)), removal: removal.animation(handOffAnimation))
        }
        return .asymmetric(insertion: insertion, removal: removal).animation(handOffAnimation)
    }

    private var handOffAnimation: Animation {
        reduceMotion ? .easeInOut(duration: 0.3) : .mainViewHandOff
    }

    private var revealTransition: AnyTransition {
        reduceMotion ? .opacity : AnyTransition(.circleReveal)
    }

    private var recedeTransition: AnyTransition {
        reduceMotion ? .opacity : AnyTransition(.recede)
    }

    /// Opens through a circle when moving forward, steps forward from underneath when going back.
    private var onboardingEntryTransition: AnyTransition {
        reduceMotion ? .opacity : AnyTransition(OnboardingEntryTransition(isGoingBack: { [viewModel] in viewModel.isGoingBack }))
    }

    /// Recedes when moving forward, closes into the back button when going back.
    private var onboardingExitTransition: AnyTransition {
        reduceMotion ? .opacity : AnyTransition(OnboardingExitTransition(isGoingBack: { [viewModel] in viewModel.isGoingBack }))
    }

    /// Matches the dark background every phase is drawn on.
    private static let baseBackground = Color(red: 0.07, green: 0.08, blue: 0.10)
}

#if DEBUG
#Preview("Signed out") {
    MainApp(viewModel: .preview(session: .unauthenticated), roomsUseCase: RoomPreviewData.roomsUseCase())
}

#Preview("Signed in") {
    MainApp(viewModel: .preview(session: .authenticated), roomsUseCase: RoomPreviewData.roomsUseCase())
}

#Preview("Signed in, personalization done") {
    MainApp(
        viewModel: .preview(session: .authenticated, personalization: .finishPersonalization),
        roomsUseCase: RoomPreviewData.roomsUseCase()
    )
}
#endif
