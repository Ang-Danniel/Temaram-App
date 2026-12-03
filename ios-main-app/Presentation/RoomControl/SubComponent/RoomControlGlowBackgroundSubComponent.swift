//
//  RoomControlGlowBackgroundSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Light falling from the top of the screen, tinted with the room's light.
///
/// Drawn on the design's 402 pt wide canvas and anchored to the top of the
/// screen, so it lines up with the Dynamic Island the way it does in the design.
struct RoomControlGlowBackgroundSubComponent: View {

    let color: Color

    /// Size of the beam's canvas.
    private static let canvasSize = CGSize(width: 403, height: 496)

    var body: some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: 163.5, y: 0))
                path.addLine(to: CGPoint(x: 240.5, y: 0))
                path.addLine(to: CGPoint(x: 403, y: 496))
                path.addLine(to: CGPoint(x: 0, y: 496))
                path.closeSubpath()
            }
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: color, location: 0),
                        .init(color: color.opacity(0.5), location: 0.5),
                        .init(color: color.opacity(0.25), location: 0.75),
                        .init(color: color.opacity(0), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .opacity(0.3)
            .frame(width: Self.canvasSize.width, height: Self.canvasSize.height)
            .blur(radius: 25)
            .offset(y: 2)

            glowEllipse(size: CGSize(width: 172, height: 68), opacity: 1)
                .blur(radius: 12.5)
                .offset(x: 116, y: 1)

            glowEllipse(size: CGSize(width: 500, height: 394), opacity: 0.25)
                .blur(radius: 12.5)
                .offset(x: -48, y: -144)
        }
        .frame(width: Self.canvasSize.width, height: Self.canvasSize.height, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func glowEllipse(size: CGSize, opacity: Double) -> some View {
        Ellipse()
            .fill(
                EllipticalGradient(
                    colors: [color.opacity(0.75), color.opacity(0.1)],
                    center: .center,
                    startRadiusFraction: 0,
                    endRadiusFraction: 0.5
                )
            )
            .opacity(opacity)
            .frame(width: size.width, height: size.height)
    }
}

#Preview {
    RoomControlGlowBackgroundSubComponent(color: RoomControlColor.warmBeam)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(RoomControlColor.canvasGradient)
        .ignoresSafeArea()
}
