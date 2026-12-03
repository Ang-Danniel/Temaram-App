//
//  LightControlView.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Light Control: a sheet over Room Control that picks the colour of one light.
/// The sheet fits its content, so it grows when the colour swatches show.
struct LightControlView: View {

    @State private var logic: LightControlViewModel
    @State private var contentHeight: CGFloat = 450

    init(device: RoomControlDevice) {
        _logic = State(initialValue: LightControlViewModel(device: device))
    }

    var body: some View {
        RoomControlLightPickerSubComponent(
            mode: $logic.lightPicker.mode,
            deviceName: logic.deviceName,
            lightColor: logic.lightPicker.color,
            lightColorName: logic.lightPicker.colorName,
            swatches: logic.lightPicker.swatches,
            whiteHandle: logic.lightPicker.whiteHandle,
            colorHandle: logic.lightPicker.colorHandle,
            onWhiteDrag: { logic.moveWhiteHandle(to: $0) },
            onColorDrag: { logic.moveColorHandle(to: $0) },
            onSwatchTap: { logic.selectSwatch($0) }
        )
        .padding(16)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(38)
        .presentationBackground(RoomControlColor.surfaceInset)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    @Previewable @State var isPresented = true
    RoomControlColor.wall
        .ignoresSafeArea()
        .sheet(isPresented: $isPresented) {
            LightControlView(device: RoomControlDummyData.devices[1])
        }
}
