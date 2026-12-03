//
//  RoomRepositoryImpl.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

final class RoomRepositoryImpl: RoomRepository {
    private let dataSource: RoomDataSource

    init(dataSource: RoomDataSource) {
        self.dataSource = dataSource
    }

    func listRooms() async -> ProcessResultData<[Room]> {
        do {
            let response = try await dataSource.listRooms()
            return ProcessResultData(
                message: "Rooms retrieved successfully.",
                data: response.rooms.map { $0.toEntity() }
            )
        } catch {
            return Self.failure(error, doing: "load your rooms")
        }
    }

    func createRoom(name: String) async -> ProcessResultData<String> {
        do {
            let response = try await dataSource.createRoom(request: RoomNameRequest(name: name))
            return ProcessResultData(message: "Room created successfully.", data: response.roomId)
        } catch {
            return Self.failure(error, doing: "create the room")
        }
    }

    func renameRoom(roomId: String, name: String) async -> ProcessResultData<Bool> {
        do {
            try await dataSource.updateRoom(roomId: roomId, request: RoomNameRequest(name: name))
            return ProcessResultData(message: "Room renamed successfully.", data: true)
        } catch {
            return Self.failure(error, doing: "rename the room")
        }
    }

    func deleteRoom(roomId: String) async -> ProcessResultData<Bool> {
        do {
            try await dataSource.deleteRoom(roomId: roomId)
            return ProcessResultData(message: "Room deleted successfully.", data: true)
        } catch {
            return Self.failure(error, doing: "delete the room")
        }
    }

    /// A user-facing failure for `action`, e.g. "Couldn't load your rooms (Error 500)."
    private static func failure<T>(_ error: Error, doing action: String) -> ProcessResultData<T> {
        let message: String
        switch error {
        case HttpError.unauthorized:
            message = "Session expired. Please log in again."
        case HttpError.badResponse(let statusCode):
            message = "Couldn't \(action) (Error \(statusCode))."
        case HttpError.decodingError:
            message = "Couldn't read the server's response."
        case HttpError.invalidUrl:
            message = "Invalid API endpoint address."
        case is URLError:
            message = "Failed to connect to the network. Please check your internet connection."
        default:
            message = "Couldn't \(action). Please try again."
        }
        // No `exception:` here: `ProcessResultData.message` would return the
        // error's `localizedDescription` instead of this message.
        return .errorObject(message: message)
    }
}
