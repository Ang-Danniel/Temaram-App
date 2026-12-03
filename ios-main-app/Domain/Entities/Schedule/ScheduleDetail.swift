//
//  ScheduleDetail.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

struct ScheduleDetail: Identifiable, Hashable {
    var id: String
    var name: String
    var presetId: String
    var startTime: Date
    var finishTime: Date
    var repeatPattern: String
    var createdAt: Date
    var updatedAt: Date
}
