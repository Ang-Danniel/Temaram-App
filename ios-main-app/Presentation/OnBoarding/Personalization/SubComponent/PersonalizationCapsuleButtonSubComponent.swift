//
//  PersonalizationCapsuleButtonSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Full-width pill button. Prominent is white with a dark label ("Next",
/// "Pair Temaram Device"); otherwise it is translucent with a white label.
struct PersonalizationCapsuleButtonSubComponent: View {
    let title: String
    var isProminent = true
    var isEnabled = true
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.satoshi(size: 20, weight: .medium, relativeTo: .title3))
                // A one-line pill: capped at AX1, then shrinks a little to fit.
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(isProminent ? PersonalizationColor.buttonLabel : .white)
                .opacity(isLoading ? 0 : 1)
                .overlay {
                    if isLoading {
                        ProgressView()
                            .tint(isProminent ? PersonalizationColor.buttonLabel : .white)
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(isProminent ? Color.white : PersonalizationColor.translucentSurface, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .opacity(isEnabled ? 1 : 0.5)
        .accessibilityLabel(title)
    }
}

#Preview {
    VStack(spacing: 12) {
        PersonalizationCapsuleButtonSubComponent(title: "Next") {}
        PersonalizationCapsuleButtonSubComponent(title: "Next", isEnabled: false) {}
        PersonalizationCapsuleButtonSubComponent(title: "Next", isLoading: true) {}
        PersonalizationCapsuleButtonSubComponent(title: "I Don’t Have Temaram Device", isProminent: false) {}
    }
    .padding()
    .background(PersonalizationColor.backgroundTop)
}
