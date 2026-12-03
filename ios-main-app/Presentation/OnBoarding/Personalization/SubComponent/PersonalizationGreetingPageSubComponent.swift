//
//  PersonalizationGreetingPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// The last personalization page: Hummy says hello and offers to pair a Temaram device.
/// Shown on its own after sign-in when personalization is already done, with a back button.
struct PersonalizationGreetingPageSubComponent: View {
    var isPairingLoading = false
    let onPairDevice: () -> Void
    let onContinueWithoutDevice: () -> Void
    /// Shows a back button in the top-leading corner when set.
    var onBack: (() -> Void)?

    var body: some View {
        // Scrolls only when large text no longer fits the screen.
        ViewThatFits(in: .vertical) {
            content
            ScrollView {
                content
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topLeading) {
            if let onBack {
                // Matches the back button on the questions and in pairing.
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.title3.weight(.medium))
                        .frame(width: 24, height: 24)
                }
                .accessibilityLabel("Back")
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
                .padding(.leading, 16)
            }
        }
        .background { background }
    }

    private var content: some View {
        VStack(spacing: 0) {
            // TODO: Greet by name once the backend returns it (e.g. a `/me` endpoint).
            Text("Hello there!")
                .font(.lora(size: 36, weight: .bold, relativeTo: .largeTitle))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 5, y: 4)
                .overlay(alignment: .topLeading) {
                    Image(.greetingStar)
                        .rotationEffect(.degrees(-45))
                        .frame(width: 53.74, height: 53.74)
                        .offset(x: -22, y: -28)
                        .accessibilityHidden(true)
                }
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 44)

            Spacer(minLength: 24)

            PersonalizationGreetingMascotSubComponent()

            VStack(spacing: 0) {
                Text("I’m, Hummy")
                    .font(.satoshi(size: 34, weight: .bold, relativeTo: .largeTitle))
                Text("Let’s connect your Temaram device so I can set the mood for you.")
                    .font(.satoshi(size: 17, weight: .medium, relativeTo: .headline))
                    .lineSpacing(4)
            }
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .padding(.top, 24)

            VStack(spacing: 12) {
                PersonalizationCapsuleButtonSubComponent(
                    title: "Pair Temaram Device",
                    isLoading: isPairingLoading,
                    action: onPairDevice
                )
                PersonalizationCapsuleButtonSubComponent(
                    title: "I Don’t Have Temaram Device",
                    isProminent: false,
                    action: onContinueWithoutDevice
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 44)
        }
    }

    private var background: some View {
        ZStack {
            // The lamp photo, softly blurred, warmed by a tint and veiled.
            // Stretched to the screen rather than cropped, as in the design,
            // so the whole lamp stays in view; the blur hides the squeeze.
            Image(.greetingBackgroundPhoto)
                .resizable()
                // The design's 5px layer blur.
                .blur(radius: 2.5)
            PersonalizationColor.greetingPhotoTint
            PersonalizationColor.greetingPhotoVeil

            // The design's fade covers the lower 58% of the screen; its stops are mapped to full height.
            LinearGradient(
                stops: [
                    .init(color: PersonalizationColor.backgroundTop.opacity(0), location: 0.63),
                    .init(color: PersonalizationColor.backgroundTop.opacity(0.5), location: 0.77),
                    .init(color: PersonalizationColor.backgroundTop, location: 0.91)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

#Preview {
    PersonalizationGreetingPageSubComponent(onPairDevice: {}, onContinueWithoutDevice: {})
        .environment(\.colorScheme, .dark)
}

#Preview("With back button") {
    PersonalizationGreetingPageSubComponent(onPairDevice: {}, onContinueWithoutDevice: {}, onBack: {})
        .environment(\.colorScheme, .dark)
}
