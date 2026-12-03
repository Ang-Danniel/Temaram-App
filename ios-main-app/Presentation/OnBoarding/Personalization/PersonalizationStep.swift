//
//  PersonalizationStep.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

/// Every page of the personalization phase, in display order.
enum PersonalizationStep: Int, CaseIterable {
    case place
    case activity
    case greeting

    /// The question pages the progress indicator counts.
    static let questions: [PersonalizationStep] = [.place, .activity]

    /// Position inside `questions`, or `nil` for the greeting.
    var questionIndex: Int? {
        Self.questions.firstIndex(of: self)
    }
}
