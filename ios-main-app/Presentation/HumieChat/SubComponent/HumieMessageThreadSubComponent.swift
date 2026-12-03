//
//  HumieMessageThreadSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//


//
//  HumieMessageThreadSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

struct HumieMessageThreadSubComponent: View {
    let message: HumieChatMessage
    var isGeneratingMore: Bool = false
    let onToggleFavorite: (PresetModel) -> Void
    let onTryPreset: (PresetModel) -> Void
    let onGenerateMore: () -> Void
    
    private static let placeholderID = "humie-preset-placeholder"
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        VStack(alignment: .leading, spacing: 21) {
            // The user's prompt, on the right.
            HStack {
                Spacer(minLength: 48)
                Text(message.userPrompt)
                    .font(.humieMessage)
                    .foregroundStyle(.white)
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(HumieChatColor.surfaceInset)
                    )
            }
            .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 8) {
                humieReply
                    .padding(.horizontal, 16)

                presetRow
            }
        }
    }

    @ViewBuilder
    private var presetRow: some View {
        // The presets, then a card to generate another.
        if let response = message.response {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(response.presets) { preset in
                            HumiePresetResultCardSubComponent(
                                preset: preset,
                                onFavoriteTap: { onToggleFavorite(preset) },
                                onTryTap: { onTryPreset(preset) }
                            )
                            .id(preset.id)
                        }

                        if isGeneratingMore {
                            HumiePresetPlaceholderCardSubComponent()
                                .id(Self.placeholderID)
                                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.95)))
                        }

                        HumieGeneratePresetCardSubComponent(onTap: onGenerateMore)
                            .disabled(isGeneratingMore)
                            .opacity(isGeneratingMore ? 0.4 : 1)
                    }
                    .padding(.horizontal, 16)
                }
                // Bring the placeholder, then the card that replaces it, into view.
                .onChange(of: isGeneratingMore) { _, isGenerating in
                    guard isGenerating else { return }
                    withAnimation(reduceMotion ? nil : .default) {
                        proxy.scrollTo(Self.placeholderID, anchor: .center)
                    }
                }
                .onChange(of: response.presets.count) {
                    guard let lastID = response.presets.last?.id else { return }
                    withAnimation(reduceMotion ? nil : .default) {
                        proxy.scrollTo(lastID, anchor: .center)
                    }
                }
            }
            .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom)))
        }
    }

    private var humieReply: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(.humieAssistantIcon)
                .accessibilityHidden(true)

            if let response = message.response {
                Text(response.text)
                    .font(.humieMessage)
                    .foregroundStyle(HumieChatColor.textInverse)
            } else {
                Text("Humie is thinking…")
                    .font(.humieMessage)
                    .foregroundStyle(HumieChatColor.textInverse)

                ProgressView()
                    .tint(HumieChatColor.textInverse)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(HumieChatColor.primary)
        )
        .accessibilityElement(children: .combine)
    }
}
