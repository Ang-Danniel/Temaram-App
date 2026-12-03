//
//  HomeSyncRoom.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// A room in the Home Sync sheet: its icon, name and how many light and
/// audio devices it has.
struct HomeSyncRoom: Identifiable, Hashable {
    /// The server's room id.
    let id: String
    let name: String
    let iconName: String
    let lightDeviceCount: Int
    let audioDeviceCount: Int
}

extension HomeSyncRoom {
    /// `room` with the devices whose `device_room` is its name.
    ///
    /// Every paired device is a Temaram, which has a lamp and a speaker, so
    /// each one counts as one light device and one audio device.
    init(room: Room, devices: [Device]) {
        let count = devices.filter { $0.deviceRoom == room.name }.count
        self.init(
            id: room.id,
            name: room.name,
            iconName: Self.iconName(for: room.name),
            lightDeviceCount: count,
            audioDeviceCount: count
        )
    }

    /// A symbol that fits the room's name, e.g. a bed for "Jatayu Bedroom".
    static func iconName(for roomName: String) -> String {
        let name = roomName.lowercased()
        let matches: [(keywords: [String], symbol: String)] = [
            (["bed", "kamar tidur", "tidur"], "bed.double.fill"),
            (["toilet", "bath", "kamar mandi", "wc"], "toilet.fill"),
            (["kitchen", "dapur"], "fork.knife"),
            (["living", "tamu", "keluarga", "lounge"], "sofa.fill"),
            (["office", "study", "kerja", "belajar"], "desktopcomputer"),
            (["dining", "makan"], "takeoutbag.and.cup.and.straw.fill")
        ]
        return matches.first { match in match.keywords.contains(where: name.contains) }?.symbol
            ?? "door.left.hand.closed"
    }
}
