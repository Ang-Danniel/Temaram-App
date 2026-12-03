//
//  PairingDeviceDiscoveryIllustrationSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Humie peeking over the hills with binoculars, assembled from the design's
/// two vector layers. The hills are wider than the screen and run off both edges.
struct PairingDeviceDiscoveryIllustrationSubComponent: View {
    var body: some View {
        // The artwork sits in an overlay so its 455pt width can't widen the
        // page; only the height below takes part in layout.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 249)
            .overlay(alignment: .top) {
                ZStack(alignment: .top) {
                    Image(.discoveryHills)
                        .padding(.top, 81)
                    Image(.discoveryMascot)
                        .offset(x: -37)
                }
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    PairingDeviceDiscoveryIllustrationSubComponent()
        .padding(.vertical)
        .background(PairingDeviceColor.backgroundTop)
}
