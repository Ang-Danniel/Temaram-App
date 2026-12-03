//
//  PairingDeviceProgressSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Segmented progress: the current step is a long teal bar, the others short dashes.
struct PairingDeviceProgressSubComponent: View {
    let current: Int
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? PairingDeviceColor.progressActive : PairingDeviceColor.progressInactive)
                    .frame(width: index == current ? 64 : 12, height: 4)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Step \(current + 1) of \(count)")
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        ForEach(0..<4, id: \.self) { index in
            PairingDeviceProgressSubComponent(current: index, count: 4)
        }
    }
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
