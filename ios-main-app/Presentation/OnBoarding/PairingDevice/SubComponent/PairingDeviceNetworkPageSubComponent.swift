//
//  PairingDeviceNetworkPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// "Discovered Network": the Wi-Fi name and password the device should join.
struct PairingDeviceNetworkPageSubComponent: View {
    @Binding var ssid: String
    @Binding var password: String

    var body: some View {
        // Not scrollable: the illustration and gaps shrink while the keyboard is up.
        PairingDevicePageSubComponent(title: Text("Discovered Network"), isScrollable: false) {
            Spacer(minLength: 24)
                .frame(maxHeight: 38)

            // TODO: Swap for the network illustration once it is designed.
            Image(.pairingIllustrationPlaceholder)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 218, maxHeight: 218)
                .layoutPriority(1)
                .accessibilityHidden(true)

            Spacer(minLength: 32)
                .frame(maxHeight: 76)

            VStack(spacing: 12) {
                PairingDeviceTextFieldSubComponent(label: "SSID", text: $ssid)
                PairingDeviceTextFieldSubComponent(label: "Password", text: $password, isSecure: true)
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(.horizontal, 37)

            Spacer(minLength: 24)
        }
    }
}

#Preview {
    @Previewable @State var ssid = "SwiftFun"
    @Previewable @State var password = ""

    PairingDeviceNetworkPageSubComponent(ssid: $ssid, password: $password)
        .background(PairingDeviceColor.backgroundTop)
        .environment(\.colorScheme, .dark)
}
