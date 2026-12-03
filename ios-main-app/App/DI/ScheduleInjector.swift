//
//  ScheduleInjector.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation
import Swinject

/// Registers every component of the Routine Schedule module into the Dependency Injection container.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Dependency Injection (Core Infrastructure) Layer**, `ScheduleInjector` conforms to Swinject's `Assembly`
/// protocol to assemble all data sources, repositories, domain use cases, and presentation controllers for automation routine management.
/// Applied once during application initialization.
struct ScheduleInjector: Assembly {
    
    /// Assembles dependencies into the provided Swinject container.
    ///
    /// - Parameter container: The shared `Container` instance managing component lifecycles.
    func assemble(container: Container) {
        
        // MARK: - 1. Data Sources (Singleton Scope)
        
        // Registered with `.container` scope to handle low-level remote network calls for automation schedule endpoints.
        // Injects the shared `HttpRequest` singleton helper instance.
        container.register(ScheduleDataSource.self) { resolver in
            ScheduleDataSourceImpl(
                api: resolver.resolve(HttpRequest.self)!
            )
        }.inObjectScope(.container)
        
        // MARK: - 2. Repositories (Singleton Scope)
        
        // Registered with `.container` scope to act as the single source of truth for routine schedule business operations.
        // Manages data mapping from DTOs to Domain Entities and wraps execution results in `ProcessResultData`.
        container.register(ScheduleRepository.self) { resolver in
            ScheduleRepositoryImpl(
                dataSource: resolver.resolve(ScheduleDataSource.self)!
            )
        }.inObjectScope(.container)
        
        // MARK: - 3. Use Cases (Singleton / Stateless Scope)
        
        // Registers the `ListSchedulesUseCase` business logic component with `.container` scope.
        container.register(ListSchedulesUseCase.self) { resolver in
            ListSchedulesUseCaseImpl(
                repository: resolver.resolve(ScheduleRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `CreateScheduleUseCase` business logic component with `.container` scope.
        container.register(CreateScheduleUseCase.self) { resolver in
            CreateScheduleUseCaseImpl(
                repository: resolver.resolve(ScheduleRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `GetScheduleDetailUseCase` business logic component with `.container` scope.
        container.register(GetScheduleDetailUseCase.self) { resolver in
            GetScheduleDetailUseCaseImpl(
                repository: resolver.resolve(ScheduleRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `UpdateScheduleUseCase` business logic component with `.container` scope.
        container.register(UpdateScheduleUseCase.self) { resolver in
            UpdateScheduleUseCaseImpl(
                repository: resolver.resolve(ScheduleRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `DeleteScheduleUseCase` business logic component with `.container` scope.
        container.register(DeleteScheduleUseCase.self) { resolver in
            DeleteScheduleUseCaseImpl(
                repository: resolver.resolve(ScheduleRepository.self)!
            )
        }.inObjectScope(.container)

        // `ScheduleHelper` is not registered: `ScheduleView` builds it from
        // these use cases, so DI stays domain-only.
    }
}
