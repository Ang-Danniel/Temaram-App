#if DEBUG
//
//  RoomPreviewData.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Rooms and devices shaped like `GET /room` and `GET /devices`, with
/// stand-in use cases for SwiftUI previews of Room Control, Home Sync and
/// pairing. Nothing here touches the network.
enum RoomPreviewData {

    static let rooms: [Room] = [
        Room(id: "7cd26a5b682d", name: "Bedroom"),
        Room(id: "68255f656543", name: "Living Room")
    ]

    /// Two devices in the bedroom, one in the living room and one whose
    /// room was deleted, which shows only under All Device.
    static let devices: [Device] = [
        device("00000003", room: "Bedroom"),
        device("00000007", room: "Bedroom"),
        device("00000012", room: "Living Room"),
        device("00000020", room: "Old Studio")
    ]

    /// Rooms as the get-or-create use case returns them. With no `rooms`,
    /// it "creates" My First Room, like the real one. With `fails`, it fails.
    static func roomsUseCase(_ rooms: [Room]? = nil, fails: Bool = false) -> GetOrCreateRoomsUseCase {
        PreviewRoomsUseCase(store: PreviewRoomStore(rooms: rooms ?? self.rooms), fails: fails)
    }

    static func devicesUseCase(_ devices: [Device]? = nil, fails: Bool = false) -> ListDevicesUseCase {
        PreviewDevicesUseCase(devices: devices ?? self.devices, fails: fails)
    }

    /// A Room Control view model backed by the stand-ins.
    static func roomControlViewModel(
        rooms: [Room]? = nil,
        devices: [Device]? = nil,
        fails: Bool = false
    ) -> RoomControlViewModel {
        let store = PreviewRoomStore(rooms: rooms ?? self.rooms)
        return RoomControlViewModel(
            listRoomsUseCase: PreviewRoomsUseCase(store: store, fails: fails),
            listDevicesUseCase: devicesUseCase(devices, fails: fails),
            createRoomUseCase: PreviewCreateRoomUseCase(store: store)
        )
    }

    private static func device(_ id: String, room: String) -> Device {
        Device(
            deviceId: id,
            skuId: "2026wd777001",
            macAddress: "21:f2:a4:6f:01:04",
            registeredAt: "2026-11-03T06:03:27.042Z",
            createdAt: "2026-11-03T06:03:27.042Z",
            updatedAt: "2026-11-03T06:03:27.042Z",
            deviceRoom: room
        )
    }
}

/// Rooms kept in memory, so a room created in a preview shows up on reload.
private final class PreviewRoomStore {
    var rooms: [Room]

    init(rooms: [Room]) {
        self.rooms = rooms
    }
}

private struct PreviewRoomsUseCase: GetOrCreateRoomsUseCase {
    let store: PreviewRoomStore
    let fails: Bool

    func execute() async -> ProcessResultData<[Room]> {
        if fails { return .errorObject(message: "The server didn't respond.") }
        if store.rooms.isEmpty {
            store.rooms = [Room(id: "preview-first-room", name: Room.defaultName)]
        }
        return ProcessResultData(message: "", data: store.rooms)
    }
}

private struct PreviewCreateRoomUseCase: CreateRoomUseCase {
    let store: PreviewRoomStore

    func execute(name: String) async -> ProcessResultData<String> {
        let room = Room(id: "preview-\(UUID().uuidString.prefix(8))", name: name)
        store.rooms.append(room)
        return ProcessResultData(message: "", data: room.id)
    }
}

private struct PreviewDevicesUseCase: ListDevicesUseCase {
    let devices: [Device]
    let fails: Bool

    func execute() async -> ProcessResultData<[Device]> {
        fails ? .errorObject(message: "The server didn't respond.") : ProcessResultData(message: "", data: devices)
    }
}
#endif
