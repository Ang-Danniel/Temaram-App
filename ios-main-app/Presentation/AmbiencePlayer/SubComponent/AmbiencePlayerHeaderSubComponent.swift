//
//  AmbiencePlayerHeaderSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Top panel with the home name on the left and the Room Control pill on the right.
struct AmbiencePlayerHeaderSubComponent: View {
    let homeName: String
    let onHomeTap: () -> Void
    let onHomeControlTap: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Button(action: onHomeTap) {
                HStack(spacing: 4) {
                    Text(homeName)
                    Image(systemName: "chevron.down")
                }
                .font(.ambienceHomeName)
                .foregroundStyle(AmbiencePlayerColor.textDefault)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Choose the rooms this ambience plays in")

            Spacer(minLength: 0)

            Button(action: onHomeControlTap) {
                // Drops to the icon when large text leaves no room for the name.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        Image(systemName: "apple.homekit")
                        Text("Room Control")
                    }
                    Image(systemName: "apple.homekit")
                }
                .font(.ambienceHomeControl)
                .foregroundStyle(AmbiencePlayerColor.textDefault)
                .padding(.horizontal, 12)
                .frame(minHeight: 32)
                .background(AmbiencePlayerColor.glassButton, in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(.white, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Room Control")
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        // A bar like a toolbar: past AX1 it would push the scene off screen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 32)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background {
            UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28)
                .fill(AmbiencePlayerColor.surfaceInset)
                .ignoresSafeArea(edges: .top)
        }
    }
}

#Preview {
    VStack {
        AmbiencePlayerHeaderSubComponent(homeName: "Super Room +1", onHomeTap: {}, onHomeControlTap: {})
        Spacer()
    }
    .background(AmbiencePlayerColor.wall)
}
