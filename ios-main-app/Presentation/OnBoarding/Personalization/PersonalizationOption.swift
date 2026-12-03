//
//  PersonalizationOption.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// A selectable photo card on the "place" and "activity" questions.
struct PersonalizationOption: Identifiable, Hashable {
    let id: String
    let name: String
    let image: ImageResource
}
