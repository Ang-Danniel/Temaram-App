//
//  RoomControlDeviceTileSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// A device on the Room Control list: its icon, name and what it is doing.
/// Lit while the device is on, dimmed while it is off or disconnected.
///
/// Like a Home app tile, it has two tap targets: the icon turns the device on
/// or off, and the rest of the tile opens its controls.
struct RoomControlDeviceTileSubComponent: View {

    let device: RoomControlDevice
    /// Turns the device on or off. Without it, the icon is not tappable.
    var onToggle: (() -> Void)?
    /// Opens the device's controls. Without it, the rest of the tile is not tappable.
    var onTap: (() -> Void)?

    /// Size of the icon circle, which is also the toggle's tap target.
    private static let iconSize: CGFloat = 50

    var body: some View {
        tileArea
            .overlay(alignment: .leading) {
                iconArea
                    .padding(.leading, 16)
            }
    }

    // MARK: - Tile

    @ViewBuilder
    private var tileArea: some View {
        if let onTap {
            Button(action: onTap) {
                tile
            }
            .buttonStyle(.plain)
            .accessibilityLabel(device.name)
            .accessibilityValue(device.statusText)
            .accessibilityHint("Opens the device's controls")
        } else {
            tile
                .accessibilityElement(children: .combine)
        }
    }

    /// The tile without its icon, which sits on top so it can take its own taps.
    private var tile: some View {
        HStack(spacing: 8) {
            Color.clear
                .frame(width: Self.iconSize, height: Self.iconSize)

            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .font(.roomControlTileName)
                Text(device.statusText)
                    .font(.roomControlTileStatus)
            }
            .lineLimit(1)
            .foregroundStyle(device.isActive ? .white : RoomControlColor.textDisabled)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 94)
        .background(
            device.isActive ? RoomControlColor.surfacePressed : RoomControlColor.surfaceInset,
            in: .rect(cornerRadius: 32)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 32)
                .strokeBorder(RoomControlColor.borderDefault)
        }
        .contentShape(.rect(cornerRadius: 32))
    }

    // MARK: - Icon

    @ViewBuilder
    private var iconArea: some View {
        if let onToggle {
            Button(action: onToggle) {
                icon
            }
            .buttonStyle(.plain)
            .accessibilityLabel(device.isOn ? "Turn off \(device.name)" : "Turn on \(device.name)")
        } else {
            icon
                .accessibilityHidden(true)
        }
    }

    private var icon: some View {
        Image(systemName: device.kind.symbolName)
            .font(.roomControlTileIcon)
            .foregroundStyle(device.isActive ? .white : RoomControlColor.borderStrong)
            .frame(width: Self.iconSize, height: Self.iconSize)
            .background {
                if device.isActive {
                    Circle().fill(RoomControlColor.secondary)
                } else {
                    Circle().strokeBorder(RoomControlColor.borderStrong)
                }
            }
            .contentShape(.circle)
    }
}

#Preview {
    @Previewable @State var devices = RoomControlDummyData.devices
    VStack(spacing: 12) {
        ForEach($devices) { $device in
            RoomControlDeviceTileSubComponent(
                device: device,
                onToggle: device.canToggle ? { withAnimation(.snappy) { device.isOn.toggle() } } : nil,
                onTap: device.canOpen ? {} : nil
            )
            .frame(width: 179)
        }
    }
    .padding()
    .background(RoomControlColor.wall)
}
