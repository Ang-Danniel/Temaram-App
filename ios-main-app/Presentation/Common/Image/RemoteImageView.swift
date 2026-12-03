//
//  RemoteImageView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// An image loaded from `url`: a bitmap or an SVG.
///
/// An SVG draws as a still frame unless `animatesSVG` is on, which plays its
/// animation in a web view. Turn it on only for a few scenes on screen; rows
/// of cards stay still. Reduce Motion, or `allowsSVGAnimation` off in the
/// environment, always shows the still frame.
struct RemoteImageView: View {
    let url: String
    var size: ImageSize = .full()
    var cornerRadius: CGFloat = 12
    var animatesSVG = false

    @State private var loader = ImageLoader()

    var body: some View {
        Group {
            if let content = loader.content {
                RemoteImageContentView(content: content, contentMode: size.contentMode, animatesSVG: animatesSVG)
            } else {
                ShimmerView()
            }
        }
        .frame(
            width: size.width,
            height: size.height
        )
        .frame(maxWidth: size.width == nil ? .infinity : nil)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: url) {
            loader.load(urlString: url)
        }
    }
}

#if DEBUG
#Preview("Animated SVG") {
    RemoteImageView(
        url: AmbiencePlayerDummyData.animatedSceneURL.absoluteString,
        size: .custom(width: 274, height: 446),
        animatesSVG: true
    )
}

#Preview("SVG still") {
    RemoteImageView(
        url: AmbiencePlayerDummyData.animatedSceneURL.absoluteString,
        size: .custom(width: 274, height: 446)
    )
}

#Preview("Animated SVG, fit") {
    RemoteImageView(
        url: AmbiencePlayerDummyData.animatedSceneURL.absoluteString,
        size: .custom(width: 274, height: 200, contentMode: .fit),
        animatesSVG: true
    )
    .background(.gray.opacity(0.2))
}
#endif
