//
//  RoomControlViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI
import Observation

/// State of the Room Control screen: the rooms, the devices in the chosen
/// room, and the switch that turns the whole room on or off.
///
/// Rooms and devices come from the server, and new rooms are created there.
/// Whether a device is on is kept on this screen only, because the API
/// doesn't report or change it yet.
@Observable
final class RoomControlViewModel {

    /// Tabs above the list, starting with every device.
    private(set) var rooms: [RoomControlRoom] = [.allDevices]
    var selectedRoom = RoomControlRoom.allDevices
    private(set) var devices: [RoomControlDevice] = []
    /// Light whose Light Control sheet is open.
    var presentedLight: RoomControlDevice?

    /// Loading rooms and devices. A failed refresh keeps what was shown.
    private(set) var loadState: ScreenState<Void> = .idle

    /// Shows the alert that names a new room.
    var isNamingNewRoom = false
    /// The name typed in that alert.
    var newRoomName = ""
    /// True while the new room is being created.
    private(set) var isCreatingRoom = false
    /// Why the room couldn't be created; drives an alert.
    var createRoomErrorMessage: String?

    private let listRoomsUseCase: GetOrCreateRoomsUseCase
    private let listDevicesUseCase: ListDevicesUseCase
    private let createRoomUseCase: CreateRoomUseCase

    init(
        listRoomsUseCase: GetOrCreateRoomsUseCase,
        listDevicesUseCase: ListDevicesUseCase,
        createRoomUseCase: CreateRoomUseCase
    ) {
        self.listRoomsUseCase = listRoomsUseCase
        self.listDevicesUseCase = listDevicesUseCase
        self.createRoomUseCase = createRoomUseCase
    }

    // MARK: - Derived

    var temaramDevices: [RoomControlDevice] {
        devicesInSelectedRoom.filter { $0.kind == .temaram }
    }

    var lightDevices: [RoomControlDevice] {
        devicesInSelectedRoom.filter { $0.kind == .light }
    }

    /// True until the first load succeeds, while there is nothing to show.
    var isLoadingFirstTime: Bool {
        switch loadState {
        case .idle, .loading: !hasLoaded
        default: false
        }
    }

    /// Why loading failed, while there is nothing else to show.
    var failureMessage: String? {
        if case .failure(let message) = loadState, !hasLoaded { return message }
        return nil
    }

    private var hasLoaded = false

    /// On while any device in the room is on. Turning it on or off does the
    /// same to every connected device in the room.
    var isRoomOn: Bool {
        get { devicesInSelectedRoom.contains(where: \.isActive) }
        set {
            for index in devices.indices where isInSelectedRoom(devices[index]) && devices[index].isConnected {
                devices[index].isOn = newValue
            }
        }
    }

    private var devicesInSelectedRoom: [RoomControlDevice] {
        devices.filter(isInSelectedRoom)
    }

    private func isInSelectedRoom(_ device: RoomControlDevice) -> Bool {
        selectedRoom.isAllDevices || device.roomID == selectedRoom.id
    }

    // MARK: - Loading

    /// Loads rooms and devices together. Devices keep whether they were on
    /// across reloads.
    func load() async {
        loadState = .loading
        async let roomsResult = listRoomsUseCase.execute()
        async let devicesResult = listDevicesUseCase.execute()
        let (roomsResponse, devicesResponse) = await (roomsResult, devicesResult)

        guard roomsResponse.success, let loadedRooms = roomsResponse.data,
              devicesResponse.success, let loadedDevices = devicesResponse.data else {
            // The repositories' messages can be raw error descriptions, so
            // show one written for this screen.
            loadState = .failure(message: "Couldn't load your rooms and devices. Check your connection and try again.")
            return
        }

        let wasOn = Dictionary(uniqueKeysWithValues: devices.map { ($0.id, $0.isOn) })
        rooms = [.allDevices] + loadedRooms.map(RoomControlRoom.init(room:))
        devices = loadedDevices.map { device in
            var mapped = RoomControlDevice(device: device, rooms: loadedRooms)
            mapped.isOn = wasOn[mapped.id] ?? mapped.isOn
            return mapped
        }
        if !rooms.contains(selectedRoom) {
            selectedRoom = .allDevices
        }
        hasLoaded = true
        loadState = .success(data: ())
    }

    // MARK: - Actions

    /// Turns one device on or off, from its tile's icon.
    func toggleDevice(_ device: RoomControlDevice) {
        guard device.canToggle, let index = devices.firstIndex(where: { $0.id == device.id }) else { return }
        withAnimation(.snappy) {
            devices[index].isOn.toggle()
        }
        HapticManager.shared.impact(.light)
    }

    func openDevice(_ device: RoomControlDevice) {
        guard device.canOpen else { return }
        switch device.kind {
        case .temaram:
            AppRoute.push(.temaramControl)
        case .light:
            presentedLight = device
        }
    }

    /// Adds a device to the room. Not built yet: pairing a device from here comes later.
    func addDevice() {}

    // MARK: - New Room

    func startNewRoom() {
        newRoomName = ""
        isNamingNewRoom = true
    }

    /// Creates the room named in the alert, reloads, and opens its tab.
    ///
    /// Devices are matched to rooms by name, so a name already in use is refused.
    func createRoom() async {
        let name = newRoomName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isCreatingRoom, !name.isEmpty else { return }
        guard !rooms.contains(where: { !$0.isAllDevices && $0.name.caseInsensitiveCompare(name) == .orderedSame }) else {
            createRoomErrorMessage = "You already have a room called “\(name)”."
            HapticManager.shared.notify(.error)
            return
        }

        isCreatingRoom = true
        defer { isCreatingRoom = false }

        let result = await createRoomUseCase.execute(name: name)
        guard result.success, let roomId = result.data else {
            createRoomErrorMessage = "Couldn't create “\(name)”. Check your connection and try again."
            HapticManager.shared.notify(.error)
            return
        }
        HapticManager.shared.notify(.success)
        await load()
        if let room = rooms.first(where: { $0.id == roomId }) {
            withAnimation(.snappy) { selectedRoom = room }
        }
    }
}

// MARK: - Mapping from the domain

extension RoomControlRoom {
    init(room: Room) {
        self.init(id: room.id, name: room.name)
    }
}

extension RoomControlDevice {
    /// A paired device as a Room Control tile.
    ///
    /// Every device the API pairs is Temaram hardware, and the API has no
    /// device name, so the tile says "Temaram". The API sends the device's
    /// room by name (`device_room`), so it is matched to `rooms` by name; a
    /// device with no matching room shows only under All Device. The API
    /// doesn't report whether a device is on or connected, so both start true.
    init(device: Device, rooms: [Room]) {
        self.init(
            id: device.id,
            name: "Temaram",
            roomID: rooms.first { $0.name == device.deviceRoom }?.id ?? "",
            kind: .temaram,
            detail: "On",
            isOn: true,
            isConnected: true
        )
    }
}
