//
//  RoomRepository.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// The user's rooms, kept on the server.
protocol RoomRepository {
    /// Every room the user owns.
    func listRooms() async -> ProcessResultData<[Room]>
    /// Creates a room and returns its id.
    func createRoom(name: String) async -> ProcessResultData<String>
    func renameRoom(roomId: String, name: String) async -> ProcessResultData<Bool>
    /// Deletes a room. The server also clears the room from its devices.
    func deleteRoom(roomId: String) async -> ProcessResultData<Bool>
}
