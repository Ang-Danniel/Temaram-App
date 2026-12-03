//
//  AppleCredentialProvider.swift
//  ios-main-app
//
//  Created by Danniel on 21/11/26.
//

import AuthenticationServices
import SwiftUI

// MARK: - Protocol

/// Gets a "Sign in with Apple" credential for the sign-in screen.
///
/// A seam so previews can sign in: the Apple sheet can't appear in an Xcode
/// preview, so they pass a provider that returns a made-up credential instead.
protocol AppleCredentialProvider {
    func credential(using controller: AuthorizationController) async throws -> AppleCredential
}

// MARK: - Implementation

/// Shows the system Apple sheet and copies the result into plain values for the domain.
struct SystemAppleCredentialProvider: AppleCredentialProvider {
    func credential(using controller: AuthorizationController) async throws -> AppleCredential {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]

        guard case .appleID(let appleID) = try await controller.performRequest(request),
              let tokenData = appleID.identityToken,
              let token = String(data: tokenData, encoding: .utf8)
        else {
            throw SignInError.invalidCredential
        }

        // Apple only sends the name and email the first time this Apple ID authorizes the app.
        let fullName = appleID.fullName
            .map { PersonNameComponentsFormatter.localizedString(from: $0, style: .default) }
            .flatMap { $0.isEmpty ? nil : $0 }

        return AppleCredential(identityToken: token, fullName: fullName, email: appleID.email)
    }
}
