//
//  RoomControlRoom.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

/// A tab above the device list: every device, or one room.
struct RoomControlRoom: Identifiable, Hashable {
    let id: String
    let name: String

    /// The first tab, which shows the devices of every room.
    static let allDevices = RoomControlRoom(id: "all", name: "All Device")

    var isAllDevices: Bool { self == .allDevices }
}
