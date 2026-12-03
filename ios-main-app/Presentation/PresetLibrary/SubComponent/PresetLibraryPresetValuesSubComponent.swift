//
//  PresetLibraryPresetValuesSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Dashed pill listing what a preset plays. Values that don't fit run off
/// the right edge, as in the design; VoiceOver reads all of them.
struct PresetLibraryPresetValuesSubComponent: View {
    let elements: [PresetElement]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(elements) { element in
                HStack(spacing: 4) {
                    PresetLibraryElementIconSubComponent(kind: element.kind)

                    Text(element.label)
                        .font(.presetLibraryFootnote)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                        .lineLimit(1)
                }
                .fixedSize()
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .clipped()
        .padding(8)
        .overlay {
            Capsule()
                .strokeBorder(
                    PresetLibraryColor.borderSecondary,
                    style: StrokeStyle(lineWidth: 1, dash: [4, 3])
                )
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(elements.map(\.label).joined(separator: ", "))
    }
}

#Preview {
    PresetLibraryPresetValuesSubComponent(elements: [
        PresetElement(kind: .light, label: "Orange Light"),
        PresetElement(kind: .music, label: "Lo-Fi Music"),
        PresetElement(kind: .scent, label: "Citrus Scent")
    ])
    .frame(width: 274)
    .padding()
    .background(.white)
}
