//
//  WindowSceneSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// The window: the preset's scene loaded from `imageURL`, with the window
/// bars and curtains drawn over it.
///
/// A parent can open the window through `ambienceWindowOpening`: the
/// curtains slide out to the sides and the bars lift out through the top.
struct WindowSceneSubComponent: View {
    let imageURL: URL?

    @Environment(\.ambienceWindowOpening) private var opening
    @Environment(\.ambienceWindowTap) private var onTap
    @Environment(\.ambienceWindowFrame) private var onFrame

    var body: some View {
        let curtain = opening.curtain
        let sash = opening.sash

        ZStack {
            // The image sits in an overlay so filling the window can't
            // make the window itself any bigger.
            AmbiencePlayerColor.sky
                .overlay { sceneImage }
                .clipped()

            // Both curtains are drawn in the window's 274 × 446 space, so
            // each image stretches over the whole window to line up.
            Image(.ambienceCurtainLeft)
                .resizable()
                // Gathers towards the left edge and slides out past it.
                .visualEffect { content, proxy in
                    content
                        .scaleEffect(x: 1 - 0.3 * curtain, y: 1, anchor: .leading)
                        .offset(x: -proxy.size.width * 0.34 * curtain)
                }

            Image(.ambienceCurtainRight)
                .resizable()
                // Slides out past the right edge.
                .visualEffect { content, proxy in
                    content.offset(x: proxy.size.width * 0.46 * curtain)
                }

            WindowFrameShape()
                .fill(AmbiencePlayerColor.windowFrame)
                // Lifts until the transom (bottom at 148 of 446) is out of the top.
                .visualEffect { content, proxy in
                    content.offset(y: -proxy.size.height * (152 / 446) * sash)
                }
        }
        // Keeps the moving curtains and bars inside the window.
        .clipped()
        .opacity(opening.isSceneHidden ? 0 : 1)
        .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .global)
        } action: { frame in
            onFrame?(frame)
        }
        .contentShape(.rect)
        .onTapGesture { onTap?() }
        .accessibilityHidden(onTap == nil)
        .accessibilityLabel("Preset scene")
        .accessibilityAddTraits(.isButton)
    }

    /// The window's size comes from its parent, so the image reads it to fill the window.
    @ViewBuilder
    private var sceneImage: some View {
        if let imageURL {
            GeometryReader { proxy in
                RemoteImageView(
                    url: imageURL.absoluteString,
                    size: .custom(width: proxy.size.width, height: proxy.size.height),
                    cornerRadius: 0,
                    animatesSVG: true
                )
            }
        }
    }
}

#Preview {
    WindowSceneSubComponent(imageURL: AmbiencePlayerDummyData.sceneImageURLs.first)
        .frame(width: 274, height: 446)
        .padding()
        .background(AmbiencePlayerColor.wall)
}

#Preview("Opened") {
    WindowSceneSubComponent(imageURL: AmbiencePlayerDummyData.sceneImageURLs.first)
        .frame(width: 274, height: 446)
        .padding()
        .background(AmbiencePlayerColor.wall)
        .environment(\.ambienceWindowOpening, AmbienceWindowOpening(curtain: 1, sash: 1))
}

#Preview("Animated SVG, opened") {
    WindowSceneSubComponent(imageURL: AmbiencePlayerDummyData.animatedSceneURL)
        .frame(width: 274, height: 446)
        .padding()
        .background(AmbiencePlayerColor.wall)
        .environment(\.ambienceWindowOpening, AmbienceWindowOpening(curtain: 1, sash: 1))
}
