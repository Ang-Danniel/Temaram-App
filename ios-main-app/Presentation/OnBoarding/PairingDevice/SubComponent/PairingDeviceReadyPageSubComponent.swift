//
//  PairingDeviceReadyPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// "Your Device Ready": name the device and pick the room it lives in.
struct PairingDeviceReadyPageSubComponent: View {
    @Binding var deviceName: String
    let rooms: [PairingDeviceRoom]
    @Binding var selectedRoomID: PairingDeviceRoom.ID
    /// Why rooms didn't load, shown under the picker with a retry.
    var roomsFailureMessage: String?
    var onRetryRooms: () -> Void = {}

    var body: some View {
        // Not scrollable: the illustration and gaps shrink while the keyboard is up.
        PairingDevicePageSubComponent(title: Text("Your Device Ready"), isScrollable: false) {
            Spacer(minLength: 24)
                .frame(maxHeight: 38)

            // TODO: Swap for the device illustration once it is designed.
            Image(.pairingIllustrationPlaceholder)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 218, maxHeight: 218)
                .layoutPriority(1)
                .accessibilityHidden(true)

            Spacer(minLength: 32)
                .frame(maxHeight: 70)

            VStack(spacing: 12) {
                PairingDeviceTextFieldSubComponent(label: "Device Name", text: $deviceName)
                    .textInputAutocapitalization(.sentences)
                PairingDeviceRoomPickerSubComponent(label: "Room", rooms: rooms, selection: $selectedRoomID)

                if let roomsFailureMessage {
                    HStack(spacing: 8) {
                        Text(roomsFailureMessage)
                            .font(.footnote)
                            .foregroundStyle(PairingDeviceColor.textSubtle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Button("Retry", action: onRetryRooms)
                            .font(.footnote.weight(.semibold))
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.horizontal, 37)

            Spacer(minLength: 24)
        }
    }
}

#Preview {
    @Previewable @State var deviceName = "Buat kamar"
    @Previewable @State var roomID = "jatayu"

    PairingDeviceReadyPageSubComponent(
        deviceName: $deviceName,
        rooms: PairingDeviceViewModel().rooms,
        selectedRoomID: $roomID
    )
    .background(PairingDeviceColor.backgroundTop)
    .environment(\.colorScheme, .dark)
}
