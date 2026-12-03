//
//  TemaramControlSceneSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The room behind the controls: a window onto the preset's scene, the wall
/// around it and the sill below, lit by the room's light.
///
/// Drawn on the design's 402 × 874 canvas, anchored to the top of the screen.
/// The window shows the scene loaded from `imageURL`. The glow and sill follow
/// `palette`; `glow` fades the light in and out.
struct TemaramControlSceneSubComponent: View {

    let imageURL: URL?
    let palette: TemaramControlScenePalette
    let glow: Double

    /// Size of the design canvas.
    static let canvasSize = CGSize(width: 402, height: 874)

    var body: some View {
        ZStack(alignment: .topLeading) {
            windowView
            wall
            curtains
            lightBeam
                .opacity(glow)
            sill
        }
        .frame(width: Self.canvasSize.width, height: Self.canvasSize.height, alignment: .topLeading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(RoomControlColor.wall)
        .accessibilityHidden(true)
    }

    // MARK: - Window

    /// The scene seen through the window, filling the window opening. A
    /// shimmer shows while it loads; sky colour shows when there's no image.
    private var windowView: some View {
        // The image sits in an overlay so filling the window can't make the
        // window itself any bigger.
        RoomControlColor.sky
            .overlay { sceneImage }
            .frame(width: 274, height: 136)
            .clipped()
            .offset(x: 64, y: 144)
    }

    @ViewBuilder
    private var sceneImage: some View {
        if let imageURL {
            RemoteImageView(
                url: imageURL.absoluteString,
                size: .custom(width: 274, height: 136),
                cornerRadius: 0,
                animatesSVG: false
            )
        }
    }

    /// The wall, with holes for the six window panes and a soft glow of the light.
    private var wall: some View {
        ZStack(alignment: .topLeading) {
            RoomControlColor.wall
            EllipticalGradient(
                stops: [
                    .init(color: palette.wallGlow[0], location: 0),
                    .init(color: palette.wallGlow[1].opacity(0.5), location: 0.5),
                    .init(color: palette.wallGlow[2].opacity(0.25), location: 0.75),
                    .init(color: palette.wallGlow[3].opacity(0), location: 1)
                ],
                center: .center,
                startRadiusFraction: 0,
                endRadiusFraction: 0.5
            )
            .frame(width: 344.506, height: 749)
            .offset(x: 201 - 172.253, y: 139 - 374.5)
            .opacity(0.3 * glow)
        }
        .frame(width: Self.canvasSize.width, height: Self.canvasSize.height, alignment: .topLeading)
        .mask {
            Self.wallShape.fill(style: FillStyle(eoFill: true))
        }
    }

    /// The canvas minus the six window panes (the gaps between them are the window bars).
    private static let wallShape = Path { path in
        path.addRect(CGRect(origin: .zero, size: canvasSize))
        for column in [(64.0, 93.0), (159.0, 86.0), (247.0, 91.0)] {
            path.addRect(CGRect(x: column.0, y: 144, width: column.1, height: 61.747))
            path.addRect(CGRect(x: column.0, y: 207.747, width: column.1, height: 72.253))
        }
    }

    /// Curtains drawn across the window.
    private var curtains: some View {
        Image(.roomControlCurtains)
            .resizable()
            .frame(width: 274, height: 446)
            .frame(width: 274, height: 136, alignment: .topLeading)
            .clipped()
            .offset(x: 64, y: 144)
    }

    // MARK: - Light

    /// Light falling from the top of the screen onto the window.
    private var lightBeam: some View {
        RoomControlGlowBackgroundSubComponent(color: palette.beam)
    }

    /// The window sill, lit from above.
    private var sill: some View {
        Path { path in
            path.move(to: CGPoint(x: 33.1113, y: 0))
            path.addLine(to: CGPoint(x: 307.111, y: 0))
            path.addLine(to: CGPoint(x: 340.223, y: 41))
            path.addLine(to: CGPoint(x: 0, y: 41))
            path.closeSubpath()
        }
        .fill(
            LinearGradient(
                colors: [palette.sillShade, RoomControlColor.sillHighlight],
                startPoint: UnitPoint(x: 173.087 / 340.223, y: 44.5 / 41),
                endPoint: UnitPoint(x: 170.567 / 340.223, y: -30.4986 / 41)
            )
        )
        .frame(width: 340.223, height: 41)
        .offset(x: 30.889, y: 284)
    }
}

#Preview {
    TemaramControlSceneSubComponent(imageURL: AmbiencePlayerDummyData.sceneImageURLs.first, palette: .warm, glow: 1)
        .ignoresSafeArea()
}
