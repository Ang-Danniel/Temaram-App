//
//  PairingDeviceInstructionRowSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// One step in the instruction card: an icon and a line of text.
struct PairingDeviceInstructionRowSubComponent: View {
    let instruction: PairingDeviceInstruction

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: instruction.systemImage)
                .font(.body)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)

            Text(instruction.text)
                .font(.satoshi(size: 17, weight: .medium, relativeTo: .body))
                .foregroundStyle(.white)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(minHeight: 54)
    }
}

#Preview {
    PairingDeviceInstructionRowSubComponent(
        instruction: PairingDeviceInstruction(text: "Plug in your device", systemImage: "apple.homekit")
    )
    .background(PairingDeviceColor.surfaceInset)
}
