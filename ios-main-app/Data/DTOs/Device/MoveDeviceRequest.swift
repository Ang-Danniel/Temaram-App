//
//  MoveDeviceRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


/// Data Transfer Object representing the payload to move a device to a different room.
struct MoveDeviceRequest: Encodable {
    /// The unique identifier of the destination room.
    let roomId: String
}