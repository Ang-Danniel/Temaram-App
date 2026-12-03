//
//  PairingDeviceHeaderSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// The header that stays on screen while the pairing body changes:
/// a back button, with the step progress below it on numbered steps.
struct PairingDeviceHeaderSubComponent: View {
    let style: PairingDeviceHeaderStyle
    let progressIndex: Int
    let progressCount: Int
    let onBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.medium))
                    .frame(width: 24, height: 24)
            }
            .accessibilityLabel("Back")
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)

            if style == .progress {
                PairingDeviceProgressSubComponent(current: progressIndex, count: progressCount)
                    .transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: 40) {
        PairingDeviceHeaderSubComponent(style: .back, progressIndex: 0, progressCount: 4, onBack: {})
        PairingDeviceHeaderSubComponent(style: .progress, progressIndex: 1, progressCount: 4, onBack: {})
    }
    .padding()
    .frame(maxHeight: .infinity, alignment: .top)
    .background(PairingDeviceColor.backgroundTop)
    .environment(\.colorScheme, .dark)
}
