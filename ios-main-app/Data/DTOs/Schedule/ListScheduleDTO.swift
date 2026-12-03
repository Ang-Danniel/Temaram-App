//
//  ListScheduleDTO.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


struct ListScheduleDTO: Decodable {
    let length: Int
    let schedules: [ScheduleDTO]
}
