//
//  HumiePresetPlaceholderCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import SwiftUI

/// Stands in for a preset card while Humie generates it, sized like
/// `HumiePresetResultCardSubComponent` so the row doesn't jump on swap.
struct HumiePresetPlaceholderCardSubComponent: View {

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(HumieChatColor.textDefault)

            Text("Generating…")
                .font(.humieGenerateLabel)
                .foregroundStyle(HumieChatColor.textDefault)
        }
        .frame(width: 240, height: 300)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(HumieChatColor.surfaceInset)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(HumieChatColor.placeholderBorder, lineWidth: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Generating preset")
        // Fixed-size card in a horizontal row, so text stops growing at AX1 instead of clipping.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

#Preview {
    HumiePresetPlaceholderCardSubComponent()
        .padding()
        .background(HumieChatColor.surfaceBase)
}
