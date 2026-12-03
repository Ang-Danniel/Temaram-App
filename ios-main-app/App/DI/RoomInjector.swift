//
//  RoomInjector.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation
import Swinject

/// Registers the room data source, repository and use cases. View models
/// aren't registered: views build them from these use cases.
struct RoomInjector: Assembly {
    func assemble(container: Container) {
        container.register(RoomDataSource.self) { resolver in
            RoomDataSourceImpl(api: resolver.resolve(HttpRequest.self)!)
        }.inObjectScope(.container)

        container.register(RoomRepository.self) { resolver in
            RoomRepositoryImpl(dataSource: resolver.resolve(RoomDataSource.self)!)
        }.inObjectScope(.container)

        container.register(ListRoomsUseCase.self) { resolver in
            ListRoomsUseCaseImpl(repository: resolver.resolve(RoomRepository.self)!)
        }.inObjectScope(.container)

        // Container scope matters here: the one instance is what lets
        // overlapping calls share a request instead of creating two rooms.
        container.register(GetOrCreateRoomsUseCase.self) { resolver in
            GetOrCreateRoomsUseCaseImpl(repository: resolver.resolve(RoomRepository.self)!)
        }.inObjectScope(.container)

        container.register(CreateRoomUseCase.self) { resolver in
            CreateRoomUseCaseImpl(repository: resolver.resolve(RoomRepository.self)!)
        }.inObjectScope(.container)

        container.register(RenameRoomUseCase.self) { resolver in
            RenameRoomUseCaseImpl(repository: resolver.resolve(RoomRepository.self)!)
        }.inObjectScope(.container)

        container.register(DeleteRoomUseCase.self) { resolver in
            DeleteRoomUseCaseImpl(repository: resolver.resolve(RoomRepository.self)!)
        }.inObjectScope(.container)
    }
}
