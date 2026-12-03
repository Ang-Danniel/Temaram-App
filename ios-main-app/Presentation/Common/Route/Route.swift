//
//  AppRoute.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import SwiftUI

/// Represents the explicit navigation destinations supported across the app hierarchy.
enum Route: Hashable {
    case account
    case schedule
    case roomControl
    case temaramControl

    // MARK: - View Factory
    
    /// Resolves the corresponding SwiftUI `View` for the specified route destination.
    ///
    /// Encapsulates view creation directly inside the navigation module, allowing passive root views
    /// such as `MainApp` to bind via `.navigationDestination(for: Route.self)`.
    @ViewBuilder
    func destinationView() -> some View {
        switch self {
        case .account:
            AccountView()
        case .schedule:
            ScheduleView()
        case .roomControl:
            RoomControlView()
        case .temaramControl:
            TemaramControlView()
        }
    }
}
