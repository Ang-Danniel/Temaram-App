//
//  GetOrCreateRoomsUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Loads the user's rooms. When they have none, creates "My First Room"
/// first, so there is always a room to put devices in and sync to.
///
/// Pairing, Home Sync and Room Control all start from this. Calls that
/// overlap share one request, so two screens loading at once can't create
/// the room twice.
protocol GetOrCreateRoomsUseCase {
    func execute() async -> ProcessResultData<[Room]>
}

final class GetOrCreateRoomsUseCaseImpl: GetOrCreateRoomsUseCase {
    private let repository: RoomRepository
    private var inFlight: Task<ProcessResultData<[Room]>, Never>?

    init(repository: RoomRepository) {
        self.repository = repository
    }

    func execute() async -> ProcessResultData<[Room]> {
        if let inFlight {
            return await inFlight.value
        }
        let task = Task { await loadOrCreate() }
        inFlight = task
        let result = await task.value
        inFlight = nil
        return result
    }

    private func loadOrCreate() async -> ProcessResultData<[Room]> {
        let listed = await repository.listRooms()
        guard listed.success, let rooms = listed.data else { return listed }
        guard rooms.isEmpty else { return listed }

        let created = await repository.createRoom(name: Room.defaultName)
        guard created.success, let roomId = created.data else {
            return .errorObject(message: created.message)
        }
        return ProcessResultData(
            message: "Created \(Room.defaultName).",
            data: [Room(id: roomId, name: Room.defaultName)]
        )
    }
}
