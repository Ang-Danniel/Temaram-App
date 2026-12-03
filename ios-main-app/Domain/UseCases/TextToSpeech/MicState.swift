//
//  MicState.swift
//  v3-ui
//
//  Created by Danniel on 10/11/26.
//


//
//  MicState.swift
//  DictationTest
//
//  Created by Danniel on 10/11/26.
//


import Foundation

/// Status layar dikte langsung.
enum MicState: Equatable {
    /// Mengecek locale dan mengunduh model bahasa.
    case preparing
    /// Siap menerima ucapan.
    case idle
    /// Transisi: meminta izin, menyalakan mikrofon, memulai analyzer.
    case starting
    case listening
    /// Transisi: menyelesaikan hasil terakhir.
    case stopping
    case unsupported(Locale)
    case permissionDenied
    case failed(String)

    /// `true` jika layar utama (teks + tombol rekam) boleh ditampilkan.
    var isOperational: Bool {
        switch self {
        case .idle, .starting, .listening, .stopping: true
        case .preparing, .unsupported, .permissionDenied, .failed: false
        }
    }
}
