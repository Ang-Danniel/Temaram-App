//
//  PairingDeviceModePageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// "How to Pair?": Humie plugging the cable in, and the steps for
/// putting the device into pairing mode resting just above the "Next" button.
struct PairingDeviceModePageSubComponent: View {
    let instructions: [PairingDeviceInstruction]

    var body: some View {
        PairingDevicePageSubComponent(title: Text("How to Pair?")) {
            Spacer(minLength: 24)

            Image(.pairingModeIllustration)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            Spacer(minLength: 24)

            PairingDeviceSectionSubComponent(label: "Instructions") {
                PairingDeviceInstructionCardSubComponent(instructions: instructions)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 29)
        }
    }
}

#Preview {
    PairingDeviceModePageSubComponent(instructions: PairingDeviceViewModel().instructions)
        .background(PairingDeviceColor.backgroundTop)
}
