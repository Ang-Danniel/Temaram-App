//
//  DeviceResponse.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


/// Data Transfer Object representing a single registered device entity returned from the server.
struct DeviceDTO: Decodable {
    let deviceId: String
    let skuId: String
    let macAddress: String
    let registeredAt: String
    let createdAt: String
    let updatedAt: String
    let deviceRoom: String
    
    // Explicitly mapping `device_room` snake_case to Swift's camelCase `deviceRoom`.
    enum CodingKeys: String, CodingKey {
        case deviceId
        case skuId
        case macAddress
        case registeredAt
        case createdAt
        case updatedAt
        case deviceRoom = "device_room"
    }
    
    func toEntity() -> Device {
        return Device(
            deviceId: self.deviceId,
            skuId: self.skuId,
            macAddress: self.macAddress,
            registeredAt: self.registeredAt,
            createdAt: self.createdAt,
            updatedAt: self.updatedAt,
            deviceRoom: self.deviceRoom
        )
    }
}
