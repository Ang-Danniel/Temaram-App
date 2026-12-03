//
//  RoomControlLightSheetSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Bottom sheet drawn over the Temaram scene that holds the light picker.
/// Dragging it down dismisses it.
struct RoomControlLightSheetSubComponent: View {

    @Binding var mode: RoomControlLightMode
    let deviceName: String
    let lightColor: Color
    let lightColorName: String
    let swatches: [RoomControlLightSwatch]
    let whiteHandle: UnitPoint
    let colorHandle: UnitPoint
    let onWhiteDrag: (UnitPoint) -> Void
    let onColorDrag: (UnitPoint) -> Void
    let onSwatchTap: (RoomControlLightSwatch) -> Void
    let onDismiss: () -> Void

    var body: some View {
        RoomControlLightPickerSubComponent(
            mode: $mode,
            deviceName: deviceName,
            lightColor: lightColor,
            lightColorName: lightColorName,
            swatches: swatches,
            whiteHandle: whiteHandle,
            colorHandle: colorHandle,
            onWhiteDrag: onWhiteDrag,
            onColorDrag: onColorDrag,
            onSwatchTap: onSwatchTap
        )
        .padding(16)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 38, topTrailingRadius: 38)
                .fill(RoomControlColor.surfaceInset)
                .shadow(color: .black.opacity(0.18), radius: 18.75, y: 15)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 20)
                .onEnded { drag in
                    if drag.translation.height > 80 { onDismiss() }
                }
        )
    }
}
