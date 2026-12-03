//
//  PairingDeviceConnectingIllustrationSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Humie holding the Bluetooth badge on the line between the phone (left)
/// and the device (right), both running off the screen edges.
///
/// Laid out on the design's 402 × 231 canvas: vector layers come from the
/// asset catalog, while the phone outline and the device lid are plain
/// rounded shapes in the design and are drawn here.
struct PairingDeviceConnectingIllustrationSubComponent: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(.connectingSignalLine)
                .offset(x: 63.5, y: 116.5)
            Image(.connectingDeviceBase)
                .offset(x: 341, y: 171)
            phone
                .offset(x: -64)
            Image(.connectingGround)
                .scaleEffect(x: -1, y: 1)
                .offset(x: 122, y: 218)
            Image(.connectingDeviceBody)
                .offset(x: 326, y: 97)
            deviceLid
                .offset(x: 326, y: 79)
            Image(.connectingDeviceLight)
                .offset(x: 362, y: 160)
            Image(.connectingDeviceLight)
                .offset(x: 378, y: 160)
            Image(.connectingMascot)
                .offset(x: 169.15, y: 89)
        }
        .frame(width: 402, height: 231, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    /// Double outline with a speaker pill at the top.
    private var phone: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 21.347, style: .continuous)
                .strokeBorder(.white, lineWidth: 1.525)
                .frame(width: 128.08, height: 231)
            RoundedRectangle(cornerRadius: 15.248, style: .continuous)
                .strokeBorder(.white, lineWidth: 1.525)
                .frame(width: 117.406, height: 218.802)
                .padding(.top, 6.1)
            Capsule()
                .fill(PairingDeviceColor.iconSubtle)
                .frame(width: 39.644, height: 9.911)
                .padding(.top, 12.2)
        }
    }

    private var deviceLid: some View {
        Capsule()
            .fill(PairingDeviceColor.canvas)
            .overlay {
                Capsule()
                    .strokeBorder(.white, lineWidth: 2)
            }
            .frame(width: 200, height: 35)
    }
}

#Preview {
    PairingDeviceConnectingIllustrationSubComponent()
        .padding(.vertical)
        .background(PairingDeviceColor.backgroundTop)
}
