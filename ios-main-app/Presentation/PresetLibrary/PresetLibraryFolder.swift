//
//  PresetLibraryFolder.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A folder in the Collection view. Each is drawn as a tabbed folder,
/// stacked so the tabs of the ones behind stay visible.
enum PresetLibraryFolder: Identifiable, Hashable {
    case favorites
    case myCreations
    /// One of the user's own collections.
    case collection(PresetCollection)
    case allSaved

    var id: String {
        switch self {
        case .favorites: "favorites"
        case .myCreations: "myCreations"
        case .collection(let collection): "collection-\(collection.id)"
        case .allSaved: "allSaved"
        }
    }

    /// The label on the folder's tab.
    var title: String {
        switch self {
        case .favorites: String(localized: "Favorites")
        case .myCreations: String(localized: "My Creations")
        case .collection(let collection): collection.name
        case .allSaved: String(localized: "All Saved Preset")
        }
    }

    /// The title of the folder's list.
    var listTitle: String {
        switch self {
        case .allSaved: String(localized: "All Preset Saved")
        default: title
        }
    }

    /// Shown in the folder's list when it has no presets.
    var emptyMessage: LocalizedStringKey {
        switch self {
        case .favorites: "Presets you favorite show up here."
        case .myCreations: "Presets you save show up here."
        case .collection: "Nothing here yet. Add presets from their menu or from a preset\u{2019}s detail."
        case .allSaved: "No presets yet."
        }
    }

    var color: PresetCollectionColor {
        switch self {
        case .favorites: .periwinkle
        case .myCreations: .coral
        case .collection(let collection): collection.color
        case .allSaved: .slate
        }
    }

    /// The user's collection behind the folder, if it is one.
    var collection: PresetCollection? {
        if case .collection(let collection) = self { collection } else { nil }
    }
}

/// Where each folder sits in the Collection stack, in the 402 pt design.
///
/// Every folder's tab is 84 pt below the one behind it, so the stack grows
/// downwards and scrolls once it no longer fits.
enum PresetLibraryFolderStack {
    /// Top of the dashed "New Collection" outline, below the header.
    static let newCollectionTop: CGFloat = 77
    /// Horizontal span of the "New Collection" tab.
    static let newCollectionTab: ClosedRange<CGFloat> = 40...232
    /// Top of the first folder's tab.
    static let firstTop: CGFloat = 141
    /// Distance between the tops of two neighbouring folders.
    static let step: CGFloat = 84
    /// Height of a folder with another in front of it. Only the top shows.
    static let backHeight: CGFloat = 168
    /// The least height of the front folder.
    static let frontMinHeight: CGFloat = 443

    /// Tabs of the folders behind take turns between these spans, so no
    /// tab sits right under the one behind it.
    private static let backTabs: [ClosedRange<CGFloat>] = [189...312, 65...218]
    private static let frontTab: ClosedRange<CGFloat> = 156...345

    static func top(at index: Int) -> CGFloat {
        firstTop + step * CGFloat(index)
    }

    static func tab(at index: Int, isFront: Bool) -> ClosedRange<CGFloat> {
        isFront ? frontTab : backTabs[index % backTabs.count]
    }
}
