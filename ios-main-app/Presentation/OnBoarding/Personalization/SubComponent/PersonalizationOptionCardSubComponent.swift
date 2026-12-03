//
//  PersonalizationOptionCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// A photo card with a checkbox in the corner and its name on a frosted strip.
/// The whole card toggles the selection; a selected card gets a border and a soft glow.
struct PersonalizationOptionCardSubComponent: View {
    let option: PersonalizationOption
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            VStack(alignment: .leading, spacing: 0) {
                PersonalizationCheckboxSubComponent(isSelected: isSelected)
                    .padding(16)

                Spacer(minLength: 0)

                Text(option.name)
                    .font(.lora(size: 20, weight: .semibold, relativeTo: .title3))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    // The card keeps its photo's shape, so the name is capped.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
                        LinearGradient(
                            colors: [.clear, PersonalizationColor.translucentSurface],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
            }
            .aspectRatio(163 / 187, contentMode: .fit)
            .background {
                Image(option.image)
                    .resizable()
                    .scaledToFill()
                    .overlay(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
            }
            .clipShape(.rect(cornerRadius: 32))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 32)
                        .strokeBorder(PersonalizationColor.selectedCardBorder, lineWidth: 1)
                }
            }
            // Selected cards glow softly; drawn outside the clip so it isn't cut off.
            .shadow(color: .white.opacity(isSelected ? 0.25 : 0), radius: 5)
            .contentShape(.rect(cornerRadius: 32))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack(spacing: 12) {
        PersonalizationOptionCardSubComponent(
            option: PersonalizationOption(id: "forest", name: "Forest", image: .placeForest),
            isSelected: false,
            onToggle: {}
        )
        PersonalizationOptionCardSubComponent(
            option: PersonalizationOption(id: "beach", name: "Beach", image: .placeBeach),
            isSelected: true,
            onToggle: {}
        )
    }
    .padding(32)
    .background(PersonalizationColor.backgroundTop)
}
