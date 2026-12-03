//
//  SignInError.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import Foundation

enum SignInError: LocalizedError {
    /// Apple returned something other than an Apple ID credential, or no identity token.
    case invalidCredential

    var errorDescription: String? {
        switch self {
        case .invalidCredential:
            "Apple didn't return a valid sign-in. Please try again."
        }
    }
}
