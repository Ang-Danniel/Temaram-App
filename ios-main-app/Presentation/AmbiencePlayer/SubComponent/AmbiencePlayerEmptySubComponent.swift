//
//  AmbiencePlayerEmptySubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Takes the place of the preset name and controls while nothing has been
/// played yet. Browse opens the library, the same as tapping the window.
struct AmbiencePlayerEmptySubComponent: View {
    /// The last played preset is still being looked up.
    var isLoading = false

    @Environment(\.ambienceWindowTap) private var onBrowse

    var body: some View {
        VStack(spacing: 16) {
            if isLoading {
                ProgressView()
                    .tint(AmbiencePlayerColor.textSubtle)
                    .frame(maxWidth: .infinity, minHeight: 64)
            } else {
                PresetSummarySubComponent(
                    title: String(localized: "Nothing playing"),
                    subtitle: String(localized: "Pick a preset to begin.")
                )

                Button {
                    onBrowse?()
                } label: {
                    Label("Browse", systemImage: "square.stack.fill")
                        .font(.ambienceApply)
                        .foregroundStyle(AmbiencePlayerColor.textOnLight)
                        .padding(.horizontal, 24)
                        .frame(minHeight: 56)
                        .background(.white, in: .capsule)
                }
                .buttonStyle(.plain)
                .disabled(onBrowse == nil)
            }
        }
        .padding(.horizontal, 32)
    }
}

#Preview("Empty") {
    AmbiencePlayerEmptySubComponent()
        .environment(\.ambienceWindowTap, {})
        .padding(.vertical)
        .background(AmbiencePlayerColor.wall)
}

#Preview("Loading") {
    AmbiencePlayerEmptySubComponent(isLoading: true)
        .padding(.vertical)
        .background(AmbiencePlayerColor.wall)
}
