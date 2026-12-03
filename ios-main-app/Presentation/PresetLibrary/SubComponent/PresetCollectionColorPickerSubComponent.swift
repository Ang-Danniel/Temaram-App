//
//  PresetCollectionColorPickerSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// A row of folder colors to pick from. The chosen one is ringed.
struct PresetCollectionColorPickerSubComponent: View {
    @Binding var selection: PresetCollectionColor

    var body: some View {
        HStack(spacing: 0) {
            ForEach(PresetCollectionColor.selectable, id: \.self) { color in
                let isSelected = color == selection

                Button {
                    selection = color
                } label: {
                    Circle()
                        .fill(color.fill)
                        .frame(width: 36, height: 36)
                        .padding(4)
                        .overlay {
                            Circle()
                                .strokeBorder(PresetLibraryColor.textDefault, lineWidth: 2)
                                .opacity(isSelected ? 1 : 0)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(color.name))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .animation(.snappy, value: selection)
    }
}

#Preview {
    @Previewable @State var color = PresetCollectionColor.sage

    PresetCollectionColorPickerSubComponent(selection: $color)
        .padding()
        .background(PresetLibraryColor.backgroundTop)
}
