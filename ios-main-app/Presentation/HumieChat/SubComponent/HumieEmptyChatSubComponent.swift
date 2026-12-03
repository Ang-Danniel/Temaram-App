//
//  HumieEmptyChatSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// Before the first prompt: Humie asks how to rest, with four suggestions
/// in two rows above the input panel.
struct HumieEmptyChatSubComponent: View {
    let suggestions: [HumieSuggestionChip]
    let onSelectSuggestion: (HumieSuggestionChip) -> Void

    var body: some View {
        // Scrolls only when large text no longer fits above the input bar.
        ViewThatFits(in: .vertical) {
            content
            ScrollView {
                content
            }
            .scrollIndicators(.hidden)
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 16) {
                HumieMascotIllustrationSubComponent()

                Text("How would you like to\nrest tonight?")
                    .font(.humieEmptyTitle)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(HumieChatColor.textDefault)
                    .lineSpacing(5)
            }
            .padding(.horizontal, 16)

            Spacer()

            VStack(alignment: .leading, spacing: 7) {
                chipRow(suggestions.prefix(2))
                chipRow(suggestions.dropFirst(2).prefix(2))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 51)
        }
    }

    private func chipRow(_ chips: ArraySlice<HumieSuggestionChip>) -> some View {
        // Long titles at large text sizes wrap the second chip onto its own line.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { chipButtons(chips) }
            VStack(alignment: .leading, spacing: 7) { chipButtons(chips) }
        }
    }

    private func chipButtons(_ chips: ArraySlice<HumieSuggestionChip>) -> some View {
        ForEach(chips) { chip in
            HumieSuggestionChipSubComponent(chip: chip) {
                onSelectSuggestion(chip)
            }
        }
    }
}
