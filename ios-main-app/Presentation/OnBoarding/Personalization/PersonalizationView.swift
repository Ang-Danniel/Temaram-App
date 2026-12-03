//
//  PersonalizationView.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// The personalization phase: two questions, then a greeting that leads into pairing.
///
/// The header and "Next" button stay on screen while the question underneath is
/// swapped; the greeting replaces the whole flow as its own layer.
struct PersonalizationView: View {
    @State private var viewModel: PersonalizationViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: PersonalizationViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    /// The greeting's back button, when it has one.
    private var greetingBackAction: (() -> Void)? {
        guard viewModel.showsBackButton else { return nil }
        return { viewModel.back() }
    }

    var body: some View {
        ZStack {
            if viewModel.step == .greeting {
                PersonalizationGreetingPageSubComponent(
                    isPairingLoading: viewModel.isFinishing,
                    onPairDevice: { Task { await viewModel.pairDevice() } },
                    onContinueWithoutDevice: viewModel.continueWithoutDevice,
                    onBack: greetingBackAction
                )
                .transition(.opacity)
            } else {
                VStack(spacing: 8) {
                    PersonalizationHeaderSubComponent(
                        showsBackButton: viewModel.showsBackButton,
                        progressIndex: viewModel.step.questionIndex ?? 0,
                        progressCount: PersonalizationStep.questions.count,
                        onBack: viewModel.back
                    )
                    .padding(.horizontal, 16)

                    questionPage
                        .id(viewModel.step)
                        .transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .overlay(alignment: .bottom) {
                    PersonalizationCapsuleButtonSubComponent(
                        title: "Next",
                        isEnabled: viewModel.canContinue,
                        isLoading: viewModel.isSubmitting,
                        action: next
                    )
                    .padding(.horizontal, 16)
                }
                .background {
                    LinearGradient(
                        colors: [PersonalizationColor.backgroundTop, PersonalizationColor.backgroundBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.94)))
            }
        }
        .environment(\.colorScheme, .dark)
        .alert(
            "Couldn't finish personalization",
            isPresented: Binding(
                get: { viewModel.finishErrorMessage != nil },
                set: { if !$0 { viewModel.finishErrorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.finishErrorMessage ?? "")
        }
    }

    /// The question body for the current step. Small switch kept here since it only routes.
    @ViewBuilder
    private var questionPage: some View {
        switch viewModel.step {
        case .place:
            PersonalizationOptionGridPageSubComponent(
                title: Text("Which place brings you \(Text("calm").personalizationHighlight(PersonalizationColor.sand))?"),
                options: viewModel.places,
                isSelected: viewModel.isPlaceSelected,
                onToggle: viewModel.togglePlace
            )
        case .activity:
            PersonalizationOptionGridPageSubComponent(
                title: Text("How do you love to \(Text("unwind").personalizationHighlight(PersonalizationColor.terracotta))?"),
                options: viewModel.activities,
                isSelected: viewModel.isActivitySelected,
                onToggle: viewModel.toggleActivity
            )
        case .greeting:
            // Rendered as its own layer in `body`.
            EmptyView()
        }
    }

    private func next() {
        Task { await viewModel.next() }
    }
}

#Preview("Place") {
    PersonalizationView(viewModel: PersonalizationViewModel(selectedPlaceIDs: ["beach", "mountain"]))
}

#Preview("Activity") {
    PersonalizationView(viewModel: PersonalizationViewModel(step: .activity, selectedActivityIDs: ["movie"]))
}

#Preview("Greeting") {
    PersonalizationView(viewModel: PersonalizationViewModel(step: .greeting))
}

#Preview("Greeting, personalization already done") {
    PersonalizationView(viewModel: PersonalizationViewModel(step: .greeting, canLeaveGreeting: true))
}
