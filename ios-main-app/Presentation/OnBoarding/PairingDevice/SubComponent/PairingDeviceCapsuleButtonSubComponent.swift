//
//  PairingDeviceCapsuleButtonSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Full-width pill button. Prominent is white with a dark label ("Next",
/// "Let’s Start"); otherwise it is translucent with a white label.
struct PairingDeviceCapsuleButtonSubComponent: View {
    let title: String
    var isProminent = true
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.satoshi(size: 20, weight: .medium, relativeTo: .title3))
                // A one-line pill: capped at AX1, then shrinks a little to fit.
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(isProminent ? PairingDeviceColor.buttonLabel : .white)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(isProminent ? Color.white : PairingDeviceColor.translucentSurface, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(title)
    }
}

#Preview {
    VStack(spacing: 12) {
        PairingDeviceCapsuleButtonSubComponent(title: "Next") {}
        PairingDeviceCapsuleButtonSubComponent(title: "Next", isEnabled: false) {}
        PairingDeviceCapsuleButtonSubComponent(title: "3rd-party device", isProminent: false) {}
    }
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
