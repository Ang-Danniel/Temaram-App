//
//  FocusTimerButtonSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Timer button. With a focus session set, a ring shows how much has played
/// and the countdown sits next to it.
struct FocusTimerButtonSubComponent: View {
    let state: FocusTimerState
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var ringSize: CGFloat = 50
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                ZStack {
                    if state != .off {
                        Circle()
                            .stroke(AmbiencePlayerColor.surfacePressed, lineWidth: 4)
                        Circle()
                            .trim(from: 0, to: state.elapsedFraction)
                            .stroke(
                                AmbiencePlayerColor.timerRing,
                                style: StrokeStyle(lineWidth: 4, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(reduceMotion ? nil : .linear(duration: 1), value: state.elapsedFraction)
                    }

                    Image(systemName: "timer")
                        .font(.ambienceTimerIcon)
                        .foregroundStyle(AmbiencePlayerColor.textDefault)
                        .frame(width: ringSize - 10, height: ringSize - 10)
                        .background(AmbiencePlayerColor.glassButton, in: .circle)
                        .shadow(color: .black.opacity(0.15), radius: 2.5, y: 2)
                }
                .padding(2)
                .frame(width: ringSize, height: ringSize)

                if let remaining = state.remainingSeconds {
                    Text(AmbiencePlayerFormatter.countdown(remaining))
                        .font(.ambienceCountdown)
                        .monospacedDigit()
                        .foregroundStyle(AmbiencePlayerColor.textSecondary)
                        .contentTransition(.numericText(countsDown: true))
                        .animation(reduceMotion ? nil : .default, value: remaining)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Focus timer")
        .accessibilityValue(spokenValue)
        .accessibilityHint("Choose how long the ambience plays")
    }

    private var spokenValue: String {
        guard let remaining = state.remainingSeconds else { return FocusDuration.alwaysOn.title }
        return AmbiencePlayerFormatter.spokenCountdown(remaining)
    }
}

#Preview {
    VStack(spacing: 24) {
        FocusTimerButtonSubComponent(state: .off, action: {})
        FocusTimerButtonSubComponent(state: .counting(remaining: 2737, total: 3600), action: {})
    }
    .padding()
    .background(AmbiencePlayerColor.wall)
}
