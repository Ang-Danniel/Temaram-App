//
//  PairingDeviceRoomPickerSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Rounded dropdown with the same look as the text field, for picking a room.
///
/// The design shows a clear (×) icon here; a chevron is used instead, since
/// the field picks from a list rather than holding text to clear.
struct PairingDeviceRoomPickerSubComponent: View {
    let label: String
    let rooms: [PairingDeviceRoom]
    @Binding var selection: PairingDeviceRoom.ID

    private let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    var body: some View {
        Menu {
            Picker(label, selection: $selection) {
                ForEach(rooms) { room in
                    Text(room.name)
                        .tag(room.id)
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(selectedRoomName)
                    .font(.satoshi(size: 17, weight: .regular, relativeTo: .body))
                    .foregroundStyle(PairingDeviceColor.textSubtle)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.down")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .accessibilityHidden(true)
            }
            .padding(.leading, 16)
            .padding(.trailing, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 73)
            // Matches the pill-shaped text fields above it.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .background(PairingDeviceColor.surfaceInset, in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(selectedRoomName)
    }

    private var selectedRoomName: String {
        rooms.first { $0.id == selection }?.name ?? label
    }
}

#Preview {
    @Previewable @State var roomID = "jatayu"

    PairingDeviceRoomPickerSubComponent(
        label: "Room",
        rooms: [
            PairingDeviceRoom(id: "jatayu", name: "Jatayu’s Room"),
            PairingDeviceRoom(id: "living", name: "Living Room")
        ],
        selection: $roomID
    )
    .padding(37)
    .background(PairingDeviceColor.backgroundTop)
    .environment(\.colorScheme, .dark)
}
