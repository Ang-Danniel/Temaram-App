//
//  RoomDTO.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// A room in `GET /room`: `{ roomId, name, createdAt, updatedAt }`.
struct RoomDTO: Decodable {
    let roomId: String
    let name: String
    let createdAt: String?
    let updatedAt: String?

    func toEntity() -> Room {
        Room(id: roomId, name: name)
    }
}

/// `data` of `GET /room`: `{ length, rooms }`.
struct RoomListResponse: Decodable {
    let length: Int
    let rooms: [RoomDTO]
}

/// `data` of `POST /room`: `{ roomId }`.
struct RoomIdDTO: Decodable {
    let roomId: String
}

/// Body of `POST /room` and `PUT /room/{roomId}`.
struct RoomNameRequest: Encodable {
    let name: String
}
