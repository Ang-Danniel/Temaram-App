//
//  PresetControlsSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Row under the preset name: focus timer, what the preset plays, and play / pause.
struct PresetControlsSubComponent: View {
    let focusTimer: FocusTimerState
    let elements: [PresetElement]
    let isPlaying: Bool
    let onTimerTap: () -> Void
    let onPlayTap: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            FocusTimerButtonSubComponent(state: focusTimer, action: onTimerTap)

            PresetElementsPillSubComponent(elements: elements, isActive: isPlaying)

            Button(action: onPlayTap) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.ambiencePlayIcon)
                    .foregroundStyle(AmbiencePlayerColor.textOnLight)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(minWidth: 64, minHeight: 64)
                    .background(.white, in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "Pause" : "Play")
        }
        .padding(.horizontal, 16)
        // A single fixed-height row: past AX1 the pill would have no room left.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 24) {
        PresetControlsSubComponent(
            focusTimer: .off,
            elements: PresetPreviewData.elements,
            isPlaying: false,
            onTimerTap: {},
            onPlayTap: {}
        )
        PresetControlsSubComponent(
            focusTimer: .counting(remaining: 2737, total: 3600),
            elements: PresetPreviewData.elements,
            isPlaying: true,
            onTimerTap: {},
            onPlayTap: {}
        )
    }
    .background(AmbiencePlayerColor.wall)
}
#endif
