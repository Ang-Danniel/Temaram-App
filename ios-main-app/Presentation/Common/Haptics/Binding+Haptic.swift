//
//  Binding+Haptic.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import SwiftUI

extension Binding where Value: Equatable {
    /// The same binding, calling `play` whenever a control sets a new value.
    ///
    /// Unlike `onChange(of:)`, it ignores changes made in code, so a switch
    /// that follows other state (like "All Room" following the room picks)
    /// only plays when the user flips it.
    ///
    /// ```swift
    /// Toggle("Light", isOn: $isOn.playingHaptic { HapticManager.shared.impact(.light) })
    /// ```
    func playingHaptic(_ play: @escaping () -> Void) -> Binding<Value> {
        Binding {
            wrappedValue
        } set: { newValue in
            guard newValue != wrappedValue else { return }
            play()
            wrappedValue = newValue
        }
    }
}
