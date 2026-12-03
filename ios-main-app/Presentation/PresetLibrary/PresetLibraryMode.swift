//
//  PresetLibraryMode.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The two views of the library, picked with the segmented control.
enum PresetLibraryMode: CaseIterable, Identifiable {
    case recent
    case collection

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .recent: "Recently Used"
        case .collection: "Collection"
        }
    }

    var systemImage: String {
        switch self {
        case .recent: "app.badge.clock.fill"
        case .collection: "folder.fill"
        }
    }
}
