//
//  PersonalizationCheckboxSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// The rounded square in a card's corner: filled with a check when selected, outlined otherwise.
struct PersonalizationCheckboxSubComponent: View {
    let isSelected: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(isSelected ? PersonalizationColor.checkboxSelected : .clear)
            .strokeBorder(isSelected ? .clear : PersonalizationColor.checkboxBorder, lineWidth: 1)
            .overlay {
                if isSelected {
                    Image(systemName: "checkmark")
                        // Fixed: the glyph sits in a fixed box and isn't read out.
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.black)
                }
            }
            .frame(width: 22, height: 22)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 16) {
        PersonalizationCheckboxSubComponent(isSelected: false)
        PersonalizationCheckboxSubComponent(isSelected: true)
    }
    .padding()
    .background(PersonalizationColor.backgroundTop)
}
