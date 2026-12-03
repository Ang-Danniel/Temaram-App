//
//  PresetLibraryRowSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A preset in a folder's list: its scene, overlapping the row's left edge,
/// its name and a menu.
struct PresetLibraryRowSubComponent: View {
    let preset: PresetModel
    var onOpen: () -> Void = {}
    var onPlay: () -> Void = {}
    var onToggleFavorite: () -> Void = {}
    var onAddToCollection: () -> Void = {}
    /// Set when the list is a collection's, so the preset can be taken out.
    var removeFromCollection: (title: String, action: () -> Void)?
    /// Shown in the menu only when set, i.e. for the user's own presets.
    var onDelete: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 20) {
            PresetLibrarySceneImageSubComponent(url: preset.imageURL)
                .frame(width: 88, height: 110)
                .clipShape(.rect(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 0) {
                Text(preset.title)
                    .font(.presetLibraryPresetName)
                    .foregroundStyle(PresetLibraryColor.textDefault)

                if let subtitle = preset.subtitle {
                    Text(subtitle)
                        .font(.presetLibraryFootnote)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                }
            }
            // One line as designed; a few at accessibility sizes, where one
            // line only fits a word.
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 1)
            .frame(maxWidth: .infinity, alignment: .leading)

            Menu {
                Button("Play", systemImage: "play.fill", action: onPlay)
                Button(
                    preset.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                    systemImage: preset.isFavorite ? "heart.slash" : "heart",
                    action: onToggleFavorite
                )
                Button("Add to Collection", systemImage: "folder.badge.plus", action: onAddToCollection)
                if let removeFromCollection {
                    Button(
                        "Remove from \(removeFromCollection.title)",
                        systemImage: "folder.badge.minus",
                        action: removeFromCollection.action
                    )
                }
                if let onDelete {
                    Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(PresetLibraryColor.textDefault)
                    .frame(width: 42, height: 40)
                    .contentShape(.rect)
            }
            .accessibilityLabel("More")
        }
        .padding(.vertical, 8)
        .padding(.trailing, 16)
        .background(alignment: .trailing) {
            PresetLibraryColor.surfaceInset
                .clipShape(.rect(cornerRadius: 8))
                .padding(.leading, 44)
        }
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .accessibilityAddTraits(.isButton)
    }
}
