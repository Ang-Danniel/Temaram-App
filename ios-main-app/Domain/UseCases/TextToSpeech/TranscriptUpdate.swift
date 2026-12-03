//
//  TranscriptUpdate.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// One piece of transcript from a dictation session.
///
/// - `isFinal == false`: a guess for the words being spoken right now; the next update replaces it.
/// - `isFinal == true`: settled text that won't change again.
nonisolated struct TranscriptUpdate: Equatable, Sendable {
    let text: String
    let isFinal: Bool
}
