//
//  HumieDockSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Humie peeking over a purple hill at the bottom edge, with swipe-up
/// chevrons above. Tapping it opens the Humie chat.
///
/// The hill runs past the bottom of its frame, so place this at the very
/// bottom of a view that ignores the bottom safe area.
struct HumieDockSubComponent: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                SwipeUpChevronsSubComponent()

                ZStack(alignment: .top) {
                    HumieDockShape()
                        .fill(AmbiencePlayerColor.primary)
                        .frame(width: 202.5, height: 108)
                        .offset(y: -6)

                    humieIcon
                        .offset(y: -4)
                }
                .frame(width: 202.5, height: 32, alignment: .top)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ask Humie")
        .accessibilityHint("Opens the Humie chat")
    }

    private var humieIcon: some View {
        Image(.humieAssistantIcon)
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
    }
}

/// Two chevrons pointing up. The light climbs from the lower one to the
/// upper one as both drift up, then settles, over and over: swipe up.
private struct SwipeUpChevronsSubComponent: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            chevrons(isRaised: true)
        } else {
            PhaseAnimator([false, true]) { isRaised in
                chevrons(isRaised: isRaised)
            } animation: { isRaised in
                isRaised
                    ? .easeOut(duration: 0.7)
                    : .easeInOut(duration: 0.6).delay(0.9)
            }
        }
    }

    /// Raised: the upper chevron is lit and both sit 4 pt higher.
    private func chevrons(isRaised: Bool) -> some View {
        VStack(spacing: 2) {
            Image(systemName: "chevron.up")
                .opacity(isRaised ? 1 : 0.35)
            Image(systemName: "chevron.up")
                .opacity(isRaised ? 0.25 : 0.9)
        }
        .font(.ambienceDockChevron)
        .foregroundStyle(AmbiencePlayerColor.textDefault)
        .padding(4)
        .offset(y: reduceMotion ? 0 : (isRaised ? -4 : 0))
    }
}

#Preview {
    VStack {
        Spacer()
        HumieDockSubComponent(action: {})
    }
    .frame(maxWidth: .infinity)
    .ignoresSafeArea(edges: .bottom)
    .background(AmbiencePlayerColor.wall)
}
