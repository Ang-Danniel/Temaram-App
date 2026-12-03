//
//  UpdateScheduleRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation


struct UpdateScheduleRequest: Encodable {
    let name: String
    let presetId: String
    let startTime: String
    let finishTime: String
    let repeatPattern: String
}
