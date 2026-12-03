//
//  ScheduleDTO.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//
import Foundation

struct ScheduleDTO: Decodable {
    let scheduleId: String
    let name: String
    let startTime: String
    let finishTime: String
    let repeatPattern: String
    let isEnabled: Bool?
    
    /// Maps the DTO into a clean Domain Entity.
    func toEntity() -> Schedule {
        return Schedule(
            scheduleId: self.scheduleId,
            name: self.name,
            startTime: self.startTime.toDate(),
            finishTime: self.finishTime.toDate(),
            repeatPattern: self.repeatPattern,
            isEnabled: self.isEnabled ?? true
        )
    }
}
