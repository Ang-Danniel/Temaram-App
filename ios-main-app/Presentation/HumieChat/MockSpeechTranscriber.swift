#if DEBUG
//
//  MockSpeechTranscriber.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// Fake `SpeechTranscribing` for SwiftUI previews and unit tests.
///
/// Streams `words` one by one as a live guess, then settles them as final text on `stop()`.
/// Touches no microphone, permission, or language model.
actor MockSpeechTranscriber: SpeechTranscribing {

    private let words: [String]
    private let wordDelay: Duration
    private var heardText = ""
    private var continuation: AsyncThrowingStream<TranscriptUpdate, Error>.Continuation?
    private var speakingTask: Task<Void, Never>?

    init(
        words: [String] = ["Reading", "book", "before", "sleep"],
        wordDelay: Duration = .milliseconds(500)
    ) {
        self.words = words
        self.wordDelay = wordDelay
    }

    func prepare() async throws {}

    func start() async throws -> AsyncThrowingStream<TranscriptUpdate, Error> {
        let (updates, continuation) = AsyncThrowingStream<TranscriptUpdate, Error>.makeStream()
        self.continuation = continuation
        heardText = ""

        speakingTask = Task {
            for word in words {
                try? await Task.sleep(for: wordDelay)
                guard !Task.isCancelled else { return }
                heardText = heardText.isEmpty ? word : heardText + " " + word
                continuation.yield(TranscriptUpdate(text: heardText, isFinal: false))
            }
        }
        return updates
    }

    func stop() async {
        speakingTask?.cancel()
        speakingTask = nil
        if !heardText.isEmpty {
            continuation?.yield(TranscriptUpdate(text: heardText, isFinal: true))
        }
        continuation?.finish()
        continuation = nil
    }
}

#endif
