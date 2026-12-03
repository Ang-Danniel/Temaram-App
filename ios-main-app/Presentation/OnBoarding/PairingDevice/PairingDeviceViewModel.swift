//
//  PairingDeviceViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// Drives the pairing flow: which page is showing, the header state that
/// goes with it, and what the user picked or typed along the way.
///
/// The container view keeps one header and swaps the body underneath it, so
/// all navigation lives here instead of being spread across the pages.
/// Rooms come from the server (a user with none gets "My First Room");
/// discovery and connecting still use sample data.
@Observable
final class PairingDeviceViewModel {

    // MARK: - Navigation

    private(set) var step: PairingDeviceStep

    // MARK: - Answers

    private(set) var selectedDeviceID: PairingDiscoveredDevice.ID?
    var ssid: String
    var password: String
    var deviceName: String
    var selectedRoomID: PairingDeviceRoom.ID

    // MARK: - Progress

    /// Fill of the connecting progress bar, from 0 to 1.
    private(set) var connectionProgress: Double = 0

    // MARK: - Content

    let instructions: [PairingDeviceInstruction]
    let discoveredDevices: [PairingDiscoveredDevice]
    /// The user's rooms for the room picker. Loaded by `loadRooms()` when
    /// there's a use case; otherwise the sample rooms passed in.
    private(set) var rooms: [PairingDeviceRoom]
    private(set) var roomsState: ScreenState<Void>
    private let roomsUseCase: GetOrCreateRoomsUseCase?

    /// Called when the user backs out of the first page.
    var onExit: () -> Void
    /// Called when the user taps next on the last page.
    var onFinish: () -> Void

    // MARK: - Initializer

    init(
        step: PairingDeviceStep = .pairingMode,
        ssid: String = "",
        password: String = "",
        deviceName: String = "",
        selectedRoomID: PairingDeviceRoom.ID = "jatayu",
        selectedDeviceID: PairingDiscoveredDevice.ID? = nil,
        // TODO: Replace the sample content below once pairing talks to real devices and rooms.
        instructions: [PairingDeviceInstruction] = [
            PairingDeviceInstruction(text: "Plug in your device", systemImage: "apple.homekit"),
            PairingDeviceInstruction(text: "Hold the button for 5 seconds", systemImage: "apple.homekit"),
            PairingDeviceInstruction(text: "Wait for the light to blink", systemImage: "apple.homekit")
        ],
        discoveredDevices: [PairingDiscoveredDevice] = [
            PairingDiscoveredDevice(id: "temaram-lamp", name: "Temaram Lamp"),
            PairingDiscoveredDevice(id: "temaram-hanging", name: "Temaram Hanging Light")
        ],
        rooms: [PairingDeviceRoom] = [
            PairingDeviceRoom(id: "jatayu", name: "Jatayu’s Room"),
            PairingDeviceRoom(id: "living", name: "Living Room"),
            PairingDeviceRoom(id: "kitchen", name: "Kitchen")
        ],
        roomsUseCase: GetOrCreateRoomsUseCase? = nil,
        onExit: @escaping () -> Void = {},
        onFinish: @escaping () -> Void = {}
    ) {
        self.step = step
        self.ssid = ssid
        self.password = password
        self.deviceName = deviceName
        self.selectedDeviceID = selectedDeviceID
        self.instructions = instructions
        self.discoveredDevices = discoveredDevices
        self.roomsUseCase = roomsUseCase
        if roomsUseCase == nil {
            self.rooms = rooms
            self.selectedRoomID = selectedRoomID
            roomsState = .success(data: ())
        } else {
            self.rooms = []
            self.selectedRoomID = ""
            roomsState = .idle
        }
        self.onExit = onExit
        self.onFinish = onFinish
    }

    // MARK: - Derived State

    var headerStyle: PairingDeviceHeaderStyle { step.headerStyle }

    /// Whether the "Next" button can be tapped on the current page.
    var canContinue: Bool {
        switch step {
        case .discovery: selectedDeviceID != nil
        case .network: !ssid.trimmingCharacters(in: .whitespaces).isEmpty
        case .ready:
            !deviceName.trimmingCharacters(in: .whitespaces).isEmpty
                && rooms.contains { $0.id == selectedRoomID }
        default: true
        }
    }

    /// Why rooms didn't load, while there are none to pick from.
    var roomsFailureMessage: String? {
        if case .failure(let message) = roomsState, rooms.isEmpty { return message }
        return nil
    }

    // MARK: - Rooms

    /// Loads the user's rooms for the picker. A user with no rooms gets "My
    /// First Room", which is then picked. Keeps the pick if it still exists.
    func loadRooms() async {
        guard let roomsUseCase else { return }
        roomsState = .loading
        let result = await roomsUseCase.execute()
        guard result.success, let loaded = result.data else {
            roomsState = .failure(message: "Couldn't load your rooms.")
            return
        }
        rooms = loaded.map { PairingDeviceRoom(id: $0.id, name: $0.name) }
        if !rooms.contains(where: { $0.id == selectedRoomID }) {
            selectedRoomID = rooms.first?.id ?? ""
        }
        roomsState = .success(data: ())
    }

    // MARK: - Navigation Actions

    func next() {
        guard canContinue else { return }
        guard step != .ready else {
            HapticManager.shared.notify(.success)
            onFinish()
            return
        }
        guard let nextStep = PairingDeviceStep(rawValue: step.rawValue + 1) else { return }
        go(to: nextStep)
    }

    func back() {
        switch step {
        case .pairingMode:
            onExit()
        case .network:
            // Connecting is a transient page, so skip back over it.
            go(to: .discovery)
        default:
            guard let previous = PairingDeviceStep(rawValue: step.rawValue - 1) else { return }
            go(to: previous)
        }
    }

    // MARK: - Selection Actions

    func select(_ device: PairingDiscoveredDevice) {
        selectedDeviceID = device.id
    }

    func isSelected(_ device: PairingDiscoveredDevice) -> Bool {
        selectedDeviceID == device.id
    }

    // MARK: - Connecting

    /// Placeholder for the real Bluetooth handshake: fills the progress bar,
    /// then moves on to the network page. Stops if the page goes away.
    func connect() async {
        connectionProgress = 0
        let ticks = 20

        for tick in 1...ticks {
            do {
                try await Task.sleep(for: .milliseconds(120))
            } catch {
                return
            }
            withAnimation(.linear(duration: 0.12)) {
                connectionProgress = Double(tick) / Double(ticks)
            }
        }

        HapticManager.shared.notify(.success)
        go(to: .network)
    }

    // MARK: - Private

    private func go(to destination: PairingDeviceStep) {
        guard destination != step else { return }
        withAnimation(.smooth(duration: 0.4)) {
            step = destination
        }
    }
}
