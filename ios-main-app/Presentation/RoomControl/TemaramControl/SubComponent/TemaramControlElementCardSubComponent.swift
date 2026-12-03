//
//  TemaramControlElementCardSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A card for one part of the device (light, scent, audio): its name, what it
/// is set to, an on/off switch, and its control below.
struct TemaramControlElementCardSubComponent<Content: View>: View {

    let title: String
    let detail: String
    @Binding var isOn: Bool
    /// Opens the picker for `detail`. Without it, the detail is plain text.
    var onDetailTap: (() -> Void)?
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Title and detail side by side, or stacked at accessibility text sizes
    /// so neither is squeezed into a few letters.
    private var titleLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 8) {
                titleLayout {
                    Text(title)
                        .font(.roomControlCardTitle)
                        .foregroundStyle(.white)

                    detailLabel
                }

                Spacer(minLength: 8)

                Toggle(title, isOn: $isOn.animation(.snappy).playingHaptic { HapticManager.shared.impact(.light) })
                    .labelsHidden()
                    .tint(RoomControlColor.primary)
            }

            content
                .opacity(isOn ? 1 : 0.4)
                .disabled(!isOn)
        }
        .padding(16)
        .background(RoomControlColor.surfaceInset, in: .rect(cornerRadius: 28))
    }

    @ViewBuilder
    private var detailLabel: some View {
        let label = Text("\(detail) \(Image(systemName: "chevron.right"))")
            .font(.roomControlCardDetail)
            .foregroundStyle(RoomControlColor.textSubtle)
            .lineLimit(1)

        if let onDetailTap {
            Button(action: onDetailTap) {
                label
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title) \(detail)")
        } else {
            label
        }
    }
}
