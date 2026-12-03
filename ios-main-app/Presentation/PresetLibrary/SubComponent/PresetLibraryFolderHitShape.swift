//
//  PresetLibraryFolderHitShape.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Where a stacked folder takes taps: its tab and the body below it, but
/// not the empty space beside the tab, where the folder behind shows.
struct PresetLibraryFolderHitShape: Shape {
    /// Horizontal span of the tab.
    let tab: ClosedRange<CGFloat>
    /// The tab's height above the body.
    var tabHeight: CGFloat = 30

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(CGRect(x: rect.minX + tab.lowerBound, y: rect.minY, width: tab.upperBound - tab.lowerBound, height: tabHeight))
        path.addRect(CGRect(x: rect.minX, y: rect.minY + tabHeight, width: rect.width, height: rect.height - tabHeight))
        return path
    }
}
