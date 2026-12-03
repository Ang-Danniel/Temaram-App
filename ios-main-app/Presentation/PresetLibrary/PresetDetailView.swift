//
//  PresetDetailView.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A preset in full: its scene, notes and how it sets each device, with
/// Play pinned to the bottom.
struct PresetDetailView: View {
    @Bindable var viewModel: PresetLibraryViewModel
    let presetID: PresetModel.ID
    var onPlay: (PresetModel.ID) -> Void = { _ in }

    @State private var isShowingCollections = false

    var body: some View {
        if let preset = viewModel.preset(id: presetID) {
            ScrollView {
                card(preset)
                    .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom) {
                playButton
                    .padding(.horizontal, 16)
            }
            .background {
                LinearGradient(
                    colors: [PresetLibraryColor.backgroundTop, PresetLibraryColor.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .presentationDragIndicator(.visible)
            .task(id: presetID) { await viewModel.loadDetailIfNeeded(presetID) }
            .sheet(isPresented: $isShowingCollections) {
                PresetCollectionPickerView(viewModel: viewModel, presetID: presetID)
            }
        }
    }

    private func card(_ preset: PresetModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            PresetLibrarySceneImageSubComponent(url: preset.imageURL, animatesSVG: true)
                .frame(height: 544)
                .overlay(alignment: .top) { sceneButtons(preset) }

            VStack(alignment: .leading, spacing: 0) {
                Text(preset.title)
                    .font(.presetLibraryPresetName)
                    .foregroundStyle(PresetLibraryColor.textInverse)
                    .accessibilityAddTraits(.isHeader)

                if let subtitle = preset.subtitle {
                    Text(subtitle)
                        .font(.presetLibraryBody)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                }
            }

            if let notes = preset.notes {
                VStack(alignment: .leading, spacing: 8) {
                    sectionTitle("Ambience notes")

                    Text(notes)
                        .font(.presetLibraryBody)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                }
            }

            // The server doesn't describe the settings yet, so the
            // section only shows for presets that come with them.
            if !preset.settings.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    sectionTitle("Device Configuration")

                    ForEach(preset.settings) { setting in
                        PresetDetailSettingRowSubComponent(setting: setting)
                    }
                }
            }
        }
        .padding(16)
        .background(PresetLibraryColor.card, in: .rect(cornerRadius: 8))
    }

    private func sceneButtons(_ preset: PresetModel) -> some View {
        HStack {
            // TODO: Open the preset editor once it is designed.
            Button("Edit", systemImage: "pencil") {}
                .labelStyle(.iconOnly)
                .foregroundStyle(PresetLibraryColor.textDefault)
                .frame(width: 40, height: 40)
                .background(PresetLibraryColor.surfaceInset, in: .circle)

            Button("Add to Collection", systemImage: "folder.badge.plus") {
                isShowingCollections = true
            }
            .labelStyle(.iconOnly)
            .foregroundStyle(PresetLibraryColor.textDefault)
            .frame(width: 40, height: 40)
            .background(PresetLibraryColor.surfaceInset, in: .circle)

            Spacer()

            Button {
                viewModel.toggleFavorite(preset.id)
            } label: {
                // Drops to the heart when large text leaves no room for the word.
                ViewThatFits(in: .horizontal) {
                    Label("Favorite", systemImage: preset.isFavorite ? "heart.fill" : "heart")
                    Label("Favorite", systemImage: preset.isFavorite ? "heart.fill" : "heart")
                        .labelStyle(.iconOnly)
                }
                    .font(.presetLibraryCallout)
                    .foregroundStyle(PresetLibraryColor.textDefault)
                    .padding(.horizontal, 24)
                    .frame(height: 40)
                    .background(PresetLibraryColor.glassButton, in: .capsule)
                    .shadow(color: .black.opacity(0.15), radius: 5, y: 2)
            }
            .accessibilityAddTraits(preset.isFavorite ? .isSelected : [])
        }
        .buttonStyle(.plain)
        // 40 pt buttons over the scene, like a toolbar.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(8)
    }

    private var playButton: some View {
        Button {
            onPlay(presetID)
        } label: {
            Label("Play", systemImage: "play.fill")
                .font(.presetLibraryPlay)
                .foregroundStyle(PresetLibraryColor.textOnLight)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(PresetLibraryColor.card, in: .capsule)
                .shadow(color: .black.opacity(0.25), radius: 12.5, y: -6)
        }
        .buttonStyle(.plain)
    }

    private func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.presetLibraryHeadline)
            .foregroundStyle(PresetLibraryColor.textDisabled)
            .accessibilityAddTraits(.isHeader)
    }
}
