//
//  RoomControlLightPickerSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Picks the light's colour: a white temperature disc, or preset swatches and
/// a colour wheel, under the device's name in the picked colour.
///
/// Content only, with no background: Temaram Control shows it in
/// `RoomControlLightSheetSubComponent`, Light Control in a system sheet.
struct RoomControlLightPickerSubComponent: View {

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

    var body: some View {
        VStack(spacing: 24) {
            Picker("Light mode", selection: $mode.animation(.snappy)) {
                ForEach(RoomControlLightMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .controlSize(.small)
            .frame(width: 166)

            deviceHeader

            switch mode {
            case .white:
                whitePicker
            case .color:
                VStack(spacing: 13) {
                    swatchRow
                    colorPicker
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var deviceHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.roomControlDeviceIcon)
            Text(deviceName)
                .font(.roomControlDeviceName)
        }
        .foregroundStyle(RoomControlColor.textDefault)
        .shadow(color: .black.opacity(0.1), radius: 2.5, y: 2)
        .frame(maxWidth: .infinity, minHeight: 26, alignment: .leading)
        .padding(16)
        .background(lightColor, in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .combine)
    }

    private var swatchRow: some View {
        HStack(spacing: 8) {
            ForEach(swatches) { swatch in
                Button {
                    onSwatchTap(swatch)
                } label: {
                    Circle()
                        .fill(swatch.color)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(swatch.name)
                .accessibilityAddTraits(lightColorName == swatch.name ? .isSelected : [])
            }
        }
    }

    private var whitePicker: some View {
        RoomControlColorWheelSubComponent(
            wheel: .roomControlWhiteWheel,
            handlePosition: whiteHandle,
            handleDiameter: 40,
            handleFill: RoomControlColor.whiteHandle,
            handleStroke: RoomControlColor.gold,
            iconColor: RoomControlColor.gold,
            accessibilityValue: lightColorName,
            onDrag: onWhiteDrag
        )
    }

    private var colorPicker: some View {
        RoomControlColorWheelSubComponent(
            wheel: .roomControlColorWheel,
            handlePosition: colorHandle,
            handleDiameter: 30.27,
            handleFill: lightColor,
            handleStroke: RoomControlColor.surfaceInset,
            iconColor: RoomControlColor.surfaceInset,
            accessibilityValue: lightColorName,
            onDrag: onColorDrag
        )
    }
}
