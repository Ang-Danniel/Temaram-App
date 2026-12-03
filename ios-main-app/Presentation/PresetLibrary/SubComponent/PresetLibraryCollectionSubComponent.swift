//
//  PresetLibraryCollectionSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The Collection view: folders stacked so every tab shows, the dashed
/// "New Collection" outline behind them and the count of saved presets on
/// the front folder.
///
/// Any number of folders fits: each new one goes 84 pt further down and the
/// stack scrolls once it's taller than the screen. The last folder is the
/// front one and reaches the bottom.
struct PresetLibraryCollectionSubComponent: View {
    /// Back to front. The last one carries the preset count.
    let folders: [PresetLibraryFolder]
    let presetCount: Int
    var onOpen: (PresetLibraryFolder) -> Void = { _ in }
    var onCreate: () -> Void = {}

    var body: some View {
        GeometryReader { proxy in
            let frontIndex = folders.count - 1
            let frontTop = PresetLibraryFolderStack.top(at: max(frontIndex, 0))
            let contentHeight = max(proxy.size.height, frontTop + PresetLibraryFolderStack.frontMinHeight)

            ScrollView {
                ZStack(alignment: .top) {
                    newCollection
                        .padding(.top, PresetLibraryFolderStack.newCollectionTop)

                    ForEach(Array(folders.enumerated()), id: \.element.id) { index, folder in
                        let isFront = index == frontIndex
                        let top = PresetLibraryFolderStack.top(at: index)

                        PresetLibraryFolderSubComponent(
                            folder: folder,
                            tab: PresetLibraryFolderStack.tab(at: index, isFront: isFront),
                            height: isFront ? contentHeight - top : PresetLibraryFolderStack.backHeight,
                            action: { onOpen(folder) }
                        ) {
                            if isFront {
                                Text("^[\(presetCount) Preset](inflect: true) Saved")
                                    .font(.presetLibraryBody)
                                    .foregroundStyle(PresetLibraryColor.textDefault)
                                    .padding(.leading, 16)
                                    .padding(.bottom, 32)
                            }
                        }
                        .padding(.top, top)
                    }
                }
                .frame(width: proxy.size.width, height: contentHeight, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    /// Dashed outline of a folder still to be made. Opens the New Collection
    /// sheet.
    private var newCollection: some View {
        Button(action: onCreate) {
            PresetLibraryFolderShape(tab: PresetLibraryFolderStack.newCollectionTab)
                .stroke(
                    PresetLibraryColor.borderDefault,
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 6])
                )
                .padding(1)
                .frame(height: PresetLibraryFolderStack.backHeight)
                .overlay(alignment: .topLeading) {
                    let tab = PresetLibraryFolderStack.newCollectionTab
                    Label("New Collection", systemImage: "plus")
                        .font(.presetLibraryHeadline)
                        .foregroundStyle(PresetLibraryColor.textDisabled)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        // The tab has a fixed size, like a tab bar.
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .frame(width: tab.upperBound - tab.lowerBound)
                        .offset(x: tab.lowerBound, y: 6)
                }
                .contentShape(PresetLibraryFolderHitShape(tab: PresetLibraryFolderStack.newCollectionTab))
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private func folders(_ collections: [PresetCollection]) -> [PresetLibraryFolder] {
    [.favorites, .myCreations] + collections.map(PresetLibraryFolder.collection) + [.allSaved]
}

#Preview("No collections") {
    PresetLibraryCollectionSubComponent(folders: folders([]), presetCount: 10)
        .background(PresetLibraryColor.backgroundTop)
}

#Preview("Two collections") {
    PresetLibraryCollectionSubComponent(
        folders: folders(Array(PresetPreviewData.collections.prefix(2))),
        presetCount: 10
    )
    .background(PresetLibraryColor.backgroundTop)
}

#Preview("Many collections (scrolls)") {
    PresetLibraryCollectionSubComponent(folders: folders(PresetPreviewData.collections), presetCount: 24)
        .background(PresetLibraryColor.backgroundTop)
}
#endif
