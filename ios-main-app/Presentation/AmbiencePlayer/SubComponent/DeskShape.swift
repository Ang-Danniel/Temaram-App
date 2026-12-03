//
//  DeskShape.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// The desk top under the window, seen in perspective: the far edge lines up
/// with the window and the near edge reaches out wider.
struct DeskShape: Shape {
    /// How far the far edge is pulled in from each side, as a share of the width.
    var farEdgeInset: CGFloat = 33 / 341

    func path(in rect: CGRect) -> Path {
        let inset = rect.width * farEdgeInset
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
