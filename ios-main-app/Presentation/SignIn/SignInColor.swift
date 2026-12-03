//
//  SignInColor.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Colors of the sign-in screen, taken from the design's tokens.
enum SignInColor {
    /// `bg/canvas` #12161A
    static let background = Color(red: 0x12 / 255, green: 0x16 / 255, blue: 0x1A / 255)
    /// `text/default` #F4F4F5
    static let text = Color(red: 0xF4 / 255, green: 0xF4 / 255, blue: 0xF5 / 255)
    /// Label on the white button, #0F1117
    static let buttonLabel = Color(red: 0x0F / 255, green: 0x11 / 255, blue: 0x17 / 255)
    /// Sign-in failure message.
    static let error = Color(red: 1, green: 0.55, blue: 0.5)
}
