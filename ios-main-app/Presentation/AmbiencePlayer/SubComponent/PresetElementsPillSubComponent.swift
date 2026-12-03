//
//  PresetElementsPillSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Pill listing what the preset plays (music, scent, light).
///
/// While the preset plays the chips glow lavender; paused, they're grey.
///
/// When the pill is too narrow it shows as many whole chips as fit, so a
/// chip is never cut in half. VoiceOver always reads all of them.
struct PresetElementsPillSubComponent: View {
    let elements: [PresetElement]
    /// The preset is playing.
    var isActive = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Array(stride(from: elements.count, through: 1, by: -1)), id: \.self) { count in
                chips(Array(elements.prefix(count)))
            }
        }
        .foregroundStyle(isActive ? AmbiencePlayerColor.lavender : AmbiencePlayerColor.textDisabled)
        // The chips' own glow.
        .shadow(color: AmbiencePlayerColor.lavender.opacity(isActive ? 0.8 : 0), radius: 4)
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AmbiencePlayerColor.surfaceInset, in: .capsule)
        .clipShape(.capsule)
        .overlay {
            Capsule()
                .strokeBorder(AmbiencePlayerColor.lavender.opacity(isActive ? 0.5 : 0), lineWidth: 1)
        }
        // A soft halo around the pill.
        .shadow(color: AmbiencePlayerColor.lavender.opacity(isActive ? 0.45 : 0), radius: 12)
        .animation(.easeInOut(duration: 0.4), value: isActive)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(elements.map(\.label).joined(separator: ", "))
    }

    private func chips(_ elements: [PresetElement]) -> some View {
        HStack(spacing: 2) {
            ForEach(elements) { element in
                HStack(spacing: 4) {
                    Image(systemName: element.systemImage)
                        .font(.ambienceElementIcon)
                        .frame(minWidth: 26, minHeight: 26)

                    Text(element.label)
                        .font(.ambienceElementLabel)
                        .lineLimit(1)
                }
                .fixedSize()
            }
        }
    }
}

#if DEBUG
#Preview {
    VStack {
        PresetElementsPillSubComponent(elements: PresetPreviewData.elements)
            .frame(width: 224)
        PresetElementsPillSubComponent(elements: PresetPreviewData.elements)
            .frame(width: 123)
        PresetElementsPillSubComponent(elements: PresetPreviewData.elements, isActive: true)
            .frame(width: 224)
    }
    .padding()
    .background(AmbiencePlayerColor.wall)
}
#endif
