//
//  PairingDeviceFoundCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// A tappable card for one device found nearby, with a radio that fills once it is picked.
struct PairingDeviceFoundCardSubComponent: View {
    let device: PairingDiscoveredDevice
    let isSelected: Bool
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(device.name)
                    .font(.satoshi(size: 17, weight: .bold, relativeTo: .headline))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                PairingDeviceRadioSubComponent(isSelected: isSelected)
                    .padding(10)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 94)
            .background(PairingDeviceColor.surfacePressed, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? PairingDeviceColor.progressActive : PairingDeviceColor.border, lineWidth: 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var isSelected = false

    HStack(spacing: 12) {
        PairingDeviceFoundCardSubComponent(
            device: PairingDiscoveredDevice(id: "lamp", name: "Temaram Lamp"),
            isSelected: isSelected
        ) {
            isSelected.toggle()
        }
        PairingDeviceFoundCardSubComponent(
            device: PairingDiscoveredDevice(id: "hanging", name: "Temaram Hanging Light"),
            isSelected: false
        ) {}
    }
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
