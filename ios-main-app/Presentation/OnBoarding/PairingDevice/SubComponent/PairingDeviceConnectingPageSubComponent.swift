//
//  PairingDeviceConnectingPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Shown while the phone connects to the device over Bluetooth: the
/// illustration, a progress bar and a status line underneath.
struct PairingDeviceConnectingPageSubComponent: View {
    let progress: Double

    var body: some View {
        VStack(spacing: 0) {
            PairingDeviceConnectingIllustrationSubComponent()

            ProgressView(value: progress)
                .tint(PairingDeviceColor.connectionProgress)
                .accessibilityLabel("Connecting Device")
                .padding(.horizontal, 16)
                .padding(.top, 76)

            Text("Connecting Device…")
                .font(.satoshi(size: 17, weight: .regular, relativeTo: .body))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.top, 23)
                .accessibilityHidden(true)

            Spacer(minLength: 0)
        }
        // The design places the illustration 159pt below the status bar.
        .padding(.top, 159)
    }
}

#Preview {
    PairingDeviceConnectingPageSubComponent(progress: 0.3)
        .background(PairingDeviceColor.backgroundTop)
        .environment(\.colorScheme, .dark)
}
