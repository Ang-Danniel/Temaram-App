//
//  PresetLibraryFolderSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// One tabbed folder in the Collection stack, its name on the tab.
///
/// The folder fills the width it's given; `tab` places the tab and `height`
/// is measured from the top of the tab.
struct PresetLibraryFolderSubComponent<Footer: View>: View {
    let folder: PresetLibraryFolder
    let tab: ClosedRange<CGFloat>
    let height: CGFloat
    var action: () -> Void = {}
    @ViewBuilder var footer: () -> Footer

    var body: some View {
        PresetLibraryFolderShape(tab: tab)
            .fill(folder.color.fill)
            .shadow(color: .black.opacity(0.1), radius: 5, y: -5)
            .frame(height: height)
            .overlay(alignment: .topLeading) {
                Text(folder.title)
                    .font(.presetLibraryHeadline)
                    .foregroundStyle(folder.color.label)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .minimumScaleFactor(0.6)
                    // The tab has a fixed size, like a tab bar.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, 4)
                    .frame(width: tab.upperBound - tab.lowerBound)
                    .offset(x: tab.lowerBound, y: 8)
            }
            .overlay(alignment: .bottomLeading) {
                footer()
            }
            .contentShape(PresetLibraryFolderHitShape(tab: tab))
            .onTapGesture(perform: action)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}

extension PresetLibraryFolderSubComponent where Footer == EmptyView {
    init(
        folder: PresetLibraryFolder,
        tab: ClosedRange<CGFloat>,
        height: CGFloat,
        action: @escaping () -> Void = {}
    ) {
        self.init(folder: folder, tab: tab, height: height, action: action) { EmptyView() }
    }
}
