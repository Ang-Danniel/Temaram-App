//
//  HumieMascotIllustrationSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// Humie waving a paintbrush, above the empty chat's question. Built from the
/// Figma layers at their design positions in a 123 × 80 frame.
struct HumieMascotIllustrationSubComponent: View {

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(.humieMascotArmLeft)
                .position(x: 31.75, y: 33.5)

            Image(systemName: "paintbrush.pointed.fill")
                .font(.humieMascotBrush)
                .foregroundStyle(HumieChatColor.textDefault)
                .rotationEffect(.degrees(27.56))
                .position(x: 14.19, y: 14.82)

            Image(.humieMascotBody)
                .position(x: 80, y: 45)

            Image(.humieMascotArmRight)
                .position(x: 117.26, y: 61.5)
        }
        .frame(width: 123, height: 80)
        .accessibilityHidden(true)
    }
}

#Preview {
    HumieMascotIllustrationSubComponent()
        .padding()
        .background(HumieChatColor.surfaceBase)
}
