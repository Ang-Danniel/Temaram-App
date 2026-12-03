//
//  HumieChatFormatter.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

struct HumieChatMessage: Identifiable, Equatable {
    let id = UUID()
    let userPrompt: String
    /// `nil` while Humie is still generating the answer.
    var response: HumieChatResponse?
}

struct HumieChatResponse: Equatable {
    let text: String
    var presets: [PresetModel]
}

struct HumieSuggestionChip: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
}

enum HumieChatFormatter {
    static func formatTokenLabel(_ count: Int) -> String {
        "Available Token: \(count)"
    }
    
    /// The subject of a prompt, without the "Create preset for " lead-in.
    static func extractTopic(from prompt: String) -> String {
        prompt
            .replacingOccurrences(of: "Create preset for ", with: "", options: .caseInsensitive)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func formatHumieConfirmation(for prompt: String) -> String {
        let cleaned = extractTopic(from: prompt).lowercased()
        let topic = cleaned.isEmpty ? "your mood" : cleaned
        return "Humie created preset “\(topic)” for you"
    }
    
    /// Hint for the voice input state, or `nil` when there is nothing to say.
    /// Joins transcript pieces with single spaces, skipping empty ones.
    static func joinTranscript(_ parts: [String]) -> String {
        parts
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    static func formatVoiceInputMessage(for state: MicState) -> String? {
        switch state {
        case .permissionDenied:
            "Microphone access is off. Turn it on in Settings to speak."
        case .unsupported:
            "Voice input isn't available for this language yet."
        case .failed(let message):
            message
        default:
            nil
        }
    }
}
