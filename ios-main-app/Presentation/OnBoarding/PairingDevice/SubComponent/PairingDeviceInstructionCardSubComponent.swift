//
//  PairingDeviceInstructionCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// The rounded card listing the pairing-mode steps, with a divider between rows.
struct PairingDeviceInstructionCardSubComponent: View {
    let instructions: [PairingDeviceInstruction]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(instructions) { instruction in
                PairingDeviceInstructionRowSubComponent(instruction: instruction)
                    .overlay(alignment: .bottom) {
                        if instruction.id != instructions.last?.id {
                            Rectangle()
                                .fill(PairingDeviceColor.border)
                                .frame(height: 1)
                        }
                    }
            }
        }
        .padding(8)
        .background(PairingDeviceColor.surfaceInset, in: .rect(cornerRadius: 28, style: .continuous))
    }
}

#Preview {
    PairingDeviceInstructionCardSubComponent(instructions: [
        PairingDeviceInstruction(text: "Plug in your device", systemImage: "apple.homekit"),
        PairingDeviceInstruction(text: "Hold the button for 5 seconds", systemImage: "apple.homekit")
    ])
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
