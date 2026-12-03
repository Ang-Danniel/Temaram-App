//
//  MicrophoneCaptureProtocol.swift
//  v3-ui
//
//  Created by Danniel on 10/11/26.
//

import AVFoundation
import Speech

/// Kontrak untuk sumber audio mikrofon yang dipakai view model dikte.
///
/// Urutan pemakaian yang diharapkan:
/// 1. `start(targetFormat:)` mengembalikan stream audio yang sudah dikonversi ke format analyzer.
/// 2. `stop()` mematikan mikrofon dan mengakhiri stream, sehingga analyzer bisa menyelesaikan hasilnya.
///
/// `start` dan `stop` hanya boleh dipanggil berurutan dari satu tempat (view model), bukan paralel.
///
/// Sengaja `nonisolated`: implementasi aslinya menerima callback dari thread audio, jadi protocol ini
/// tidak boleh ikut terisolasi ke main actor.
nonisolated protocol MicrophoneCaptureProtocol: Sendable {
    
    /// Menyalakan mikrofon dan menyalurkan audio dalam format `targetFormat`.
    ///
    /// Stream berakhir ketika `stop()` dipanggil.
    /// - Throws: `MicrophoneError.alreadyRunning` jika sudah aktif,
    ///   `MicrophoneError.converterUnavailable` jika format mikrofon tidak bisa dikonversi,
    ///   atau error dari audio session dan engine.
    func start(targetFormat: AVAudioFormat) async throws -> AsyncStream<AnalyzerInput>

    /// Mematikan mikrofon dan mengakhiri stream. Aman dipanggil berulang.
    func stop() async
}
