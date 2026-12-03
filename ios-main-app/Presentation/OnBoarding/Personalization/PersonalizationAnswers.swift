//
//  PersonalizationAnswers.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import Foundation

/// Everything the user picked across the question pages, ready to send to the backend.
struct PersonalizationAnswers: Equatable {
    let placeIDs: Set<String>
    let activityIDs: Set<String>
}
