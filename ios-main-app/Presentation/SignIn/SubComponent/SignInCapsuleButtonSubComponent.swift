//
//  SignInCapsuleButtonSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// The white full-width "Continue with Apple" button. Shows a spinner while busy,
/// keeping its size so the layout doesn't jump.
struct SignInCapsuleButtonSubComponent: View {
    let title: String
    let systemImage: String
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.titleAndIcon)
                .font(.satoshi(size: 20, weight: .medium, relativeTo: .title3))
                // A one-line pill: capped at AX1, then shrinks a little to fit.
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(SignInColor.buttonLabel)
                .opacity(isLoading ? 0 : 1)
                .overlay {
                    if isLoading {
                        ProgressView()
                            .tint(SignInColor.buttonLabel)
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(.white, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .accessibilityLabel(title)
    }
}

#Preview {
    VStack(spacing: 16) {
        SignInCapsuleButtonSubComponent(title: "Continue with Apple", systemImage: "apple.logo") {}
        SignInCapsuleButtonSubComponent(title: "Continue with Apple", systemImage: "apple.logo", isLoading: true) {}
    }
    .padding()
    .background(SignInColor.background)
}
