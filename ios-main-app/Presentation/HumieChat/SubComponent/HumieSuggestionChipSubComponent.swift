//
//  HumieSuggestionChipSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

struct HumieSuggestionChipSubComponent: View {
    let chip: HumieSuggestionChip
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Text(chip.emoji)
                    .accessibilityHidden(true)
                Text(chip.title)
                    .lineLimit(1)
            }
            .font(.humieChip)
            .minimumScaleFactor(0.8)
            // A one-line pill: capped at AX1.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(HumieChatColor.surfaceInset))
        }
        .buttonStyle(.plain)
    }
}
