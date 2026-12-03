//
//  PairingDeviceHeaderStyle.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

/// The header states the pairing container switches between.
enum PairingDeviceHeaderStyle: Equatable {
    /// Back button only.
    case back
    /// Back button and the step progress indicator.
    case progress
    /// No header (connecting).
    case hidden
}
