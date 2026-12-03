//
//  PairingDeviceDiscoveryPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// "Discovered Devices": Humie looking out over the hills, and the devices found nearby.
struct PairingDeviceDiscoveryPageSubComponent: View {
    let devices: [PairingDiscoveredDevice]
    let isSelected: (PairingDiscoveredDevice) -> Bool
    let onSelect: (PairingDiscoveredDevice) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Two columns, or one at accessibility text sizes so names aren't broken mid-word.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        PairingDevicePageSubComponent(title: Text("Discovered Devices")) {
            PairingDeviceDiscoveryIllustrationSubComponent()
                .padding(.top, 34)

            PairingDeviceSectionSubComponent(label: "Device Found") {
                if devices.isEmpty {
                    searchingCard
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(devices) { device in
                            PairingDeviceFoundCardSubComponent(
                                device: device,
                                isSelected: isSelected(device),
                                action: { onSelect(device) }
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            Spacer(minLength: 24)
        }
    }

    /// Shown in place of the cards until something turns up.
    private var searchingCard: some View {
        HStack(spacing: 12) {
            ProgressView()
            Text("Searching for devices…")
                .font(.satoshi(size: 17, weight: .medium, relativeTo: .body))
                .foregroundStyle(.white)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 94, alignment: .leading)
        .background(PairingDeviceColor.surfacePressed, in: .rect(cornerRadius: 32, style: .continuous))
    }
}

#Preview {
    @Previewable @State var selectedID: String?

    PairingDeviceDiscoveryPageSubComponent(
        devices: PairingDeviceViewModel().discoveredDevices,
        isSelected: { $0.id == selectedID },
        onSelect: { selectedID = $0.id }
    )
    .background(PairingDeviceColor.backgroundTop)
}

#Preview("Searching") {
    PairingDeviceDiscoveryPageSubComponent(devices: [], isSelected: { _ in false }, onSelect: { _ in })
        .background(PairingDeviceColor.backgroundTop)
        .environment(\.colorScheme, .dark)
}
