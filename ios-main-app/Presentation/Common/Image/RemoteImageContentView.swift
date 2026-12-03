//
//  RemoteImageContentView.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import SwiftUI

/// Draws loaded image content, filling or fitting the space it's given.
///
/// An SVG plays its animation when `animatesSVG` is on, the environment's
/// `allowsSVGAnimation` is on and Reduce Motion is off. Otherwise it draws its
/// still frame, as a bitmap always does.
struct RemoteImageContentView: View {
    let content: RemoteImageContent
    var contentMode: ContentMode = .fill
    var animatesSVG = false

    @Environment(\.allowsSVGAnimation) private var allowsSVGAnimation
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        switch content {
        case .svg(let data, let still) where animatesSVG && allowsSVGAnimation && !reduceMotion:
            AnimatedSVGView(data: data, still: still, contentMode: contentMode)
        default:
            Image(uiImage: content.still)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        }
    }
}

extension EnvironmentValues {
    /// Off for a screen that's alive but hidden, so its SVGs show their
    /// still frame instead of running a web view no one sees.
    @Entry var allowsSVGAnimation = true
}
