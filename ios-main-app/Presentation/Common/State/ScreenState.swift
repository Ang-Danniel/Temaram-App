//
//  ScreenState.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// State generik untuk merepresentasikan status layar atau alur kerja UI di seluruh aplikasi.
///
/// **Use Case:**
/// Gunakan `ScreenState` pada Controller/ViewModel untuk merepresentasikan siklus hidup sebuah aksi ke View.
/// - Jika aksi tidak mengembalikan data, gunakan `ScreenState<Void>`.
/// - Jika aksi mengembalikan data, gunakan `ScreenState<ModelAnda>`.
enum ScreenState<T> {
    /// State awal saat belum ada interaksi atau operasi yang berjalan.
    case idle
    
    /// State saat proses asynchronous sedang berlangsung (tampilkan indikator loading).
    case loading
    
    /// State saat operasi berhasil diselesaikan.
    /// - Parameter data: Data hasil dari operasi jika ada.
    case success(data: T)
    
    /// State saat terjadi kegagalan atau error pada alur proses.
    /// - Parameter message: Pesan error yang ramah pengguna untuk ditampilkan di UI.
    case failure(message: String)
}

// MARK: - Conditional Conformance
extension ScreenState: Equatable where T: Equatable {}

// MARK: - Support for Void (No Payload Action)
extension ScreenState where T == Void {
    
    /// Convenience helper untuk state success tanpa payload data.
    static var success: ScreenState<Void> {
        return .success(data: ())
    }
    
    /// Implementasi manual `Equatable` untuk `ScreenState<Void>` karena `Void` bawaan Swift tidak `Equatable`.
    static func == (lhs: ScreenState<Void>, rhs: ScreenState<Void>) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading), (.success, .success):
            return true
        case (.failure(_), .failure(_)):
            return true
        default:
            return false
        }
    }
}
