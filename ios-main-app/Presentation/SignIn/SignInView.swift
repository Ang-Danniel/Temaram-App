//
//  SignInView.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import AuthenticationServices
import SwiftUI

/// The sign-in phase: logo, headline and "Continue with Apple".
///
/// The subtitle slot doubles as the error message when signing in fails.
struct SignInView: View {
    @State private var viewModel: SignInViewModel
    @Environment(\.authorizationController) private var authorizationController

    init(viewModel: SignInViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        // Scrolls only when large text no longer fits the screen.
        ViewThatFits(in: .vertical) {
            content
            ScrollView {
                content
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(SignInColor.background.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(.signInLogo)
                .accessibilityHidden(true)
                .padding(.top, 16)

            Text("A softer way\nto end\nyour day.")
                .font(.lora(size: 60, weight: .medium, relativeTo: .largeTitle))
                .foregroundStyle(SignInColor.text)
                .fixedSize(horizontal: false, vertical: true)
                // Already display-sized; past AX1 a word no longer fits a line.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 60)

            Spacer(minLength: 24)

            Text(viewModel.errorMessage ?? "Sign in so we can remember your favorite rituals and personal rest schedule.")
                .font(.satoshi(size: 13, weight: .medium, relativeTo: .footnote))
                .foregroundStyle(viewModel.errorMessage == nil ? SignInColor.text : SignInColor.error)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .animation(.default, value: viewModel.errorMessage)

            SignInCapsuleButtonSubComponent(
                title: "Continue with Apple",
                systemImage: "apple.logo",
                isLoading: viewModel.isLoading,
                action: signIn
            )
            .padding(.top, 16)
        }
        .padding(.horizontal, 16)
    }

    private func signIn() {
        Task { await viewModel.signIn(using: authorizationController) }
    }
}

#if DEBUG
#Preview("Idle") {
    SignInView(
        viewModel: SignInViewModel(
            authFacade: MockAuthFacade(delay: .seconds(1.5)),
            credentialProvider: MockAppleCredentialProvider(),
            onSignedIn: { ProcessResultData(message: "Done.", data: true) }
        )
    )
}

#Preview("Failed") {
    SignInView(
        viewModel: SignInViewModel(
            authFacade: MockAuthFacade(),
            errorMessage: "Failed to connect to the network. Please check your internet connection.",
            onSignedIn: { ProcessResultData(message: "Done.", data: true) }
        )
    )
}
#endif
