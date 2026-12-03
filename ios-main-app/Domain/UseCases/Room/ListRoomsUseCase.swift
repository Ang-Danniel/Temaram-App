//
//  ListRoomsUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Loads the user's rooms.
protocol ListRoomsUseCase {
    func execute() async -> ProcessResultData<[Room]>
}

final class ListRoomsUseCaseImpl: ListRoomsUseCase {
    private let repository: RoomRepository

    init(repository: RoomRepository) {
        self.repository = repository
    }

    func execute() async -> ProcessResultData<[Room]> {
        await repository.listRooms()
    }
}
