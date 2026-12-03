//
//  RenameRoomUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Renames a room. The new name can't be blank.
protocol RenameRoomUseCase {
    func execute(roomId: String, name: String) async -> ProcessResultData<Bool>
}

final class RenameRoomUseCaseImpl: RenameRoomUseCase {
    private let repository: RoomRepository

    init(repository: RoomRepository) {
        self.repository = repository
    }

    func execute(roomId: String, name: String) async -> ProcessResultData<Bool> {
        let trimmedId = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Room ID.")
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Room name cannot be empty.")
        }
        return await repository.renameRoom(roomId: trimmedId, name: trimmedName)
    }
}
