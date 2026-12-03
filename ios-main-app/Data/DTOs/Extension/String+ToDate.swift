//
//  String+ToDate.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import Foundation

extension String {
    /// Mengonversi String ISO8601 dari backend menjadi objek Date Swift.
    func toDate() -> Date {
        let formatter = ISO8601DateFormatter()
        
        // 1. Coba parsing dengan milidetik (.withFractionalSeconds)
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: self) {
            return date
        }
        
        // 2. Fallback ISO8601 standar
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: self) {
            return date
        }
        
        // 3. Fallback format jam sederhana (contoh "18:30")
        // Schedules send local wall-clock times like "07:00". POSIX locale so
        // the 12-hour device setting can't break "HH" parsing.
        let simpleFormatter = DateFormatter()
        simpleFormatter.locale = Locale(identifier: "en_US_POSIX")
        simpleFormatter.timeZone = .current
        for format in ["HH:mm", "HH:mm:ss"] {
            simpleFormatter.dateFormat = format
            if let date = simpleFormatter.date(from: self) {
                return date
            }
        }
        return Date()
    }
}
