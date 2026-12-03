//
//  AmbienceTransitionHero.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The shared object in flight: a card drawn in the transition's own layer.
///
/// The card is laid out at its natural size with its scene's centre pinned
/// to where the carousel card's scene is, then scaled around that centre
/// and shifted. Scene and card body are one view under one transform, so
/// they can't drift apart or show twice.
struct AmbienceTransitionHero {
    let preset: PresetModel
    /// The carousel card's scene, in global coordinates.
    let image: CGRect
    /// The card's size before any scaling.
    let naturalSize: CGSize
    /// The scene's centre within the card.
    let anchor: UnitPoint
    var scale: CGFloat
    var offset: CGSize
    /// The white card, texts and pill. 0 while it stands in for the window.
    var chrome: CGFloat

    /// Scale and offset when resting on the card in the carousel.
    var restingScale: CGFloat
    /// Scale and offset that lay the scene exactly over the window.
    let windowScale: CGFloat
    let windowOffset: CGSize

    /// - Parameters:
    ///   - window: The player's window, in global coordinates.
    ///   - image: The carousel card's scene, in global coordinates.
    ///   - card: The carousel card, in global coordinates.
    init(preset: PresetModel, window: CGRect, image: CGRect, card: CGRect, atWindow: Bool) {
        let sceneWidth = PresetLibraryCardSubComponent.imageSize.width
        // A card beside the centre is drawn scaled down; undo that to get
        // the size the overlay lays the card out at.
        let restingScale = image.width > 0 ? image.width / sceneWidth : 1

        self.preset = preset
        self.image = image
        self.naturalSize = CGSize(width: card.width / restingScale, height: card.height / restingScale)
        self.anchor = UnitPoint(
            x: (image.midX - card.minX) / max(card.width, 1),
            y: (image.midY - card.minY) / max(card.height, 1)
        )
        self.restingScale = restingScale
        self.windowScale = window.width / sceneWidth
        self.windowOffset = CGSize(width: window.midX - image.midX, height: window.midY - image.midY)
        self.scale = atWindow ? windowScale : restingScale
        self.offset = atWindow ? windowOffset : .zero
        self.chrome = atWindow ? 0 : 1
    }

    mutating func moveToCard() {
        scale = restingScale
        offset = .zero
    }

    mutating func moveToWindow() {
        scale = windowScale
        offset = windowOffset
    }

    /// Where to position the unscaled card so its scene's centre sits on the
    /// carousel card's scene centre.
    var position: CGPoint {
        CGPoint(
            x: image.midX + (0.5 - anchor.x) * naturalSize.width,
            y: image.midY + (0.5 - anchor.y) * naturalSize.height
        )
    }
}
