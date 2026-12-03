//
//  AuthInjector.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 01/11/26.
//

import Foundation
import Swinject

/// Registers every component of the Authentication (Auth) module, ending with `AuthFacade`.
///
/// Everything here is a long-lived singleton (managers, data sources, repositories,
/// use cases and the facade). Applied once at launch by `initInjection()`.
struct AuthInjector: Assembly {
    func assemble(container: Container) {
        // MARK: - 1. Helpers & Managers (Singleton Scope)

        // Registered with `.container` scope to maintain a single memory reference throughout the application
        // lifecycle.
        // This ensures that token state updates remain synchronized across all network requests.
        container.register(TokenManager.self) { _ in
            TokenManager(token: nil)
        }.inObjectScope(.container)

        // Registered with `.container` scope as the shared HTTP client helper instance.
        // Injects the singleton `TokenManager` to automatically append Bearer tokens to outgoing API requests.
        container.register(HttpRequest.self) { resolver in
            let tokenManager = resolver.resolve(TokenManager.self)!
            return HttpRequest(
                baseUrl: "REDACTED",
                tokenManager: tokenManager
            )
        }.inObjectScope(.container)

        // MARK: - 2. Data Sources (Singleton Scope)

        // Registered with `.container` scope to handle low-level remote authentication API requests.
        // Injects `HttpRequest` to process network calls.
        container.register(AuthDataSource.self) { resolver in
            AuthDataSourceImpl(
                api: resolver.resolve(HttpRequest.self)!
            )
        }.inObjectScope(.container)

        // MARK: - 3. Repositories (Singleton Scope)

        // Registered with `.container` scope to act as the single source of truth for authentication business
        // operations.
        // Coordinates between `AuthDataSource` (for API execution) and `TokenManager` (for session storage).
        container.register(AuthRepository.self) { resolver in
            AuthRepositoryImpl(
                dataSource: resolver.resolve(AuthDataSource.self)!,
                tokenManager: resolver.resolve(TokenManager.self)!
            )
        }.inObjectScope(.container)

        // MARK: - 4. Use Cases (Singleton / Stateless Scope)

        // Registers the `LoginUseCase` business logic component with `.container` scope.
        container.register(LoginUseCase.self) { resolver in
            LoginUseCaseImpl(
                repository: resolver.resolve(AuthRepository.self)!
            )
        }.inObjectScope(.container)

        // Registers the `RegisterUseCase` business logic component with `.container` scope.
        container.register(RegisterUseCase.self) { resolver in
            RegisterUseCaseImpl(
                repository: resolver.resolve(AuthRepository.self)!
            )
        }.inObjectScope(.container)

        // Registers the `LogoutUseCase` business logic component with `.container` scope.
        container.register(LogoutUseCase.self) { resolver in
            LogoutUseCaseImpl(
                repository: resolver.resolve(AuthRepository.self)!
            )
        }.inObjectScope(.container)

        // Registers the `AppleLoginUseCase` business logic component with `.container` scope.
        container.register(AppleLoginUseCase.self) { resolver in
            AppleLoginUseCaseImpl(
                repository: resolver.resolve(AuthRepository.self)!
            )
        }.inObjectScope(.container)

        // Reads the stored session through the repository, so nothing above Data touches `TokenManager`.
        container.register(GetSessionStateUseCase.self) { resolver in
            GetSessionStateUseCaseImpl(
                repository: resolver.resolve(AuthRepository.self)!
            )
        }.inObjectScope(.container)

        // MARK: - 5. Facade (Singleton / Stateless Scope)

        // Groups the auth use cases behind one entry point for the presentation layer.
        // Stateless, so one shared instance is safe.
        container.register(AuthFacade.self) { resolver in
            AuthFacadeImpl(
                appleLoginUseCase: resolver.resolve(AppleLoginUseCase.self)!,
                logoutUseCase: resolver.resolve(LogoutUseCase.self)!,
                getSessionStateUseCase: resolver.resolve(GetSessionStateUseCase.self)!
            )
        }.inObjectScope(.container)
    }
}
