//
//  AppleCredential.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

/// The parts of a "Sign in with Apple" result the domain needs, as plain values.
///
/// The presentation layer runs the Apple sheet and copies what it gets into this,
/// so the domain never imports `AuthenticationServices`.
struct AppleCredential: Equatable {
    /// The identity token (JWT) the backend verifies.
    let identityToken: String

    /// The user's name. Apple only sends it the first time an Apple ID authorizes the app.
    let fullName: String?

    /// The user's email. Apple only sends it the first time an Apple ID authorizes the app.
    let email: String?
}
