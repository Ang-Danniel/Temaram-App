//
//  GetSessionStateUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

// MARK: - Protocol

/// Reads whether there is a usable session on this device right now.
protocol GetSessionStateUseCase {
    func execute() -> AuthenticationState
}

// MARK: - Implementation

final class GetSessionStateUseCaseImpl: GetSessionStateUseCase {

    private let repository: AuthRepository

    init(repository: AuthRepository) {
        self.repository = repository
    }

    func execute() -> AuthenticationState {
        repository.currentSessionState()
    }
}
