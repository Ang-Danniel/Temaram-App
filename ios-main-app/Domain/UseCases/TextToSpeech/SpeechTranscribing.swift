//
//  SpeechTranscribing.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Foundation

/// Turns microphone speech into text, one session at a time.
///
/// Expected order:
/// 1. `prepare()` once, e.g. when the screen opens. Calling it again after success does nothing.
/// 2. `start()` opens the microphone and returns the transcript as a stream.
/// 3. `stop()` closes the microphone; the stream delivers the last words, then finishes.
///
/// - Throws: `MicrophoneError.unsupportedLocale` or `.permissionDenied` for cases the UI explains
///   differently; anything else is a general failure.
nonisolated protocol SpeechTranscribing: Sendable {

    /// Checks the language is supported and downloads its model if needed.
    func prepare() async throws

    /// Starts listening. The stream ends after `stop()`, or throws if the session fails.
    func start() async throws -> AsyncThrowingStream<TranscriptUpdate, Error>

    /// Stops listening and finishes the last words. Safe to call when not listening.
    func stop() async
}
