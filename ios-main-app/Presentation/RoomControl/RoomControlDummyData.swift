//
//  RoomControlDummyData.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

/// Rooms and tiles from the design, for the Room Control component previews.
/// The screen itself loads real rooms and devices; its previews use
/// `RoomPreviewData`.
enum RoomControlDummyData {

    static let rooms: [RoomControlRoom] = [
        RoomControlRoom(id: "bedroom", name: "Bedroom"),
        RoomControlRoom(id: "toilet", name: "Toilet")
    ]

    static let devices: [RoomControlDevice] = [
        RoomControlDevice(
            id: "temaram-1",
            name: "Temaram v1",
            roomID: "bedroom",
            kind: .temaram,
            detail: "Standby • 4 vials",
            isOn: true,
            isConnected: true
        ),
        RoomControlDevice(
            id: "hue-1",
            name: "Philips Hue",
            roomID: "bedroom",
            kind: .light,
            detail: "86% • Red Warm",
            isOn: true,
            isConnected: true
        ),
        RoomControlDevice(
            id: "hue-2",
            name: "Philips Hue",
            roomID: "bedroom",
            kind: .light,
            detail: "70% • White",
            isOn: true,
            isConnected: false
        ),
        RoomControlDevice(
            id: "hue-3",
            name: "Philips Hue",
            roomID: "toilet",
            kind: .light,
            detail: "50% • White",
            isOn: false,
            isConnected: true
        )
    ]
}
