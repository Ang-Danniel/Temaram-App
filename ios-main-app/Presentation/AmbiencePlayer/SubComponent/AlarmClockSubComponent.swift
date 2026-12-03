//
//  AlarmClockSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Metal desk clock showing the next alarm, drawn at its 68.5 × 34 pt design
/// size. The whole scene scales it, so the digits use a fixed size on purpose.
///
/// Tapping it calls `onTap`; the player uses that to open the schedule.
struct AlarmClockSubComponent: View {
    let time: String
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            clock
                // The clock is smaller than a comfortable touch target, so
                // the tappable area reaches a little past its edges.
                .contentShape(.rect.inset(by: -8))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Alarm")
        .accessibilityValue(time)
        .accessibilityHint("Opens your schedule")
        .accessibilityAddTraits(.isButton)
    }

    private var clock: some View {
        ZStack(alignment: .topLeading) {
            // Body.
            RoundedRectangle(cornerRadius: 3)
                .fill(
                    LinearGradient(
                        colors: AmbiencePlayerColor.clockMetal,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Lit top face.
            UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 3)
                .fill(.white.opacity(0.85))
                .frame(height: 5)

            // Snooze button on top.
            Capsule()
                .fill(AmbiencePlayerColor.clockMetal[2])
                .frame(width: 8, height: 2.5)
                .offset(x: 54, y: 1)

            // Display.
            Rectangle()
                .fill(AmbiencePlayerColor.clockScreen)
                .overlay {
                    Text(time)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(AmbiencePlayerColor.clockDigits)
                }
                .frame(width: 57, height: 24)
                .offset(x: 6, y: 7)
        }
        .frame(width: 68.5, height: 34)
        .background(alignment: .topLeading) {
            // Shadow cast across the desk.
            RoundedRectangle(cornerRadius: 6)
                .fill(.black.opacity(0.45))
                .frame(width: 80, height: 22)
                .blur(radius: 4)
                .offset(x: 8, y: 16)
        }
    }
}

#Preview {
    AlarmClockSubComponent(time: "06:00")
        .padding(40)
        .background(AmbiencePlayerColor.deskLight)
}
