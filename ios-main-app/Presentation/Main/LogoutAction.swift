//
//  LogoutAction.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Ends the session from anywhere in the app.
///
/// `MainApp` fills it in with `MainAppViewModel.logout()`, so the phase moves back
/// to sign-in. Views call it like a function: `await logout()`.
struct LogoutAction {
    private let action: () async -> Void

    init(_ action: @escaping () async -> Void) {
        self.action = action
    }

    func callAsFunction() async {
        await action()
    }
}

extension EnvironmentValues {
    @Entry var logout = LogoutAction {}
}
