//
//  PresetLibraryFolderView.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The presets in one folder. Tapping a row opens the preset's detail.
///
/// A folder for one of the user's collections also has a menu to rename,
/// recolor or delete it.
struct PresetLibraryFolderView: View {
    @Bindable var viewModel: PresetLibraryViewModel
    let folder: PresetLibraryFolder
    var onPlay: (PresetModel.ID) -> Void = { _ in }

    @State private var isConfirmingDelete = false
    /// The preset whose Add to Collection sheet is open.
    @State private var collectingPreset: PresetModel?
    @State private var isShowingError = false
    @State private var errorTitle: LocalizedStringKey = ""
    @State private var errorMessage = ""

    var body: some View {
        // Picks up a new name or color after an edit.
        let folder = viewModel.current(folder)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(folder.listTitle)
                    .font(.presetLibraryTitle)
                    .foregroundStyle(PresetLibraryColor.textDefault)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 43)

                let presets = viewModel.presets(in: folder)

                if presets.isEmpty {
                    Text(folder.emptyMessage)
                        .font(.presetLibraryBody)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                }

                ForEach(presets) { preset in
                    PresetLibraryRowSubComponent(
                        preset: preset,
                        onOpen: { viewModel.detailPreset = preset },
                        onPlay: { onPlay(preset.id) },
                        onToggleFavorite: { viewModel.toggleFavorite(preset.id) },
                        onAddToCollection: { collectingPreset = preset },
                        removeFromCollection: folder.collection.map { collection in
                            (collection.name, { remove(preset.id, from: collection.id) })
                        },
                        onDelete: preset.origin == .user ? { delete(preset.id) } : nil
                    )
                }
            }
            // Full width even with no rows, so the list fills the screen
            // instead of shrinking to the title.
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 19)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scrollIndicators(.hidden)
        .background {
            LinearGradient(
                colors: [PresetLibraryColor.backgroundTop, PresetLibraryColor.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let collection = folder.collection {
                ToolbarItem(placement: .topBarTrailing) {
                    collectionMenu(collection)
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .sheet(item: $viewModel.detailPreset) { preset in
            PresetDetailView(viewModel: viewModel, presetID: preset.id, onPlay: onPlay)
        }
        .sheet(item: $collectingPreset) { preset in
            PresetCollectionPickerView(viewModel: viewModel, presetID: preset.id)
        }
        .sheet(item: $viewModel.editingCollection) { collection in
            PresetCollectionFormView(mode: .edit(collection)) { name, color in
                var updated = collection
                updated.name = name
                updated.color = color
                return await viewModel.updateCollection(updated)
            }
        }
        .confirmationDialog(
            "Delete \u{201C}\(folder.title)\u{201D}?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Collection", role: .destructive) {
                if let collection = folder.collection { deleteCollection(collection.id) }
            }
        } message: {
            Text("The presets in it stay in your library.")
        }
        .alert(errorTitle, isPresented: $isShowingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func collectionMenu(_ collection: PresetCollection) -> some View {
        Menu {
            Button("Edit Collection", systemImage: "pencil") {
                viewModel.editingCollection = collection
            }
            Button("Delete Collection", systemImage: "trash", role: .destructive) {
                isConfirmingDelete = true
            }
        } label: {
            Label("Collection Options", systemImage: "ellipsis")
        }
    }

    private func delete(_ id: PresetModel.ID) {
        Task {
            guard let message = await viewModel.delete(id) else { return }
            showError("Couldn't delete preset", message)
        }
    }

    private func remove(_ presetID: PresetModel.ID, from collectionID: PresetCollection.ID) {
        Task {
            guard let message = await viewModel.setPreset(presetID, in: collectionID, included: false) else { return }
            showError("Couldn't remove preset", message)
        }
    }

    /// Pops back to the stack once it's gone.
    private func deleteCollection(_ id: PresetCollection.ID) {
        Task {
            guard let message = await viewModel.deleteCollection(id: id) else { return }
            showError("Couldn't delete collection", message)
        }
    }

    private func showError(_ title: LocalizedStringKey, _ message: String) {
        errorTitle = title
        errorMessage = message
        isShowingError = true
    }
}

#if DEBUG
#Preview("Collection with presets") {
    let viewModel = PresetPreviewData.libraryViewModel()
    NavigationStack {
        PresetLibraryFolderView(viewModel: viewModel, folder: .collection(PresetPreviewData.collections[0]))
    }
    .environment(AmbienceSceneImageStore())
    .task { await viewModel.load() }
}

#Preview("Empty collection") {
    let viewModel = PresetPreviewData.libraryViewModel()
    NavigationStack {
        PresetLibraryFolderView(viewModel: viewModel, folder: .collection(PresetPreviewData.collections[1]))
    }
    .environment(AmbienceSceneImageStore())
    .task { await viewModel.load() }
}
#endif
