//
//  PresetInjector.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import Foundation
import Swinject

/// Registers every component of the Preset Management module into the Dependency Injection container.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Dependency Injection (Core Infrastructure) Layer**, `PresetInjector` conforms to Swinject's `Assembly`
/// protocol to assemble all data sources, repositories, and domain use cases for preset configurations. View models are
/// built by their views from the resolved use cases, so none are registered here.
/// Applied once during application initialization.
struct PresetInjector: Assembly {
    
    /// Assembles dependencies into the provided Swinject container.
    ///
    /// - Parameter container: The shared `Container` instance managing component lifecycles.
    func assemble(container: Container) {
        
        // MARK: - 1. Data Sources (Singleton Scope)
        
        // Registered with `.container` scope to handle remote HTTP network requests for preset endpoints.
        // Injects the shared `HttpRequest` singleton helper instance.
        container.register(PresetDataSource.self) { resolver in
            PresetDataSourceImpl(
                api: resolver.resolve(HttpRequest.self)!
            )
        }.inObjectScope(.container)

        // Humie's presets and collection, bundled with the app.
        container.register(HumiePresetLocalDataSource.self) { _ in
            HumiePresetLocalDataSourceImpl()
        }.inObjectScope(.container)

        // The recently played preset ids, kept in `UserDefaults`.
        container.register(RecentPresetLocalDataSource.self) { _ in
            RecentPresetLocalDataSourceImpl()
        }.inObjectScope(.container)
        
        // The favorited preset ids, kept in `UserDefaults`: the API has no favorite field.
        container.register(FavoritePresetLocalDataSource.self) { _ in
            FavoritePresetLocalDataSourceImpl()
        }.inObjectScope(.container)

        // The user's own collections, kept in `UserDefaults` until the backend has an endpoint.
        container.register(PresetCollectionLocalDataSource.self) { _ in
            PresetCollectionLocalDataSourceImpl()
        }.inObjectScope(.container)
        
        // MARK: - 2. Repositories (Singleton Scope)
        
        // Registered with `.container` scope to act as the single source of truth for preset operations.
        // Merges Humie's bundled presets with the user's and the community's from the API and translates DTOs into domain entities.
        container.register(PresetRepository.self) { resolver in
            PresetRepositoryImpl(
                dataSource: resolver.resolve(PresetDataSource.self)!,
                humieDataSource: resolver.resolve(HumiePresetLocalDataSource.self)!
            )
        }.inObjectScope(.container)

        container.register(PresetCollectionRepository.self) { resolver in
            PresetCollectionRepositoryImpl(
                humieDataSource: resolver.resolve(HumiePresetLocalDataSource.self)!,
                localDataSource: resolver.resolve(PresetCollectionLocalDataSource.self)!
            )
        }.inObjectScope(.container)

        container.register(RecentPresetRepository.self) { resolver in
            RecentPresetRepositoryImpl(
                dataSource: resolver.resolve(RecentPresetLocalDataSource.self)!
            )
        }.inObjectScope(.container)

        container.register(FavoritePresetRepository.self) { resolver in
            FavoritePresetRepositoryImpl(
                dataSource: resolver.resolve(FavoritePresetLocalDataSource.self)!
            )
        }.inObjectScope(.container)

        // MARK: - 3. Use Cases (Singleton / Stateless Scope)
        
        container.register(ListPresetsUseCase.self) { resolver in
            ListPresetsUseCaseImpl(
                repository: resolver.resolve(PresetRepository.self)!
            )
        }.inObjectScope(.container)
        
        container.register(GetPresetDetailUseCase.self) { resolver in
            GetPresetDetailUseCaseImpl(
                repository: resolver.resolve(PresetRepository.self)!
            )
        }.inObjectScope(.container)
        
        container.register(AddPresetUseCase.self) { resolver in
            AddPresetUseCaseImpl(
                repository: resolver.resolve(PresetRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(EditPresetUseCase.self) { resolver in
            EditPresetUseCaseImpl(
                repository: resolver.resolve(PresetRepository.self)!
            )
        }.inObjectScope(.container)
        
        container.register(DeletePresetUseCase.self) { resolver in
            DeletePresetUseCaseImpl(
                repository: resolver.resolve(PresetRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(ListPresetCollectionsUseCase.self) { resolver in
            ListPresetCollectionsUseCaseImpl(
                repository: resolver.resolve(PresetCollectionRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(CreatePresetCollectionUseCase.self) { resolver in
            CreatePresetCollectionUseCaseImpl(
                repository: resolver.resolve(PresetCollectionRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(UpdatePresetCollectionUseCase.self) { resolver in
            UpdatePresetCollectionUseCaseImpl(
                repository: resolver.resolve(PresetCollectionRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(DeletePresetCollectionUseCase.self) { resolver in
            DeletePresetCollectionUseCaseImpl(
                repository: resolver.resolve(PresetCollectionRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(GetRecentPresetIDsUseCase.self) { resolver in
            GetRecentPresetIDsUseCaseImpl(
                repository: resolver.resolve(RecentPresetRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(MarkPresetPlayedUseCase.self) { resolver in
            MarkPresetPlayedUseCaseImpl(
                repository: resolver.resolve(RecentPresetRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(GetFavoritePresetIDsUseCase.self) { resolver in
            GetFavoritePresetIDsUseCaseImpl(
                repository: resolver.resolve(FavoritePresetRepository.self)!
            )
        }.inObjectScope(.container)

        container.register(SetPresetFavoriteUseCase.self) { resolver in
            SetPresetFavoriteUseCaseImpl(
                repository: resolver.resolve(FavoritePresetRepository.self)!
            )
        }.inObjectScope(.container)
    }
}
