//
//  RoomControlColorWheelSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A 280 pt disc to pick a light colour from, with a lamp handle that follows the finger.
struct RoomControlColorWheelSubComponent: View {

    let wheel: ImageResource
    /// Handle centre, in unit coordinates of the disc.
    let handlePosition: UnitPoint
    let handleDiameter: CGFloat
    let handleFill: Color
    let handleStroke: Color
    let iconColor: Color
    let accessibilityValue: String
    /// Called with the finger position, in unit coordinates of the disc.
    let onDrag: (UnitPoint) -> Void

    private static let diameter: CGFloat = 280

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(wheel)
                .resizable()
                .frame(width: Self.diameter, height: Self.diameter)

            handle
                .position(
                    x: handlePosition.x * Self.diameter,
                    y: handlePosition.y * Self.diameter
                )
        }
        .frame(width: Self.diameter, height: Self.diameter)
        .contentShape(.circle)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    onDrag(UnitPoint(x: drag.location.x / Self.diameter, y: drag.location.y / Self.diameter))
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Light color")
        .accessibilityValue(accessibilityValue)
    }

    private var handle: some View {
        Circle()
            .fill(handleFill)
            .strokeBorder(handleStroke, lineWidth: 1)
            .frame(width: handleDiameter, height: handleDiameter)
            .overlay {
                Image(systemName: "lamp.table.fill")
                    .font(.roomControlHandleIcon)
                    .foregroundStyle(iconColor)
            }
    }
}
