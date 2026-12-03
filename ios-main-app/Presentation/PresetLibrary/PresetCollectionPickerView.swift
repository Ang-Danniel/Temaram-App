//
//  PresetCollectionPickerView.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// The Add to Collection sheet: the user's collections, each with a
/// checkmark for whether the preset is in it, and a row to make a new one
/// with the preset already inside.
///
/// Each tap is saved straight away, so Done only closes the sheet.
struct PresetCollectionPickerView: View {
    @Bindable var viewModel: PresetLibraryViewModel
    let presetID: PresetModel.ID

    @Environment(\.dismiss) private var dismiss
    @State private var isShowingNewCollection = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if let preset = viewModel.preset(id: presetID) {
                        Text(preset.title)
                            .font(.presetLibraryBody)
                            .foregroundStyle(PresetLibraryColor.textDisabled)
                            .padding(.bottom, 8)
                    }

                    newCollectionRow

                    ForEach(viewModel.userCollections) { collection in
                        collectionRow(collection)
                    }

                    if viewModel.userCollections.isEmpty {
                        Text("You haven't made a collection yet. Make one to group presets you play together.")
                            .font(.presetLibraryFootnote)
                            .foregroundStyle(PresetLibraryColor.textDisabled)
                            .padding(.top, 8)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.presetLibraryFootnote)
                            .foregroundStyle(PresetLibraryColor.borderSecondary)
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
                .animation(.snappy, value: viewModel.userCollections)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background {
                LinearGradient(
                    colors: [PresetLibraryColor.backgroundTop, PresetLibraryColor.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .navigationTitle("Add to Collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .presentationDetents([.medium, .large])
        .presentationBackground(PresetLibraryColor.backgroundTop)
        .sheet(isPresented: $isShowingNewCollection) {
            PresetCollectionFormView(mode: .create) { name, color in
                await viewModel.createCollection(name: name, color: color, adding: presetID)
            }
        }
    }

    private var newCollectionRow: some View {
        Button {
            isShowingNewCollection = true
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "folder.badge.plus")
                    .font(.title2)
                    .foregroundStyle(PresetLibraryColor.textDisabled)
                    .frame(width: 32)

                Text("New Collection")
                    .font(.presetLibraryBodyEmphasized)
                    .foregroundStyle(PresetLibraryColor.textDefault)

                Spacer(minLength: 0)
            }
            .padding(16)
            .background(PresetLibraryColor.surfaceInset, in: .rect(cornerRadius: 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func collectionRow(_ collection: PresetCollection) -> some View {
        let isIncluded = collection.presetIDs.contains(presetID)
        let count = collection.presetIDs.count

        return Button {
            toggle(collection, isIncluded: isIncluded)
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "folder.fill")
                    .font(.title2)
                    .foregroundStyle(collection.color.fill)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(collection.name)
                        .font(.presetLibraryBodyEmphasized)
                        .foregroundStyle(PresetLibraryColor.textDefault)
                        .lineLimit(1)

                    Text("^[\(count) Preset](inflect: true)")
                        .font(.presetLibraryFootnote)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                        .contentTransition(.numericText())
                }

                Spacer(minLength: 0)

                Image(systemName: isIncluded ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isIncluded ? collection.color.fill : PresetLibraryColor.borderDefault)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(16)
            .background(PresetLibraryColor.surfaceInset, in: .rect(cornerRadius: 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isIncluded ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: isIncluded)
    }

    private func toggle(_ collection: PresetCollection, isIncluded: Bool) {
        Task {
            errorMessage = await viewModel.setPreset(presetID, in: collection.id, included: !isIncluded)
        }
    }
}

#if DEBUG
#Preview("Some collections") {
    let viewModel = PresetPreviewData.libraryViewModel()
    Color.black
        .sheet(isPresented: .constant(true)) {
            PresetCollectionPickerView(viewModel: viewModel, presetID: PresetPreviewData.presets[2].id)
        }
        .task { await viewModel.load() }
}

#Preview("No collections yet") {
    let viewModel = PresetPreviewData.libraryViewModel(collections: [])
    Color.black
        .sheet(isPresented: .constant(true)) {
            PresetCollectionPickerView(viewModel: viewModel, presetID: PresetPreviewData.presets[0].id)
        }
        .task { await viewModel.load() }
}
#endif
