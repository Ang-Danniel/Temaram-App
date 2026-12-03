//
//  HumieChatLogic.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI
import Observation

@Observable
final class HumieChatViewModel {
    var availableTokens: Int = 20
    var inputText: String = ""
    var messages: [HumieChatMessage] = []
    var isGenerating: Bool = false
    /// The message currently waiting for an extra preset from "Generate".
    var generatingMoreMessageID: UUID?
    
    let defaultSuggestions: [HumieSuggestionChip] = [
        HumieSuggestionChip(emoji: "🌝", title: "Honeymoon like in a Rome"),
        HumieSuggestionChip(emoji: "🥣", title: "Fine Dining"),
        HumieSuggestionChip(emoji: "🏔️", title: "Feel like in a mountain"),
        HumieSuggestionChip(emoji: "🌊", title: "Feel like in deepsea")
    ]
    
    var isEmptyState: Bool {
        messages.isEmpty
    }
    
    // MARK: - Voice Input
    
    private(set) var voiceState: MicState = .preparing
    
    @ObservationIgnored private let speech: any SpeechTranscribing
    /// What was typed before the current voice session; the transcript goes after it.
    @ObservationIgnored private var voiceBaseText = ""
    /// Settled words from the current voice session.
    @ObservationIgnored private var finalizedTranscript = ""
    
    /// Hint shown above the input bar buttons, e.g. when the microphone is blocked.
    var voiceInputMessage: String? {
        HumieChatFormatter.formatVoiceInputMessage(for: voiceState)
    }
    
    init(speech: any SpeechTranscribing) {
        self.speech = speech
    }
    
    /// Checks the language model so the first Speak tap starts quickly.
    func prepareVoiceInput() async {
        voiceState = .preparing
        do {
            try await speech.prepare()
            voiceState = .idle
        } catch {
            voiceState = Self.micState(for: error)
        }
    }
    
    /// Speak starts listening, Stop ends it, and after an error it tries again.
    func toggleVoiceInput() {
        switch voiceState {
        case .idle, .failed, .permissionDenied:
            startListening()
        case .listening:
            stopListening()
        default:
            break
        }
    }
    
    /// Stops listening, e.g. when the chat closes, so the microphone doesn't stay on.
    func stopVoiceInput() {
        if voiceState == .listening {
            stopListening()
        }
    }
    
    /// The state is set before the task starts, so a double tap can't open two sessions.
    private func startListening() {
        voiceBaseText = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        finalizedTranscript = ""
        voiceState = .starting
        Task { await runVoiceSession() }
    }
    
    private func stopListening() {
        voiceState = .stopping
        // The stream in `runVoiceSession` delivers the last words, then ends the session.
        Task { await speech.stop() }
    }
    
    private func runVoiceSession() async {
        do {
            // Does nothing once prepared; retries the download if preparing failed earlier.
            try await speech.prepare()
            let updates = try await speech.start()
            voiceState = .listening
            
            for try await update in updates {
                apply(update)
            }
            voiceState = .idle
        } catch {
            await speech.stop()
            voiceState = Self.micState(for: error)
        }
    }
    
    /// Writes the live transcript into the text field, after whatever was typed before.
    private func apply(_ update: TranscriptUpdate) {
        if update.isFinal {
            finalizedTranscript = HumieChatFormatter.joinTranscript([finalizedTranscript, update.text])
            inputText = HumieChatFormatter.joinTranscript([voiceBaseText, finalizedTranscript])
        } else {
            inputText = HumieChatFormatter.joinTranscript([voiceBaseText, finalizedTranscript, update.text])
        }
    }
    
    private static func micState(for error: any Error) -> MicState {
        switch error {
        case MicrophoneError.permissionDenied:
            .permissionDenied
        case MicrophoneError.unsupportedLocale(let locale):
            .unsupported(locale)
        default:
            .failed(error.localizedDescription)
        }
    }
    
    // MARK: - Prompt & Response
    
    /// Mocks the backend latency (random 1.5–7s) until the real generation API is wired in.
    private func simulateGenerationDelay() async {
        let seconds = Double.random(in: 1.5...7.0)
        try? await Task.sleep(for: .seconds(seconds))
    }

    /// Shows the user's prompt straight away, then waits for Humie's answer.
    func sendPrompt(_ customPrompt: String? = nil) async {
        let rawText = (customPrompt ?? inputText).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawText.isEmpty, availableTokens > 0, !isGenerating else { return }

        if customPrompt == nil {
            inputText = ""
        }

        let message = HumieChatMessage(userPrompt: rawText)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            messages.append(message)
        }

        await receiveResponse(for: message.id)
    }

    /// Fills in Humie's answer for a message once generation finishes.
    private func receiveResponse(for messageID: UUID) async {
        isGenerating = true
        defer { isGenerating = false }

        await simulateGenerationDelay()
        guard !Task.isCancelled,
              let index = messages.firstIndex(where: { $0.id == messageID }) else { return }

        availableTokens -= 1
        let response = makeResponse(for: messages[index].userPrompt)

        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            messages[index].response = response
        }
        HapticManager.shared.notify(.success)
    }

    /// Builds Humie's answer for a prompt. Swap for the real generation call later.
    private func makeResponse(for prompt: String) -> HumieChatResponse {
        let topic = HumieChatFormatter.extractTopic(from: prompt).capitalized
        return HumieChatResponse(
            text: HumieChatFormatter.formatHumieConfirmation(for: prompt),
            presets: [HumieChatDummyData.firstPreset(for: topic)]
        )
    }

    func generateAnotherPreset(for messageID: UUID) async {
        guard availableTokens > 0, !isGenerating,
              messages.contains(where: { $0.id == messageID && $0.response != nil }) else { return }

        isGenerating = true
        withAnimation(.snappy) {
            generatingMoreMessageID = messageID
        }
        defer {
            isGenerating = false
            generatingMoreMessageID = nil
        }

        await simulateGenerationDelay()
        guard !Task.isCancelled,
              let index = messages.firstIndex(where: { $0.id == messageID }) else { return }

        availableTokens -= 1
        let topic = messages[index].response?.presets.first?.activity ?? "Relaxing"
        let generated = HumieChatDummyData.anotherPreset(for: topic)

        // Swap the placeholder for the real card in one animation.
        withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) {
            generatingMoreMessageID = nil
            messages[index].response?.presets.append(generated)
        }
        HapticManager.shared.notify(.success)
    }

    func toggleFavorite(messageID: UUID, presetID: PresetModel.ID) {
        guard let msgIndex = messages.firstIndex(where: { $0.id == messageID }),
              let presetIndex = messages[msgIndex].response?.presets.firstIndex(where: { $0.id == presetID }) else { return }
        
        messages[msgIndex].response?.presets[presetIndex].isFavorite.toggle()
        if messages[msgIndex].response?.presets[presetIndex].isFavorite == true {
            HapticManager.shared.notify(.success)
        } else {
            HapticManager.shared.selection()
        }
    }
}

