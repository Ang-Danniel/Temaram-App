//
//  AmbienceTransitionGeometry.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import CoreGraphics

/// Frames the transition reads only when it starts, all in global
/// coordinates. Not observed, so scrolling the carousel doesn't redraw the
/// whole transition every frame.
final class AmbienceTransitionGeometry {
    var window: CGRect = .zero
    var cards: [PresetModel.ID: CGRect] = [:]
    var images: [PresetModel.ID: CGRect] = [:]
}
