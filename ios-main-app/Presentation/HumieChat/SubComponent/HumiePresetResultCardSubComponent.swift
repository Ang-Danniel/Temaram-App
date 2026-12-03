//
//  HumiePresetResultCardSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// A preset Humie made: its scene, a heart and Try on top, and its name and
/// what it plays on a blurred strip at the bottom.
struct HumiePresetResultCardSubComponent: View {
    let preset: PresetModel
    let onFavoriteTap: () -> Void
    let onTryTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onFavoriteTap) {
                    Image(systemName: preset.isFavorite ? "heart.fill" : "heart")
                        .font(.humieFavoriteIcon)
                        .foregroundStyle(HumieChatColor.textDefault)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(HumieChatColor.glassButton))
                        .contentShape(.circle.inset(by: -2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Favorite")
                .accessibilityAddTraits(preset.isFavorite ? .isSelected : [])

                Spacer()

                Button(action: onTryTap) {
                    HumiePillLabelSubComponent(title: "Try", systemImage: "play.fill")
                }
                .buttonStyle(.plain)
                .accessibilityHint("Plays this preset")
            }
            .padding(16)

            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 0) {
                Text(preset.title)
                    .font(.humieCardTitle)
                    .lineLimit(1)
                Text(preset.elementSummary)
                    .font(.humieCardSubtitle)
                    .lineLimit(2)
            }
            .foregroundStyle(HumieChatColor.textDefault)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 15)
            .frame(height: 96, alignment: .top)
            .background(bottomStrip)
        }
        .frame(width: 240, height: 300)
        .background(scene)
        .clipShape(.rect(cornerRadius: 28, style: .continuous))
        // Fixed-size card in a horizontal row, so text stops growing at AX1 instead of clipping.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private var scene: some View {
        if let imageURL = preset.imageURL {
            RemoteImageView(
                url: imageURL.absoluteString,
                size: .custom(width: 240, height: 300),
                cornerRadius: 0
            )
            .accessibilityHidden(true)
        } else {
            HumieChatColor.surfaceInset
                .frame(width: 240, height: 300)
        }
    }

    /// Blur that fades in from the top, darkened towards the bottom.
    private var bottomStrip: some View {
        let fade = LinearGradient(
            colors: [.clear, .black],
            startPoint: .top,
            endPoint: .bottom
        )
        return ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .mask(fade)
            LinearGradient(
                colors: [Color.gray.opacity(0), HumieChatColor.surfaceInset.opacity(0.5)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .environment(\.colorScheme, .dark)
    }
}
