//
//  HomeSyncRoomRowSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import SwiftUI

struct HomeSyncRoomRowSubComponent: View {

    let room: HomeSyncRoom
    let isSelected: Bool
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: room.iconName)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 50, height: 50)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(room.name)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(AmbiencePlayerFormatter.roomDeviceSummary(
                        lightCount: room.lightDeviceCount,
                        audioCount: room.audioDeviceCount
                    ))
                    .font(.footnote)
                    .foregroundStyle(.white)
                }

                Spacer(minLength: 8)

                selectionIndicator
            }
            .padding(16)
            .homeSyncCardStyle()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var selectionIndicator: some View {
        if isSelected {
            Image(systemName: "checkmark")
                // Fixed: the glyph sits in a fixed 22 pt box and isn't read out.
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 22, height: 22)
                .background(AmbiencePlayerColor.homeSyncChecked, in: .rect(cornerRadius: 8))
                .padding(.trailing, 10)
                .accessibilityHidden(true)
        } else {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(AmbiencePlayerColor.homeSyncUnchecked, lineWidth: 1)
                .frame(width: 22, height: 22)
                .padding(.trailing, 10)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Outlined rounded card used by every row in the Home Sync sheet.
    func homeSyncCardStyle() -> some View {
        background(AmbiencePlayerColor.homeSyncSheet, in: .rect(cornerRadius: 32))
            .overlay {
                RoundedRectangle(cornerRadius: 32)
                    .strokeBorder(AmbiencePlayerColor.borderDefault, lineWidth: 1)
            }
            .contentShape(.rect(cornerRadius: 32))
    }
}
