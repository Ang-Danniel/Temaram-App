//
//  LogoutButton.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import SwiftUI

/// A destructive "Log Out" row. Ends the session through the `logout` environment
/// action, which `MainApp` provides, so the app moves back to sign-in.
struct LogoutButton: View {
    @Environment(\.logout) private var logout
    @State private var isLoggingOut = false

    var body: some View {
        Button(role: .destructive) {
            isLoggingOut = true
            Task {
                await logout()
                isLoggingOut = false
            }
        } label: {
            Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
        }
        .disabled(isLoggingOut)
    }
}
