//
//  DeviceListResponse.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


/// Data Transfer Object representing the collection of user devices returned from the server.
struct DeviceListResponse: Decodable {
    /// The total number of devices returned.
    let length: Int
    /// The array of `DeviceResponse` objects.
    let devices: [DeviceDTO]
}
