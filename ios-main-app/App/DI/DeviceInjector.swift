//
//  DeviceInjector.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation
import Swinject

/// Registers every component of the Device Management module into the Dependency Injection container.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Dependency Injection (Core Infrastructure) Layer**, `DeviceInjector` conforms to Swinject's `Assembly`
/// protocol to assemble all data sources, repositories, domain use cases, and presentation controllers for hardware device management.
/// Applied once during application initialization.
struct DeviceInjector: Assembly {
    
    /// Assembles dependencies into the provided Swinject container.
    ///
    /// - Parameter container: The shared `Container` instance managing component lifecycles.
    func assemble(container: Container) {
        
        // MARK: - 1. Data Sources (Singleton Scope)
        
        // Registered with `.container` scope to handle remote HTTP network requests for device management endpoints.
        // Injects the shared `HttpRequest` singleton helper instance.
        container.register(DeviceDataSource.self) { resolver in
            DeviceDataSourceImpl(
                api: resolver.resolve(HttpRequest.self)!
            )
        }.inObjectScope(.container)
        
        // MARK: - 2. Repositories (Singleton Scope)
        
        // Registered with `.container` scope to act as the single source of truth for IoT hardware operations.
        // Coordinates raw network requests via `DeviceDataSource` and translates raw DTO payloads into clean domain entities.
        container.register(DeviceRepository.self) { resolver in
            DeviceRepositoryImpl(
                dataSource: resolver.resolve(DeviceDataSource.self)!
            )
        }.inObjectScope(.container)
        
        // MARK: - 3. Use Cases (Singleton / Stateless Scope)
        
        // Registers the `ListDevicesUseCase` business logic component with `.container` scope.
        container.register(ListDevicesUseCase.self) { resolver in
            ListDevicesUseCaseImpl(
                repository: resolver.resolve(DeviceRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `RegisterNewDeviceUseCase` business logic component with `.container` scope.
        container.register(RegisterNewDeviceUseCase.self) { resolver in
            RegisterNewDeviceUseCaseImpl(
                repository: resolver.resolve(DeviceRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `UnpairDeviceUseCase` business logic component with `.container` scope.
        container.register(UnpairDeviceUseCase.self) { resolver in
            UnpairDeviceUseCaseImpl(
                repository: resolver.resolve(DeviceRepository.self)!
            )
        }.inObjectScope(.container)
        
        // Registers the `MoveDeviceRoomUseCase` business logic component with `.container` scope.
        container.register(MoveDeviceRoomUseCase.self) { resolver in
            MoveDeviceRoomUseCaseImpl(
                repository: resolver.resolve(DeviceRepository.self)!
            )
        }.inObjectScope(.container)
    }
}
