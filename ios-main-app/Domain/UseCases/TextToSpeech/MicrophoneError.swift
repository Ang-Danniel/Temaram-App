//
//  MicrophoneError.swift
//  DictationTest
//
//  Created by Danniel on 10/11/26.
//


import Foundation

enum MicrophoneError: LocalizedError {
    case alreadyRunning
    case converterUnavailable
    case noCompatibleFormat
    case notReady
    case permissionDenied
    case unsupportedLocale(Locale)

    var errorDescription: String? {
        switch self {
        case .alreadyRunning:
            "Mikrofon sudah aktif."
        case .converterUnavailable:
            "Format audio mikrofon tidak bisa dikonversi. Pastikan ada mikrofon yang tersedia."
        case .noCompatibleFormat:
            "Tidak ada format audio yang cocok untuk model bahasa ini."
        case .notReady:
            "Model bahasa belum siap."
        case .permissionDenied:
            "Akses mikrofon ditolak."
        case .unsupportedLocale(let locale):
            "Bahasa \(locale.identifier) belum didukung."
        }
    }
}
