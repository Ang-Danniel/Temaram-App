//
//  RoomControlDeviceSectionSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// A section of the device list: its header, an optional group header, and
/// the devices in two columns ending with a "New Device" tile.
struct RoomControlDeviceSectionSubComponent: View {

    let title: String
    /// Kind of device in the grid, e.g. "Light Device", under the section header.
    var groupTitle: String?
    let devices: [RoomControlDevice]
    /// Turns a device on or off from its icon. Only called for devices that can be toggled.
    let onDeviceToggle: (RoomControlDevice) -> Void
    /// Opens a device's controls. Only called for devices that can be opened.
    let onDeviceTap: (RoomControlDevice) -> Void
    let onAddDevice: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Two columns, or one at accessibility text sizes so names aren't cut short.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.roomControlSectionTitle)
                .foregroundStyle(RoomControlColor.textDefault)
                .accessibilityAddTraits(.isHeader)

            if let groupTitle {
                Text(groupTitle)
                    .font(.roomControlGroupTitle)
                    .foregroundStyle(RoomControlColor.textDefault)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(devices) { device in
                    RoomControlDeviceTileSubComponent(
                        device: device,
                        onToggle: device.canToggle ? { onDeviceToggle(device) } : nil,
                        onTap: device.canOpen ? { onDeviceTap(device) } : nil
                    )
                }
                RoomControlNewDeviceTileSubComponent(onTap: onAddDevice)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    RoomControlDeviceSectionSubComponent(
        title: "Other Devices",
        groupTitle: "Light Device",
        devices: RoomControlDummyData.devices.filter { $0.kind == .light },
        onDeviceToggle: { _ in },
        onDeviceTap: { _ in },
        onAddDevice: {}
    )
    .padding()
    .background(RoomControlColor.wall)
}
