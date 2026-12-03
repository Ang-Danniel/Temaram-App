//
//  AmbienceWindowOpening.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// How far a parent has opened the player's window. A transition uses it to
/// draw the curtains aside and lift the window bars before it carries the
/// scene somewhere else.
///
/// The player never changes this itself. At the default values the window
/// looks and behaves exactly as it does without a parent.
struct AmbienceWindowOpening: Equatable {
    /// 0 = curtains drawn, 1 = pulled out of the window.
    var curtain: CGFloat = 0
    /// 0 = bars in place, 1 = lifted out through the top.
    var sash: CGFloat = 0
    /// Hides the scene while a transition draws it in its own layer.
    var isSceneHidden = false
}

extension EnvironmentValues {
    /// Read by `WindowSceneSubComponent`.
    @Entry var ambienceWindowOpening = AmbienceWindowOpening()
    /// Called when the window is tapped. `nil` leaves the window inert.
    @Entry var ambienceWindowTap: (() -> Void)?
    /// Receives the window's frame in global coordinates.
    @Entry var ambienceWindowFrame: ((CGRect) -> Void)?
}
