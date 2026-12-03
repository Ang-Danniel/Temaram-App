//
//  PresetLibraryElementIconSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The round icon for a light, music or scent element, in the small size
/// used in a card's pill or the large size used in a preset's detail.
struct PresetLibraryElementIconSubComponent: View {
    enum Size {
        /// 26 pt, in a card's pill.
        case small
        /// 40 pt, in a preset's device configuration.
        case large
    }

    let kind: PresetElement.Kind
    var size: Size = .small

    var body: some View {
        let diameter: CGFloat = size == .small ? 26 : 40

        symbol
            .frame(width: diameter, height: diameter)
            .background {
                switch (kind, size) {
                case (.light, _):
                    Circle().fill(PresetLibraryColor.lightIcon)
                case (_, .large):
                    Circle().strokeBorder(PresetLibraryColor.borderDefault, lineWidth: 1.5)
                case (_, .small):
                    EmptyView()
                }
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var symbol: some View {
        switch (kind, size) {
        case (.light, .small):
            // The bulb and its base are separate layers in the design.
            ZStack(alignment: .topLeading) {
                Image(.presetLibraryLightBulb)
                Image(.presetLibraryLightBase)
                    .offset(x: 1.32, y: 8.61)
            }
            .frame(width: 6, height: 10.71, alignment: .topLeading)
        case (.light, .large):
            ZStack(alignment: .topLeading) {
                Image(.presetDetailLightBulb)
                Image(.presetDetailLightBase)
                    .offset(x: 2.03, y: 13.24)
            }
            .frame(width: 9.23, height: 16.47, alignment: .topLeading)
        case (.music, .small):
            Image(.presetLibraryMusic)
        case (.music, .large):
            Image(.presetDetailMusic)
        case (.scent, .small):
            Image(.presetLibraryScent)
        case (.scent, .large):
            Image(.presetDetailScent)
        }
    }
}

#Preview {
    HStack {
        ForEach([PresetElement.Kind.light, .music, .scent], id: \.self) { kind in
            PresetLibraryElementIconSubComponent(kind: kind)
            PresetLibraryElementIconSubComponent(kind: kind, size: .large)
        }
    }
    .padding()
    .background(.white)
}
