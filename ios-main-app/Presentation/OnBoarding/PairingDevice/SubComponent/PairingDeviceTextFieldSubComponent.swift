//
//  PairingDeviceTextFieldSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Rounded input field whose label sits inside as a placeholder and moves
/// above the text once the field has focus or a value. Secure fields get an
/// eye button to show or hide what was typed.
struct PairingDeviceTextFieldSubComponent: View {
    let label: String
    @Binding var text: String
    var isSecure = false

    @State private var isRevealed = false
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                if showsFloatingLabel {
                    Text(label)
                        .font(.satoshi(size: 12, weight: .medium, relativeTo: .caption))
                        .foregroundStyle(PairingDeviceColor.textSubtle)
                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom)))
                        .accessibilityHidden(true)
                }

                field
                    // Pairing never asks for an account login, so keep Password
                    // AutoFill out of every field. Without a content type it reads
                    // labels like "Name" as a username, and a secure field as a login
                    // password, then offers the keychain or to save to it. There's
                    // no "none" type; a one-time code is the usual opt-out.
                    .textContentType(.oneTimeCode)
                    .font(.satoshi(size: 17, weight: .regular, relativeTo: .body))
                    .foregroundStyle(.white)
                    .tint(PairingDeviceColor.focusIndicator)
                    .focused($isFocused)
            }

            if isSecure {
                Button(
                    isRevealed ? "Hide Password" : "Show Password",
                    systemImage: isRevealed ? "eye.slash.fill" : "eye.fill"
                ) {
                    isRevealed.toggle()
                }
                .labelStyle(.iconOnly)
                .font(.body)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .contentTransition(.symbolEffect(.replace))
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, isSecure ? 14 : 16)
        .padding(.vertical, 8)
        .frame(minHeight: 73)
        // A pill-shaped field: capped so it stays one comfortable row.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(PairingDeviceColor.surfaceInset, in: shape)
        .overlay { focusIndicator }
        .contentShape(shape)
        .onTapGesture { isFocused = true }
        .animation(.snappy, value: showsFloatingLabel)
        .animation(.snappy, value: isFocused)
    }

    private var showsFloatingLabel: Bool {
        isFocused || !text.isEmpty
    }

    /// Hides the placeholder while the label is floating above the text.
    private var prompt: Text {
        Text(showsFloatingLabel ? "" : label)
            .foregroundStyle(PairingDeviceColor.textSubtle)
    }

    @ViewBuilder
    private var field: some View {
        if isSecure && !isRevealed {
            SecureField(label, text: $text, prompt: prompt)
        } else {
            TextField(label, text: $text, prompt: prompt)
        }
    }

    /// The design's 2pt bottom border: the outline's lower curve, fading out up the sides.
    private var focusIndicator: some View {
        shape
            .strokeBorder(PairingDeviceColor.focusIndicator, lineWidth: 2)
            .mask {
                LinearGradient(
                    stops: [.init(color: .clear, location: 0.55), .init(color: .black, location: 1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .opacity(isFocused ? 1 : 0)
            .allowsHitTesting(false)
    }
}

#Preview {
    @Previewable @State var ssid = "SwiftFun"
    @Previewable @State var password = ""

    VStack(spacing: 12) {
        PairingDeviceTextFieldSubComponent(label: "SSID", text: $ssid)
        PairingDeviceTextFieldSubComponent(label: "Password", text: $password, isSecure: true)
    }
    .padding(37)
    .frame(maxHeight: .infinity)
    .background(PairingDeviceColor.backgroundTop)
    .environment(\.colorScheme, .dark)
}
