//
//  CreateRoomUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Creates a room and returns its id. The name can't be blank.
protocol CreateRoomUseCase {
    func execute(name: String) async -> ProcessResultData<String>
}

final class CreateRoomUseCaseImpl: CreateRoomUseCase {
    private let repository: RoomRepository

    init(repository: RoomRepository) {
        self.repository = repository
    }

    func execute(name: String) async -> ProcessResultData<String> {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Room name cannot be empty.")
        }
        return await repository.createRoom(name: trimmedName)
    }
}
