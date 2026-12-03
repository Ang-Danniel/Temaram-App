//
//  RoomControlRoomSwitchBarSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Bar pinned to the bottom of the device list that turns every device in the
/// room on or off.
struct RoomControlRoomSwitchBarSubComponent: View {

    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn.animation(.snappy).playingHaptic { HapticManager.shared.impact(.light) }) {
            Text("Switch On/Off Room")
                .font(.roomControlCardTitle)
                .foregroundStyle(.white)
        }
        .tint(RoomControlColor.primary)
        // Pinned over the list, so it stays toolbar-sized.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.leading, 39)
        .padding(.trailing, 25)
        .padding(.top, 28)
        .frame(maxWidth: .infinity)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16)
                .fill(RoomControlColor.surfaceInset)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    @Previewable @State var isOn = true
    VStack {
        Spacer()
        RoomControlRoomSwitchBarSubComponent(isOn: $isOn)
    }
    .background(RoomControlColor.wall)
}
