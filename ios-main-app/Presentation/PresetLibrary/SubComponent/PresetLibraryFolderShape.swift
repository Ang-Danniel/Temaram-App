//
//  PresetLibraryFolderShape.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// The outline of a tabbed folder: a body with rounded corners and a tab on
/// its top edge whose sides slope down into the body.
///
/// Traced from the folder artwork in the design, so any tab position draws
/// the same curves.
struct PresetLibraryFolderShape: Shape {
    /// Horizontal span of the tab's label, measured from the folder's left
    /// edge. The tab's sloped sides sit just outside it.
    let tab: ClosedRange<CGFloat>
    /// The tab's height above the body.
    var tabHeight: CGFloat = 30
    var cornerRadius: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        let top = rect.minY
        let bodyTop = rect.minY + tabHeight
        // The base of the tab's left side; its top is 32 pt further right.
        let leftBase = rect.minX + tab.lowerBound - 8.6
        let rightBase = rect.minX + tab.upperBound + 8.6
        let radius = min(cornerRadius, rect.width / 2, (rect.height - tabHeight) / 2)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: bodyTop + radius))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: bodyTop),
            tangent2End: CGPoint(x: rect.minX + radius, y: bodyTop),
            radius: radius
        )

        // Left side of the tab, rising left to right.
        path.addLine(to: CGPoint(x: leftBase, y: bodyTop))
        path.addCurve(
            to: CGPoint(x: leftBase + 15.715, y: top + 17.008),
            control1: CGPoint(x: leftBase + 7.677, y: bodyTop),
            control2: CGPoint(x: leftBase + 14.272, y: top + 24.548)
        )
        path.addLine(to: CGPoint(x: leftBase + 16.484, y: top + 12.992))
        path.addCurve(
            to: CGPoint(x: leftBase + 32.198, y: top),
            control1: CGPoint(x: leftBase + 17.927, y: top + 5.452),
            control2: CGPoint(x: leftBase + 24.522, y: top)
        )

        // Right side of the tab, the mirror image.
        path.addLine(to: CGPoint(x: rightBase - 32.198, y: top))
        path.addCurve(
            to: CGPoint(x: rightBase - 16.484, y: top + 12.992),
            control1: CGPoint(x: rightBase - 24.522, y: top),
            control2: CGPoint(x: rightBase - 17.927, y: top + 5.452)
        )
        path.addLine(to: CGPoint(x: rightBase - 15.715, y: top + 17.008))
        path.addCurve(
            to: CGPoint(x: rightBase, y: bodyTop),
            control1: CGPoint(x: rightBase - 14.272, y: top + 24.548),
            control2: CGPoint(x: rightBase - 7.677, y: bodyTop)
        )

        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: bodyTop),
            tangent2End: CGPoint(x: rect.maxX, y: rect.maxY),
            radius: radius
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: rect.maxY),
            tangent2End: CGPoint(x: rect.minX, y: rect.maxY),
            radius: radius
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.maxY),
            tangent2End: CGPoint(x: rect.minX, y: bodyTop),
            radius: radius
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    VStack(spacing: 24) {
        PresetLibraryFolderShape(tab: 189...312)
            .fill(PresetCollectionColor.periwinkle.fill)
            .frame(width: 402, height: 168)

        PresetLibraryFolderShape(tab: 40...232)
            .stroke(PresetLibraryColor.borderDefault, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 6]))
            .frame(width: 402, height: 168)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(PresetLibraryColor.backgroundTop)
}
