//
//  WindowFrameShape.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// The bars of the window: a thick transom between the upper and lower
/// panes, and thin glazing bars splitting the upper pane into 3 × 2.
///
/// Laid out in the 274 × 446 pt design and stretched to the rect.
struct WindowFrameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scaleX = rect.width / 274
        let scaleY = rect.height / 446

        func bar(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
            CGRect(
                x: rect.minX + x * scaleX,
                y: rect.minY + y * scaleY,
                width: width * scaleX,
                height: height * scaleY
            )
        }

        var path = Path()
        // Transom between the two panes.
        path.addRect(bar(x: 0, y: 136, width: 274, height: 12))
        // Upright glazing bars in the upper pane.
        path.addRect(bar(x: 92, y: 0, width: 2, height: 136))
        path.addRect(bar(x: 180, y: 0, width: 2, height: 136))
        // Cross bar in the upper pane.
        path.addRect(bar(x: 0, y: 61, width: 274, height: 2))
        return path
    }
}
