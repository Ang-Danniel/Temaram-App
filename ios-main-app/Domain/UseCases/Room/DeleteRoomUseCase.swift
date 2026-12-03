//
//  DeleteRoomUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Deletes a room.
protocol DeleteRoomUseCase {
    func execute(roomId: String) async -> ProcessResultData<Bool>
}

final class DeleteRoomUseCaseImpl: DeleteRoomUseCase {
    private let repository: RoomRepository

    init(repository: RoomRepository) {
        self.repository = repository
    }

    func execute(roomId: String) async -> ProcessResultData<Bool> {
        let trimmedId = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Room ID.")
        }
        return await repository.deleteRoom(roomId: trimmedId)
    }
}
