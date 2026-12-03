//
//  PersonalizationViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Drives the personalization phase: the two questions, sending the answers,
/// and the greeting that leads into pairing.
@Observable
final class PersonalizationViewModel {

    // MARK: - Navigation

    private(set) var step: PersonalizationStep

    // MARK: - Answers

    private(set) var selectedPlaceIDs: Set<String>
    private(set) var selectedActivityIDs: Set<String>

    /// True while the answers are being sent.
    private(set) var isSubmitting = false

    /// True while "Pair Temaram Device" waits for the hand-off to pairing.
    private(set) var isFinishing = false

    /// Drives the alert shown when finishing personalization failed.
    var finishErrorMessage: String?

    // MARK: - Content

    let places: [PersonalizationOption] = [
        PersonalizationOption(id: "forest", name: "Forest", image: .placeForest),
        PersonalizationOption(id: "beach", name: "Beach", image: .placeBeach),
        PersonalizationOption(id: "mountain", name: "Mountain", image: .placeMountain),
        PersonalizationOption(id: "space", name: "Space", image: .placeSpace),
        PersonalizationOption(id: "cozyCafe", name: "Cozy Cafe", image: .placeCozyCafe),
        PersonalizationOption(id: "spa", name: "Spa", image: .placeSpa)
    ]

    let activities: [PersonalizationOption] = [
        PersonalizationOption(id: "fictionBook", name: "Fiction Book", image: .activityFictionBook),
        PersonalizationOption(id: "movie", name: "Movie", image: .activityMovie),
        PersonalizationOption(id: "art", name: "Art", image: .activityArt),
        PersonalizationOption(id: "music", name: "Music", image: .activityMusic),
        PersonalizationOption(id: "shower", name: "Shower", image: .activityShower),
        PersonalizationOption(id: "journal", name: "Journal", image: .activityJournal)
    ]

    /// Called when the user backs out of the first question, or of the
    /// greeting when it can be left.
    private let onExit: () -> Void

    /// The greeting shown on its own, for a user whose personalization is
    /// already done: it has a back button that leads to sign-in.
    private let canLeaveGreeting: Bool

    /// Called when the user taps "Pair Temaram Device" on the greeting.
    /// The user stays on the greeting when the returned result failed.
    private let onPairDevice: () async -> ProcessResultData<Void>

    // MARK: - Initializer

    init(
        step: PersonalizationStep = .place,
        selectedPlaceIDs: Set<String> = [],
        selectedActivityIDs: Set<String> = [],
        canLeaveGreeting: Bool = false,
        onExit: @escaping () -> Void = {},
        onPairDevice: @escaping () async -> ProcessResultData<Void> = { ProcessResultData(message: "", data: ()) }
    ) {
        self.step = step
        self.selectedPlaceIDs = selectedPlaceIDs
        self.selectedActivityIDs = selectedActivityIDs
        self.canLeaveGreeting = canLeaveGreeting
        self.onExit = onExit
        self.onPairDevice = onPairDevice
    }

    // MARK: - Derived State

    /// Shown on every question, and on the greeting when it can be left. On
    /// the first question and on such a greeting it leads back to sign-in.
    var showsBackButton: Bool {
        step.questionIndex != nil || (step == .greeting && canLeaveGreeting)
    }

    var canContinue: Bool {
        switch step {
        case .place: !selectedPlaceIDs.isEmpty
        case .activity: !selectedActivityIDs.isEmpty && !isSubmitting
        case .greeting: false
        }
    }

    // MARK: - Navigation Actions

    func next() async {
        guard canContinue else { return }
        switch step {
        case .place:
            go(to: .activity)
        case .activity:
            await finishPersonalization()
        case .greeting:
            break
        }
    }

    func back() {
        guard showsBackButton else { return }
        guard step != .greeting else {
            onExit()
            return
        }
        guard let previous = PersonalizationStep(rawValue: step.rawValue - 1) else {
            onExit()
            return
        }
        go(to: previous)
    }

    // MARK: - Selection Actions

    func togglePlace(_ option: PersonalizationOption) {
        selectedPlaceIDs.formSymmetricDifference([option.id])
        HapticManager.shared.selection()
    }

    func toggleActivity(_ option: PersonalizationOption) {
        selectedActivityIDs.formSymmetricDifference([option.id])
        HapticManager.shared.selection()
    }

    func isPlaceSelected(_ option: PersonalizationOption) -> Bool {
        selectedPlaceIDs.contains(option.id)
    }

    func isActivitySelected(_ option: PersonalizationOption) -> Bool {
        selectedActivityIDs.contains(option.id)
    }

    // MARK: - Finish

    /// Sends the answers, then shows the greeting.
    ///
    /// - Note: Dummy for now. The answers are collected but not sent anywhere yet;
    ///   swap the marked line for a use case call once the backend endpoint exists.
    func finishPersonalization() async {
        isSubmitting = true
        defer { isSubmitting = false }

        let answers = PersonalizationAnswers(
            placeIDs: selectedPlaceIDs,
            activityIDs: selectedActivityIDs
        )
        // TODO: Send `answers` to the backend (e.g. `submitPersonalizationUseCase.execute(answers)`).
        _ = answers

        go(to: .greeting)
    }

    // MARK: - Greeting Actions

    func pairDevice() async {
        guard !isFinishing else { return }
        isFinishing = true
        defer { isFinishing = false }

        let result = await onPairDevice()
        if !result.success {
            finishErrorMessage = result.message
            HapticManager.shared.notify(.error)
        }
    }

    /// "I Don't Have Temaram Device". Does nothing for now, by design.
    func continueWithoutDevice() {}

    // MARK: - Private

    private func go(to destination: PersonalizationStep) {
        guard destination != step else { return }
        withAnimation(.smooth(duration: 0.4)) {
            step = destination
        }
    }
}
