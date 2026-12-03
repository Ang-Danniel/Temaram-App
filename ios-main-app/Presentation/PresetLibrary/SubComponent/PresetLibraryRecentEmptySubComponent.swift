//
//  PresetLibraryRecentEmptySubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Shown in Recently Used before any preset has been played, pointing to
/// the collection to pick one.
struct PresetLibraryRecentEmptySubComponent: View {
    var onBrowse: () -> Void = {}

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "app.badge.clock")
                .font(.scaledSystem(size: 44, relativeTo: .largeTitle))
                .foregroundStyle(PresetLibraryColor.textDisabled)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("Nothing played yet")
                    .font(.presetLibraryHeadline)
                    .foregroundStyle(PresetLibraryColor.textDefault)

                Text("Presets you play show up here.")
                    .font(.presetLibraryBody)
                    .foregroundStyle(PresetLibraryColor.textDisabled)
            }
            .multilineTextAlignment(.center)

            Button(action: onBrowse) {
                Label("Browse Collection", systemImage: "folder.fill")
                    .font(.presetLibraryCallout)
                    .foregroundStyle(PresetLibraryColor.textOnLight)
                    .padding(.horizontal, 24)
                    .frame(minHeight: 44)
                    .background(PresetLibraryColor.card, in: .capsule)
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PresetLibraryRecentEmptySubComponent()
        .background(PresetLibraryColor.backgroundBottom)
        .environment(\.colorScheme, .dark)
}
