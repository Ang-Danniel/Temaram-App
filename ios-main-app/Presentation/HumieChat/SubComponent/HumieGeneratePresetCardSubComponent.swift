//
//  HumieGeneratePresetCardSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// Dashed card after the presets that asks Humie for another one.
struct HumieGeneratePresetCardSubComponent: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(.humieGeneratePlus)
                    .accessibilityHidden(true)

                Text("Generate more…")
                    .font(.humieGenerateLabel)
                    .foregroundStyle(.white)
            }
            .frame(width: 240, height: 300)
            .contentShape(.rect(cornerRadius: 28))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        HumieChatColor.borderDefault,
                        style: StrokeStyle(lineWidth: 2, dash: [6, 6])
                    )
            )
            .shadow(color: .white.opacity(0.05), radius: 12.5, x: 1, y: 4)
        }
        .buttonStyle(.plain)
        // Fixed-size card in a horizontal row, so text stops growing at AX1 instead of clipping.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
