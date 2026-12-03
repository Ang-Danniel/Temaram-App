//
//  RoomDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

// MARK: - Protocol

/// The `/room` endpoints.
protocol RoomDataSource {
    func listRooms() async throws -> RoomListResponse
    func createRoom(request: RoomNameRequest) async throws -> RoomIdDTO
    func updateRoom(roomId: String, request: RoomNameRequest) async throws
    func deleteRoom(roomId: String) async throws
}

// MARK: - Implementation

final class RoomDataSourceImpl: RoomDataSource {
    private let api: HttpRequest

    init(api: HttpRequest) {
        self.api = api
    }

    func listRooms() async throws -> RoomListResponse {
        let (rawData, _) = try await api.get(endpoint: "/room")
        return try decodeData(RoomListResponse.self, from: rawData)
    }

    func createRoom(request: RoomNameRequest) async throws -> RoomIdDTO {
        let payload = try JSONEncoder().encode(request)
        let (rawData, _) = try await api.post(endpoint: "/room", body: payload)
        return try decodeData(RoomIdDTO.self, from: rawData)
    }

    func updateRoom(roomId: String, request: RoomNameRequest) async throws {
        let payload = try JSONEncoder().encode(request)
        _ = try await api.put(endpoint: "/room/\(roomId)", body: payload)
    }

    func deleteRoom(roomId: String) async throws {
        _ = try await api.delete(endpoint: "/room/\(roomId)")
    }

    /// Unwraps `data` from the `{ error, message, data }` envelope.
    private func decodeData<T: Decodable>(_ type: T.Type, from rawData: Data) throws -> T {
        do {
            return try JSONDecoder().decode(BaseResponse<T>.self, from: rawData).data
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
}
