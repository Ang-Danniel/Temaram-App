//
//  TemaramControlScentIntensityPickerSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Low / Mid / High picker for the scent strength.
struct TemaramControlScentIntensityPickerSubComponent: View {

    @Binding var selection: TemaramControlScentIntensity

    @Namespace private var selectionNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TemaramControlScentIntensity.allCases) { level in
                Button {
                    guard level != selection else { return }
                    HapticManager.shared.selection()
                    withAnimation(.snappy) { selection = level }
                } label: {
                    Text(level.title)
                        .font(.roomControlCardDetail)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background {
                            if selection == level {
                                selectionPill
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == level ? .isSelected : [])
            }
        }
        .padding(4)
        .background(RoomControlColor.surfacePressed, in: .rect(cornerRadius: 16))
    }

    /// Slides to the picked level; with Reduce Motion it fades in place instead.
    @ViewBuilder
    private var selectionPill: some View {
        let pill = RoundedRectangle(cornerRadius: 12)
            .fill(RoomControlColor.surfaceInset)
        if reduceMotion {
            pill.transition(.opacity)
        } else {
            pill.matchedGeometryEffect(id: "selection", in: selectionNamespace)
        }
    }
}

#Preview {
    @Previewable @State var selection = TemaramControlScentIntensity.low
    TemaramControlScentIntensityPickerSubComponent(selection: $selection)
        .padding()
        .background(RoomControlColor.surfaceInset)
}
