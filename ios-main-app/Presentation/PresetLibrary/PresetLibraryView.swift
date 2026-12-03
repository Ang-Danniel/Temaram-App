//
//  PresetLibraryView.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The preset library: recently used presets as a carousel, or the saved
/// ones as a stack of folders, switched with the segmented control.
///
/// Opening a folder pushes its list; a preset in the list opens its detail.
struct PresetLibraryView: View {
    @Bindable var viewModel: PresetLibraryViewModel
    /// 0 → 1: the header, the page dots and the cards beside the centred
    /// one fade and slide in. Driven by the transition from the player.
    var reveal: CGFloat = 1
    /// A carousel card the transition is drawing in its own layer instead.
    var hiddenPresetID: PresetModel.ID?
    /// The centred carousel card was tapped.
    var onSelect: (PresetModel.ID) -> Void = { _ in }
    /// Play was chosen for a preset in a folder.
    var onPlay: (PresetModel.ID) -> Void = { _ in }
    var onCardFrame: (PresetModel.ID, CGRect) -> Void = { _, _ in }
    var onImageFrame: (PresetModel.ID, CGRect) -> Void = { _, _ in }

    @Environment(AmbienceSceneImageStore.self) private var images
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .opacity(reveal)
                    // Reduce Motion: fades in place.
                    .offset(y: reduceMotion ? 0 : (1 - reveal) * -24)

                if case .failed(let message) = viewModel.loadState {
                    errorBanner(message)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .opacity(reveal)
                }

                switch viewModel.mode {
                case .recent where viewModel.recentPresets.isEmpty:
                    Group {
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            PresetLibraryRecentEmptySubComponent(onBrowse: { viewModel.mode = .collection })
                        }
                    }
                    .opacity(reveal)
                    .transition(.opacity)
                case .recent:
                    PresetLibraryCarouselSubComponent(
                        viewModel: viewModel,
                        sideMargin: max((proxy.size.width - PresetLibraryCarouselSubComponent.cardWidth) / 2, 0),
                        reveal: reveal,
                        hiddenPresetID: hiddenPresetID,
                        onSelect: onSelect,
                        onCardFrame: onCardFrame,
                        onImageFrame: onImageFrame
                    )
                    .transition(.opacity)
                case .collection:
                    PresetLibraryCollectionSubComponent(
                        folders: viewModel.folders,
                        presetCount: viewModel.presets.count,
                        onOpen: { viewModel.openFolder = $0 },
                        onCreate: { viewModel.isShowingNewCollection = true }
                    )
                    .transition(.opacity)
                }
            }
            .animation(.smooth, value: viewModel.mode)
            // Reduce Motion: folders jump into place; a new one still fades in.
            .animation(reduceMotion ? nil : .smooth, value: viewModel.folders)
        }
        .background {
            LinearGradient(
                colors: [PresetLibraryColor.backgroundTop, PresetLibraryColor.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .environment(\.colorScheme, .dark)
        .sheet(isPresented: $viewModel.isShowingNewCollection) {
            PresetCollectionFormView(mode: .create) { name, color in
                await viewModel.createCollection(name: name, color: color)
            }
        }
        .navigationDestination(item: $viewModel.openFolder) { folder in
            PresetLibraryFolderView(viewModel: viewModel, folder: folder, onPlay: onPlay)
                // A pushed screen doesn't inherit environment set inside
                // the stack's root, so hand the store on explicitly.
                .environment(images)
        }
    }

    /// The user's presets couldn't be loaded; Humie's are still shown.
    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 12) {
            Text(message)
                .font(.presetLibraryFootnote)
                .foregroundStyle(PresetLibraryColor.textDisabled)
                // Keeps the folders, laid out to the design, on screen.
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button("Retry") {
                Task { await viewModel.load() }
            }
            .font(.presetLibraryCallout)
            .foregroundStyle(PresetLibraryColor.textDefault)
        }
        .padding(12)
        .background(PresetLibraryColor.surfaceInset, in: .rect(cornerRadius: 8))
    }

    private var header: some View {
        HStack {
            Text(viewModel.mode.title)
                .font(.presetLibraryTitle)
                .foregroundStyle(PresetLibraryColor.textDefault)
                .contentTransition(.opacity)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 16)

            Picker("View", selection: $viewModel.mode) {
                ForEach(PresetLibraryMode.allCases) { mode in
                    Label(mode.title, systemImage: mode.systemImage)
                        .labelStyle(.iconOnly)
                        .tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)
            .fixedSize()
        }
    }
}

#if DEBUG
#Preview("Collection") {
    let viewModel = PresetPreviewData.libraryViewModel()
    NavigationStack {
        PresetLibraryView(viewModel: viewModel)
    }
    .environment(AmbienceSceneImageStore())
    .task {
        viewModel.mode = .collection
        await viewModel.load()
    }
}

#Preview("Collection, none made yet") {
    let viewModel = PresetPreviewData.libraryViewModel(collections: [])
    NavigationStack {
        PresetLibraryView(viewModel: viewModel)
    }
    .environment(AmbienceSceneImageStore())
    .task {
        viewModel.mode = .collection
        await viewModel.load()
    }
}
#endif
