//
//  SpeechAnalyzerTranscriber.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import AVFoundation
import Speech

/// `SpeechTranscribing` built on `SpeechAnalyzer` + `DictationTranscriber`, fed by `MicrophoneCapture`.
///
/// Registered once in DI: the language model is checked and downloaded a single time,
/// while each session gets a fresh `SpeechAnalyzer`, because a finished analyzer can't be restarted.
actor SpeechAnalyzerTranscriber: SpeechTranscribing {

    private let requestedLocale: Locale
    private let capture: MicrophoneCaptureProtocol
    private var resolvedLocale: Locale?
    private var analyzer: SpeechAnalyzer?
    private var resultsTask: Task<Void, Never>?

    init(capture: MicrophoneCaptureProtocol, locale: Locale = Locale(identifier: "id_ID")) {
        self.capture = capture
        requestedLocale = locale
    }

    // MARK: - SpeechTranscribing

    func prepare() async throws {
        guard resolvedLocale == nil else { return }

        guard let locale = await DictationTranscriber.supportedLocale(equivalentTo: requestedLocale) else {
            throw MicrophoneError.unsupportedLocale(requestedLocale)
        }

        let probe = DictationTranscriber(locale: locale, preset: .progressiveLongDictation)
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [probe]) {
            try await request.downloadAndInstall()
        }
        resolvedLocale = locale
    }

    func start() async throws -> AsyncThrowingStream<TranscriptUpdate, Error> {
        guard analyzer == nil else { throw MicrophoneError.alreadyRunning }
        guard await AVAudioApplication.requestRecordPermission() else {
            throw MicrophoneError.permissionDenied
        }
        guard let locale = resolvedLocale else { throw MicrophoneError.notReady }

        let transcriber = DictationTranscriber(locale: locale, preset: .progressiveLongDictation)
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber]) else {
            throw MicrophoneError.noCompatibleFormat
        }

        let analyzer = SpeechAnalyzer(modules: [transcriber])
        try await analyzer.prepareToAnalyze(in: format)

        // Forward results before audio starts flowing, so the first words aren't missed.
        let (updates, continuation) = AsyncThrowingStream<TranscriptUpdate, Error>.makeStream()
        let resultsTask = Task {
            do {
                for try await result in transcriber.results {
                    continuation.yield(TranscriptUpdate(
                        text: String(result.text.characters),
                        isFinal: result.isFinal
                    ))
                }
                continuation.finish()
            } catch {
                continuation.finish(throwing: error)
            }
        }

        do {
            let inputs = try await capture.start(targetFormat: format)
            try await analyzer.start(inputSequence: inputs)
        } catch {
            resultsTask.cancel()
            await capture.stop()
            await analyzer.cancelAndFinishNow()
            continuation.finish(throwing: error)
            throw error
        }

        self.analyzer = analyzer
        self.resultsTask = resultsTask
        return updates
    }

    func stop() async {
        // Ending the microphone stream lets the analyzer finish the last words.
        await capture.stop()
        guard let analyzer else { return }

        do {
            try await analyzer.finalizeAndFinishThroughEndOfInput()
        } catch {
            resultsTask?.cancel()
            await analyzer.cancelAndFinishNow()
        }
        await resultsTask?.value

        self.analyzer = nil
        resultsTask = nil
    }
}
