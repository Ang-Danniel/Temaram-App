//
//  PairingDeviceSectionSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// A small label above its content, e.g. "Instructions" or "Device Found".
struct PairingDeviceSectionSubComponent<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.satoshi(size: 17, weight: .bold, relativeTo: .headline))
                .foregroundStyle(PairingDeviceColor.textSubtle)
                .accessibilityAddTraits(.isHeader)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PairingDeviceSectionSubComponent(label: "Instructions") {
        RoundedRectangle(cornerRadius: 28)
            .fill(PairingDeviceColor.surfaceInset)
            .frame(height: 120)
    }
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
