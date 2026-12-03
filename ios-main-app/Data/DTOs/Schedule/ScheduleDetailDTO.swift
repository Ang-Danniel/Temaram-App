//
//  ScheduleDetailDTO.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation


struct ScheduleDetailDTO: Decodable {
    var id: String?
    let name: String
    let presetId: String
    let startTime: String
    let finishTime: String
    let repeatPattern: String
    let createdAt: String
    let updatedAt: String
    
    mutating func setId(id: String) {
        self.id = id
    }
    
    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> ScheduleDetail {
        return ScheduleDetail(
            id: self.id ?? "default",
            name: self.name,
            presetId: self.presetId,
            startTime: self.startTime.toDate(),
            finishTime: self.finishTime.toDate(),
            repeatPattern: self.repeatPattern,
            createdAt: self.createdAt.toDate(),
            updatedAt: self.updatedAt.toDate()
        )
    }
}
