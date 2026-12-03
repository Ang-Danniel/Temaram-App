//
//  AmbienceSceneSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// The room scene: the window, the desk under it and the alarm clock.
///
/// Drawn in the 341 × 493 pt design space and scaled as one picture to fit
/// the space it's given, so smaller phones get a smaller window instead of
/// pushing the controls off screen.
struct AmbienceSceneSubComponent: View {
    let imageURL: URL?
    let alarmTime: String
    /// The alarm clock was tapped.
    var onAlarmTap: () -> Void = {}
    /// Shows "click here to create automation" over the clock.
    var showsAutomationHint = false
    var onCloseAutomationHint: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let designSize = CGSize(width: 341, height: 493)
    /// The scene is sized for a 402 pt wide screen at most.
    private static let designScreenWidth: CGFloat = 402

    var body: some View {
        GeometryReader { proxy in
            let scale = min(
                proxy.size.width / Self.designScreenWidth,
                proxy.size.height / Self.designSize.height
            )

            scene
                // Top-leading: the scene's own layout is shorter than the design
                // (the desk is placed with an offset), so centring it would push
                // the desk past the bottom edge and onto the preset name.
                .frame(width: Self.designSize.width, height: Self.designSize.height, alignment: .topLeading)
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var scene: some View {
        ZStack(alignment: .topLeading) {
            // Warm light the window throws on the wall.
            Rectangle()
                .fill(AmbiencePlayerColor.windowGlow.opacity(0.22))
                .frame(width: 274, height: 446)
                .blur(radius: 48)
                .offset(x: 33)
                .accessibilityHidden(true)

            WindowSceneSubComponent(imageURL: imageURL)
                .frame(width: 274, height: 446)
                .offset(x: 33)

            DeskShape()
                .fill(
                    LinearGradient(
                        colors: [AmbiencePlayerColor.deskLight, AmbiencePlayerColor.deskDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 341, height: 41)
                .offset(y: 450)
                .accessibilityHidden(true)

            AlarmClockSubComponent(time: alarmTime, onTap: onAlarmTap)
                .offset(x: 241, y: 450)

            if showsAutomationHint {
                // Its tip rests on the middle of the clock's top edge.
                AutomationHintSubComponent(onTap: onAlarmTap, onClose: onCloseAutomationHint)
                    .offset(x: 219, y: 380)
                    .transition(
                        reduceMotion
                            ? .opacity
                            : .scale(scale: 0.6, anchor: UnitPoint(x: 0.45, y: 1)).combined(with: .opacity)
                    )
            }
        }
        .animation(.snappy, value: showsAutomationHint)
    }
}

#Preview {
    AmbienceSceneSubComponent(
        imageURL: AmbiencePlayerDummyData.sceneImageURLs.first,
        alarmTime: "06:00",
        showsAutomationHint: true
    )
    .background(AmbiencePlayerColor.wall)
}
