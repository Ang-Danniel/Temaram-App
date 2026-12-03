//
//  CreateScheduleRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//


struct CreateScheduleRequest: Encodable {
    let name: String
    let presetId: String
    let startTime: String
    let finishTime: String
    let repeatPattern: String
}