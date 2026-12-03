//
//  Schedule.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

struct Schedule: Identifiable, Hashable {
    var id: String { scheduleId }
    
    var scheduleId: String
    var name: String
    var startTime: Date
    var finishTime: Date
    var repeatPattern: String
    var isEnabled: Bool = true // Ditambahkan agar UI Toggle & Filter Dial berfungsi
}
