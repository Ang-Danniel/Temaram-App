//
//  MainViewTransition.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

// MARK: - Animation

extension Animation {
    /// Shared curve for the onboarding → home hand-off. Starts slow so the
    /// reveal reads as "opening up" from the button, then settles quickly.
    static let mainViewHandOff = Animation.timingCurve(0.65, 0, 0.25, 1, duration: 0.9)
}

// MARK: - Circle Reveal

/// A circle that grows from `anchor` until it covers the whole rect.
private struct RevealCircle: Shape {
    var progress: CGFloat
    var anchor: UnitPoint

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    /// How far past the layout rect the circle must reach. The revealed view
    /// draws into the safe areas (status bar, Dynamic Island, home indicator),
    /// which lie outside `rect`, so a circle sized to `rect` alone leaves a
    /// visible arc across the top of the screen.
    private static let overscan: CGFloat = 200

    func path(in rect: CGRect) -> Path {
        // Revealed: stop clipping so nothing drawn outside `rect` is cut off.
        if progress >= 1 {
            return Path(rect.insetBy(dx: -10_000, dy: -10_000))
        }

        let center = CGPoint(
            x: rect.minX + rect.width * anchor.x,
            y: rect.minY + rect.height * anchor.y
        )
        // Distance to the farthest corner of the area including safe-area
        // overscan, so the circle covers the whole screen by the end.
        let bounds = rect.insetBy(dx: -Self.overscan, dy: -Self.overscan)
        let maxRadius = [
            CGPoint(x: bounds.minX, y: bounds.minY),
            CGPoint(x: bounds.maxX, y: bounds.minY),
            CGPoint(x: bounds.minX, y: bounds.maxY),
            CGPoint(x: bounds.maxX, y: bounds.maxY),
        ]
        .map { hypot($0.x - center.x, $0.y - center.y) }
        .max() ?? 0

        let radius = maxRadius * max(progress, 0)
        return Path(ellipseIn: CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2
        ))
    }
}

/// Home: revealed through a circle that opens from the "Get Started" button,
/// while the content inside settles from a slight zoom.
struct CircleRevealTransition: Transition {
    var anchor: UnitPoint = .init(x: 0.5, y: 0.92)

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase.isIdentity ? 1 : 1.08, anchor: anchor)
            .clipShape(RevealCircle(progress: phase.isIdentity ? 1 : 0, anchor: anchor))
    }
}

// MARK: - Recede

/// Onboarding: steps back and dims underneath the incoming screen. It stays
/// opaque so nothing behind it shows through while the circle opens.
struct RecedeTransition: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase.isIdentity ? 1 : 0.92)
            .overlay {
                Color.black
                    .opacity(phase.isIdentity ? 0 : 0.55)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
    }
}

// MARK: - Onboarding Entry

/// Onboarding arriving. Moving forward it opens through a circle like
/// `CircleRevealTransition`; coming back from a later phase it steps forward
/// from underneath instead, the reverse of receding.
///
/// `isGoingBack` is read when the screen comes and goes, not when the
/// transition is attached: SwiftUI keeps the transition a view was inserted
/// with, so swapping `.transition(...)` later has no effect.
struct OnboardingEntryTransition: Transition {
    let isGoingBack: () -> Bool
    var anchor: UnitPoint = .init(x: 0.5, y: 0.92)

    func body(content: Content, phase: TransitionPhase) -> some View {
        let isReturning = isGoingBack()
        let isGone = !phase.isIdentity

        return content
            .scaleEffect(isGone ? (isReturning ? 0.92 : 1.08) : 1, anchor: isReturning ? .center : anchor)
            .overlay {
                Color.black
                    .opacity(isGone && isReturning ? 0.55 : 0)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
            // Progress 1 leaves the content unclipped while stepping forward.
            .clipShape(RevealCircle(progress: isGone && !isReturning ? 0 : 1, anchor: anchor))
    }
}

// MARK: - Onboarding Exit

/// Onboarding leaving the screen. Moving forward it recedes under the next phase;
/// going back (to sign-in, or from pairing to the greeting) it closes into its
/// top-leading back button instead, the reverse of the reveal that opened it.
///
/// Both ways use the same modifiers with different values, so the content keeps
/// its identity whichever way it goes.
struct OnboardingExitTransition: Transition {
    let isGoingBack: () -> Bool

    /// The back button's center within the safe area.
    private static let backButtonAnchor = UnitPoint(x: 0.095, y: 0.03)

    func body(content: Content, phase: TransitionPhase) -> some View {
        let isReturning = isGoingBack()
        let isGone = !phase.isIdentity

        return content
            .scaleEffect(
                isGone ? (isReturning ? 1.08 : 0.92) : 1,
                anchor: isReturning ? Self.backButtonAnchor : .center
            )
            .overlay {
                Color.black
                    .opacity(isGone && !isReturning ? 0.55 : 0)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
            // Progress 1 leaves the content unclipped while receding.
            .clipShape(RevealCircle(progress: isGone && isReturning ? 0 : 1, anchor: Self.backButtonAnchor))
    }
}

extension Transition where Self == CircleRevealTransition {
    static var circleReveal: CircleRevealTransition { CircleRevealTransition() }
}

extension Transition where Self == RecedeTransition {
    static var recede: RecedeTransition { RecedeTransition() }
}
