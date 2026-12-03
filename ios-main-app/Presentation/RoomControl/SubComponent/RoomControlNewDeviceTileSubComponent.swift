//
//  RoomControlNewDeviceTileSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI

/// Dashed tile at the end of a device grid that adds a device there.
struct RoomControlNewDeviceTileSubComponent: View {

    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text("+ New Device")
                .font(.roomControlTileStatus)
                .foregroundStyle(RoomControlColor.textSubtle)
                .multilineTextAlignment(.center)
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 94)
                .overlay {
                    RoundedRectangle(cornerRadius: 32)
                        .strokeBorder(RoomControlColor.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
                .contentShape(.rect(cornerRadius: 32))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    RoomControlNewDeviceTileSubComponent(onTap: {})
        .frame(width: 179)
        .padding()
        .background(RoomControlColor.wall)
}
