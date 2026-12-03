//
//  HapticManager.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import UIKit

/// Plays system haptic feedback from anywhere in the app.
///
/// A singleton on purpose: haptics are fire-and-forget, so there is nothing to
/// inject, mock or build lazily. The generators are created once and reused,
/// and the system skips playback when the user has turned System Haptics off.
///
/// UIKit stays inside this file: callers use `Impact` and `Outcome`, so they
/// don't need to import UIKit.
///
/// **Usage:**
/// ```swift
/// HapticManager.shared.notify(.success)
/// HapticManager.shared.impact(.light)
/// HapticManager.shared.selection()
/// ```
@MainActor
final class HapticManager {

    /// How heavy a tap feels.
    enum Impact {
        case light
        case medium
        case heavy
        case soft
        case rigid
    }

    /// The result of a task the user waited for.
    enum Outcome {
        case success
        case warning
        case error
    }

    static let shared = HapticManager()

    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private var impactGenerators: [Impact: UIImpactFeedbackGenerator] = [:]

    private init() {}

    /// A value changed, e.g. a picker, a toggle or a selectable tile.
    func selection() {
        selectionGenerator.selectionChanged()
    }

    /// A physical tap or collision, e.g. a card snapping into place.
    ///
    /// - Parameters:
    ///   - style: How heavy the tap feels.
    ///   - intensity: Strength from 0 to 1.
    func impact(_ style: Impact = .medium, intensity: CGFloat = 1) {
        impactGenerator(for: style).impactOccurred(intensity: intensity)
    }

    /// The outcome of a task the user waited for: success, warning or error.
    func notify(_ outcome: Outcome) {
        notificationGenerator.notificationOccurred(outcome.feedbackType)
    }

    // MARK: - Private

    private func impactGenerator(for style: Impact) -> UIImpactFeedbackGenerator {
        if let generator = impactGenerators[style] {
            return generator
        }
        let generator = UIImpactFeedbackGenerator(style: style.feedbackStyle)
        impactGenerators[style] = generator
        return generator
    }
}

// MARK: - UIKit Mapping

private extension HapticManager.Impact {
    var feedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .light: .light
        case .medium: .medium
        case .heavy: .heavy
        case .soft: .soft
        case .rigid: .rigid
        }
    }
}

private extension HapticManager.Outcome {
    var feedbackType: UINotificationFeedbackGenerator.FeedbackType {
        switch self {
        case .success: .success
        case .warning: .warning
        case .error: .error
        }
    }
}
