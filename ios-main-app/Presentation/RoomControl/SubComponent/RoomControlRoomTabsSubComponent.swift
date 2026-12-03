//
//  RoomControlRoomTabsSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Tabs above the device list: every device, or one room.
struct RoomControlRoomTabsSubComponent: View {

    let rooms: [RoomControlRoom]
    @Binding var selection: RoomControlRoom

    var body: some View {
        Picker("Room", selection: $selection.animation(.snappy).playingHaptic { HapticManager.shared.selection() }) {
            ForEach(rooms) { room in
                Text(room.name).tag(room)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
    }}

#Preview {
    @Previewable @State var selection = RoomControlRoom.allDevices
    RoomControlRoomTabsSubComponent(
        rooms: [.allDevices] + RoomControlDummyData.rooms,
        selection: $selection
    )
    .padding()
    .background(RoomControlColor.wall)
    .preferredColorScheme(.dark)
}
