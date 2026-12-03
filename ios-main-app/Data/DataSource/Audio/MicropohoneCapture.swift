//
//  ini.swift
//  v3-ui
//
//  Created by Danniel on 10/11/26.
//


//
//  ini.swift
//  DictationTest
//
//  Created by Danniel on 10/11/26.
//


import AVFoundation
import Speech



/// Menangkap audio mikrofon, mengonversinya ke format yang diminta analyzer,
/// lalu menyalurkannya sebagai `AsyncStream<AnalyzerInput>`.
///
/// Sengaja `nonisolated`: callback tap berjalan di thread audio, bukan di main actor.
/// Kalau class ini ikut terisolasi ke main actor, tap bisa memicu pelanggaran isolasi saat runtime.
/// `start` dan `stop` hanya boleh dipanggil dari satu tempat secara berurutan (di sini: view model).
nonisolated final class MicrophoneCapture: MicrophoneCaptureProtocol, @unchecked Sendable {

    private let engine = AVAudioEngine()
    private var converter: AVAudioConverter?
    private var targetFormat: AVAudioFormat?
    private var continuation: AsyncStream<AnalyzerInput>.Continuation?
    private var isRunning = false
    
    /// Menyalakan mikrofon. Stream berakhir ketika `stop()` dipanggil.
    func start(targetFormat: AVAudioFormat) async throws -> AsyncStream<AnalyzerInput> {
        guard !isRunning else { throw MicrophoneError.alreadyRunning }
        try await activateAudioSession()

        let inputNode = engine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        guard let converter = AVAudioConverter(from: inputFormat, to: targetFormat) else {
            await deactivateAudioSession()
            throw MicrophoneError.converterUnavailable
        }
        self.converter = converter
        self.targetFormat = targetFormat

        let (stream, continuation) = AsyncStream.makeStream(of: AnalyzerInput.self)
        self.continuation = continuation

        // `continuation` ditangkap sebagai konstanta lokal (Sendable), bukan lewat properti,
        // supaya tidak ada akses properti yang berbenturan antara thread audio dan main actor.
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { [self] buffer, _ in
            guard let converted = convert(buffer) else { return }
            continuation.yield(AnalyzerInput(buffer: converted))
        }

        engine.prepare()
        do {
            try engine.start()
        } catch {
            inputNode.removeTap(onBus: 0)
            continuation.finish()
            self.continuation = nil
            await deactivateAudioSession()
            throw error
        }
        isRunning = true
        return stream
    }

    /// Mematikan mikrofon dan mengakhiri stream. Aman dipanggil berulang.
    func stop() async {
        guard isRunning else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        continuation?.finish()
        continuation = nil
        isRunning = false
        
        await deactivateAudioSession()
    }

    // MARK: - Konversi format

    /// Frame yang gagal dikonversi dibuang begitu saja (return nil). Ini disengaja:
    /// tap berjalan di thread audio dan tidak boleh melempar atau menunggu.
    private func convert(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard let converter, let targetFormat else { return nil }

        let ratio = targetFormat.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 16
        guard let output = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else {
            return nil
        }

        var didProvideInput = false
        var conversionError: NSError?
        let status = converter.convert(to: output, error: &conversionError) { _, inputStatus in
            if didProvideInput {
                inputStatus.pointee = .noDataNow
                return nil
            }
            didProvideInput = true
            inputStatus.pointee = .haveData
            return buffer
        }

        guard status != .error, conversionError == nil, output.frameLength > 0 else { return nil }
        return output
    }

    // MARK: - Audio session (hanya iOS)

    private func activateAudioSession() async throws {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.duckOthers])
        try await session.activate(options: [])
        #endif
    }

    private func deactivateAudioSession() async {
        #if os(iOS)
        _ = try? await AVAudioSession.sharedInstance().deactivate(options: .notifyOthersOnDeactivation)
        #endif
    }
}
