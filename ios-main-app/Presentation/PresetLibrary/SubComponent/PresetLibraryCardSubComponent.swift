//
//  PresetLibraryCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A preset card in the carousel: its scene, name, the line under it and
/// what it plays.
///
/// The scene has the player window's exact size, so the transition can
/// scale the whole card until its scene sits precisely on the window.
struct PresetLibraryCardSubComponent: View {
    let preset: PresetModel
    /// The white card, texts and pill. The scene is always drawn.
    var chrome: CGFloat = 1
    /// Plays an SVG scene's animation. Off for the card in flight, which is
    /// gone again before a web view would have loaded.
    var animatesSVG = false
    var onImageFrame: ((CGRect) -> Void)?

    /// Same as the player's window in its design space.
    static let imageSize = CGSize(width: 274, height: 446)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PresetLibrarySceneImageSubComponent(url: preset.imageURL, animatesSVG: animatesSVG)
                .frame(width: Self.imageSize.width, height: Self.imageSize.height)
                .onGeometryChange(for: CGRect.self) { geometry in
                    geometry.frame(in: .global)
                } action: { frame in
                    onImageFrame?(frame)
                }

            VStack(alignment: .leading, spacing: 0) {
                Text(preset.title)
                    .font(.presetLibraryPresetName)
                    .foregroundStyle(PresetLibraryColor.textInverse)

                // A blank line keeps every card the same height, which the
                // transition's hero relies on.
                Text(preset.subtitle ?? " ")
                    .font(.presetLibraryBody)
                    .foregroundStyle(PresetLibraryColor.textDisabled)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: Self.imageSize.width, alignment: .leading)
            .opacity(chrome)

            PresetLibraryPresetValuesSubComponent(elements: preset.elements)
                .frame(width: Self.imageSize.width)
                .opacity(chrome)
        }
        // The card is as wide as the player's window and every card must be
        // the same height for the transition, so its text is capped.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(14)
        .background(PresetLibraryColor.card.opacity(chrome), in: .rect(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }
}
