//
//  PairingDeviceTitleSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Bold serif page headline, e.g. "Device Discovery".
///
/// Pages pass the whole headline as one `Text` (with any highlighted phrase
/// interpolated), so the wording stays in the page that owns it.
struct PairingDeviceTitleSubComponent: View {
    let text: Text

    var body: some View {
        text
            .font(.lora(size: 34, weight: .bold, relativeTo: .largeTitle))
            .foregroundStyle(.white)
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

extension Text {
    /// The emphasised phrase inside a pairing headline.
    func pairingDeviceHighlight(_ color: Color) -> Text {
        font(.lora(size: 34, weight: .bold, italic: true, relativeTo: .largeTitle))
            .foregroundStyle(color)
    }
}

#Preview {
    VStack(spacing: 24) {
        PairingDeviceTitleSubComponent(text: Text("Device Discovery"))
        PairingDeviceTitleSubComponent(
            text: Text("Pairing your beloved\n\(Text("Smart Device").pairingDeviceHighlight(PairingDeviceColor.lavender))")
        )
    }
    .padding()
    .background(PairingDeviceColor.backgroundTop)
}
