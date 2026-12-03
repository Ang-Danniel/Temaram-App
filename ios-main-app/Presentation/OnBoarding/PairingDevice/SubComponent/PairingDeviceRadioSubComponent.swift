//
//  PairingDeviceRadioSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// A 22pt radio: a thin outline, filled with a teal dot when selected.
///
/// Drawn rather than taken from the design's SVG, which only has the unselected state.
struct PairingDeviceRadioSubComponent: View {
    let isSelected: Bool

    var body: some View {
        Circle()
            .strokeBorder(isSelected ? PairingDeviceColor.progressActive : PairingDeviceColor.radioBorder, lineWidth: 1)
            .overlay {
                if isSelected {
                    Circle()
                        .fill(PairingDeviceColor.progressActive)
                        .padding(5)
                        .transition(.scale)
                }
            }
            .frame(width: 22, height: 22)
            .animation(.snappy, value: isSelected)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 24) {
        PairingDeviceRadioSubComponent(isSelected: false)
        PairingDeviceRadioSubComponent(isSelected: true)
    }
    .padding()
    .background(PairingDeviceColor.surfacePressed)
}
